import { createServer } from 'node:http';
import { DatabaseSync } from 'node:sqlite';
import { randomBytes, createHash, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';
import { pathToFileURL } from 'node:url';

const derive = promisify(scrypt);
const hash = value => createHash('sha256').update(value).digest('hex');
const randomId = () => randomBytes(16).toString('hex');
const rates = new Map([['easy', 1], ['medium', 2], ['hard', 3]]);

class RequestError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function requireValue(condition, status, message) {
  if (!condition) throw new RequestError(status, message);
}

async function readBody(request) {
  requireValue(request.headers['content-type']?.split(';')[0] === 'application/json',
    415, 'Expected JSON.');
  let body = '';
  request.setEncoding('utf8');
  for await (const chunk of request) {
    body += chunk;
    requireValue(body.length <= 4096, 413, 'Request too large.');
  }
  try {
    const data = JSON.parse(body);
    if (data && typeof data === 'object' && !Array.isArray(data)) return data;
  } catch {
    // All invalid JSON bodies get the same response.
  }
  throw new RequestError(400, 'Invalid request.');
}

function username(value) {
  requireValue(typeof value === 'string' && /^[a-zA-Z0-9_]{3,24}$/.test(value),
    400, 'Use 3–24 letters, numbers or underscores.');
  return value.toLowerCase();
}

export function createApi({ path = ':memory:', clock = Date.now } = {}) {
  const db = new DatabaseSync(path);
  db.exec(`
    PRAGMA foreign_keys = ON;
    PRAGMA busy_timeout = 5000;
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY, name TEXT UNIQUE NOT NULL, salt TEXT NOT NULL, digest BLOB NOT NULL
    );
    CREATE TABLE IF NOT EXISTS tokens (
      digest TEXT PRIMARY KEY, owner TEXT REFERENCES users(id), expires INTEGER NOT NULL
    );
    CREATE TABLE IF NOT EXISTS relations (
      first TEXT REFERENCES users(id), second TEXT REFERENCES users(id),
      actor TEXT NOT NULL, status TEXT NOT NULL,
      PRIMARY KEY (first, second), CHECK (first < second)
    );
    CREATE TABLE IF NOT EXISTS timers (
      id TEXT PRIMARY KEY, owner TEXT REFERENCES users(id), deadline INTEGER NOT NULL,
      minutes INTEGER NOT NULL, difficulty TEXT NOT NULL, outcome TEXT, xp INTEGER DEFAULT 0
    );
    CREATE INDEX IF NOT EXISTS owner_deadline ON timers(owner, deadline);
  `);

  // The callback is synchronous so no HTTP handler can interleave its writes.
  function transaction(action) {
    db.exec('BEGIN IMMEDIATE');
    try {
      const result = action();
      db.exec('COMMIT');
      return result;
    } catch (error) {
      db.exec('ROLLBACK');
      throw error;
    }
  }

  let deriving = 0;
  let attempts = 0;
  let windowStart = clock();
  async function authenticate(body, register) {
    const name = username(body.name);
    const password = body.password;
    requireValue(typeof password === 'string' && password.length >= 10 && password.length <= 128,
      400, 'Use a password of 10–128 characters.');
    if (clock() - windowStart >= 60000) {
      windowStart = clock();
      attempts = 0;
    }
    requireValue(++attempts <= 60 && deriving < 3, 429, 'Please try again in a minute.');
    const existing = db.prepare('SELECT * FROM users WHERE name = ?').get(name);
    const salt = existing?.salt ?? randomId();
    deriving++;
    let digest;
    try {
      digest = await derive(password, salt, 32, { N: 32768, r: 8, p: 3, maxmem: 64 * 1024 * 1024 });
    } finally {
      deriving--;
    }
    const id = existing?.id ?? randomId();
    return transaction(() => {
      if (register) {
        const insert = db.prepare('INSERT OR IGNORE INTO users VALUES (?, ?, ?, ?)');
        requireValue(insert.run(id, name, salt, digest).changes === 1, 409, 'Username already taken.');
      } else {
        requireValue(existing && timingSafeEqual(existing.digest, digest), 401, 'Incorrect username or password.');
      }
      const token = randomBytes(32).toString('hex');
      db.prepare('DELETE FROM tokens WHERE expires <= ?').run(clock());
      db.prepare('INSERT INTO tokens VALUES (?, ?, ?)').run(hash(token), id, clock() + 86400000);
      return { id, name, token };
    });
  }

  function board(owner) {
    const rows = db.prepare(`
      SELECT u.name, r.status, r.actor = ? AS mine
      FROM relations r JOIN users u ON u.id = CASE WHEN r.first = ? THEN r.second ELSE r.first END
      WHERE r.first = ? OR r.second = ? ORDER BY u.name
    `).all(owner, owner, owner, owner);
    const ranking = db.prepare(`
      WITH visible(id) AS (
        SELECT ? UNION SELECT second FROM relations WHERE first = ? AND status = 'friends'
        UNION SELECT first FROM relations WHERE second = ? AND status = 'friends'
      )
      SELECT u.name, COALESCE(SUM(t.xp), 0) AS xp
      FROM visible v JOIN users u ON u.id = v.id LEFT JOIN timers t ON t.owner = v.id
      GROUP BY u.id ORDER BY xp DESC, u.name
    `).all(owner, owner, owner);
    const names = (status, mine) => rows.filter(row => row.status === status && row.mine === mine).map(row => row.name);
    return { ranking, incoming: names('pending', 0), outgoing: names('pending', 1), blocked: names('blocked', 1) };
  }

  function changeFriend(owner, body) {
    const other = db.prepare('SELECT id FROM users WHERE name = ?').get(username(body.name))?.id;
    requireValue(other && other !== owner, 404, 'Choose another registered username.');
    const [first, second] = [owner, other].sort();
    const row = db.prepare('SELECT * FROM relations WHERE first = ? AND second = ?').get(first, second);
    const remove = () => db.prepare('DELETE FROM relations WHERE first = ? AND second = ?').run(first, second);
    const replace = status => db.prepare('INSERT OR REPLACE INTO relations VALUES (?, ?, ?, ?)')
      .run(first, second, owner, status);
    const action = body.action;
    if (row?.status === 'blocked') {
      requireValue(row.actor === owner && action === 'unblock', 403, 'Connection unavailable.');
      remove();
    } else if (action === 'block') {
      replace('blocked');
    } else if (action === 'invite') {
      if (!row) replace('pending');
      else requireValue(row.actor === owner && row.status === 'pending', 409, 'Check your current connections.');
    } else if (action === 'accept' || action === 'decline') {
      requireValue(row?.status === 'pending' && row.actor !== owner, 409, 'Invitation unavailable.');
      if (action === 'accept') replace('friends');
      else remove();
    } else if (action === 'remove') {
      requireValue(row?.status === 'friends' || (row?.status === 'pending' && row.actor === owner),
        409, 'Connection unavailable.');
      remove();
    } else {
      throw new RequestError(400, 'Unknown friend action.');
    }
    return board(owner);
  }

  function timer(owner, body, start) {
    const { id, minutes, difficulty, outcome } = body;
    requireValue(typeof id === 'string' && /^[a-f0-9]{32}$/.test(id), 400, 'Invalid session ID.');
    const row = db.prepare('SELECT * FROM timers WHERE id = ?').get(id);
    const now = clock();
    if (start) {
      requireValue([15, 30, 60].includes(minutes) && rates.has(difficulty), 400, 'Invalid quest settings.');
      if (row) {
        requireValue(row.owner === owner && row.minutes === minutes && row.difficulty === difficulty && !row.outcome,
          409, 'Session unavailable.');
        return { registered: true };
      }
      const active = db.prepare('SELECT id FROM timers WHERE owner = ? AND outcome IS NULL AND deadline > ?').get(owner, now);
      requireValue(!active, 409, 'Another ranked session is active.');
      db.prepare('INSERT INTO timers (id, owner, deadline, minutes, difficulty) VALUES (?, ?, ?, ?, ?)')
        .run(id, owner, now + minutes * 60000, minutes, difficulty);
      return { registered: true };
    }

    requireValue(row?.owner === owner, 404, 'Session unavailable.');
    requireValue(['completed', 'failed'].includes(outcome), 400, 'Invalid outcome.');
    if (row.outcome) return { outcome: row.outcome, xp: row.xp };
    const completed = outcome === 'completed';
    requireValue(!completed || now >= row.deadline, 409, 'The server timer is still running.');
    const xp = completed ? row.minutes * rates.get(row.difficulty) : 0;
    db.prepare('UPDATE timers SET outcome = ?, xp = ? WHERE id = ?').run(outcome, xp, id);
    return { outcome, xp };
  }

  async function handle(request) {
    requireValue(request.method === 'POST', 405, 'Use POST.');
    const body = await readBody(request);
    const route = request.url;
    if (route === '/register' || route === '/login') return authenticate(body, route === '/register');
    const token = request.headers.authorization?.match(/^Bearer ([0-9a-f]{64})$/)?.[1];
    const digest = token && hash(token);
    const owner = digest && db.prepare('SELECT owner FROM tokens WHERE digest = ? AND expires > ?').get(digest, clock())?.owner;
    requireValue(owner, 401, 'Sign in again to continue.');
    switch (route) {
      case '/logout':
        db.prepare('DELETE FROM tokens WHERE digest = ?').run(digest);
        return {};
      case '/friends': return transaction(() => board(owner));
      case '/connections': return transaction(() => changeFriend(owner, body));
      case '/start':
      case '/finish': return transaction(() => timer(owner, body, route === '/start'));
      default: throw new RequestError(404, 'Unknown endpoint.');
    }
  }

  const server = createServer(async (request, response) => {
    const origin = request.headers.origin;
    if (origin && (/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin) || origin === process.env.FOCUSQUEST_ORIGIN)) {
      response.setHeader('Access-Control-Allow-Origin', origin);
      response.setHeader('Access-Control-Allow-Headers', 'authorization, content-type');
      response.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
      response.setHeader('Vary', 'Origin');
    }
    if (request.method === 'OPTIONS') {
      response.writeHead(204).end();
      return;
    }
    response.setHeader('Content-Type', 'application/json');
    response.setHeader('Cache-Control', 'no-store');
    try {
      const result = await handle(request);
      response.end(JSON.stringify(result));
    } catch (error) {
      response.statusCode = error.status ?? 500;
      response.end(JSON.stringify({ error: error.status ? error.message : 'Service unavailable.' }));
    }
  });
  server.on('close', () => db.close());
  return server;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.PORT ?? 8787);
  const api = createApi({ path: new URL('focusquest.db', import.meta.url) });
  api.listen(port, '127.0.0.1', () => console.log('FocusQuest API listening on http://127.0.0.1:' + port));
}
