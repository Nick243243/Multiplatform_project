import test from 'node:test';
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { once } from 'node:events';
import { createApi } from './server.mjs';

const random = () => randomBytes(16).toString('hex');

async function setup(t) {
  let now = Date.UTC(2026, 11, 18);
  const api = createApi({ clock: () => now });
  api.listen(0, '127.0.0.1');
  await once(api, 'listening');
  t.after(() => api.close());
  async function post(route, token, body = {}, status = 200) {
    const headers = { 'content-type': 'application/json' };
    if (token) headers.authorization = 'Bearer ' + token;
    const response = await fetch('http://127.0.0.1:' + api.address().port + '/' + route,
      { method: 'POST', headers, body: JSON.stringify(body) });
    const data = await response.json();
    assert.equal(response.status, status, route + ' ' + (data.error ?? ''));
    return data;
  }
  async function signup(name) {
    const result = await post('register', null, { name, password: random() });
    return result.token;
  }
  return { post, signup, advance: minutes => { now += minutes * 60000; } };
}

test('login, identity, logout and expiry are enforced by the API', async t => {
  const { post, advance } = await setup(t);
  const credentials = { name: 'Birch', password: random() };
  const account = await post('register', null, credentials);
  await post('register', null, credentials, 409);
  await post('login', null, { ...credentials, password: random() }, 401);
  const signedIn = await post('login', null, credentials);
  assert.equal(signedIn.id, account.id);
  assert.notEqual(signedIn.token, account.token);
  await post('friends', null, {}, 401);
  await post('logout', signedIn.token);
  await post('friends', signedIn.token, {}, 401);
  advance(1441);
  await post('friends', account.token, {}, 401);
});

test('only current friends can see each other, even with a forged viewer ID', async t => {
  const { post, signup } = await setup(t);
  const a = await signup('alba');
  const b = await signup('brook');
  const c = await signup('cedar');
  const act = (token, action, name, status) => post('connections', token, { action, name }, status);
  await act(a, 'invite', 'alba', 404);
  await act(a, 'invite', 'brook');
  await act(a, 'invite', 'brook');
  await act(a, 'accept', 'brook', 409);
  assert.deepEqual((await post('friends', b)).incoming, ['alba']);
  assert.equal((await post('friends', a)).ranking.length, 1);
  await act(b, 'decline', 'alba');
  await act(a, 'invite', 'brook');
  await act(b, 'accept', 'alba');
  const expected = [{name: 'alba', xp: 0}, {name: 'brook', xp: 0}];
  for (const token of [a, b]) assert.deepEqual((await post('friends', token)).ranking, expected);
  assert.deepEqual((await post('friends', c, {name: 'alba'})).ranking, [{name: 'cedar', xp: 0}]);
  await act(a, 'remove', 'brook');
  assert.equal((await post('friends', b)).ranking.length, 1);
  await act(b, 'invite', 'alba');
  await act(a, 'block', 'brook');
  await act(b, 'invite', 'alba', 403);
  await act(b, 'unblock', 'alba', 403);
  await act(a, 'unblock', 'brook');
  await act(b, 'invite', 'alba');
  await act(b, 'remove', 'alba');
  assert.deepEqual((await post('friends', a)).incoming, []);
});

test('server deadline, eligibility, owner, duplicate requests and zero XP failures', async t => {
  const { post, signup, advance } = await setup(t);
  const a = await signup('alba');
  const b = await signup('brook');
  await post('connections', a, {action:'invite', name:'brook'});
  await post('connections', b, {action:'accept', name:'alba'});
  const start = { id: random(), minutes: 15, difficulty: 'hard' };
  const finish = { id: start.id, outcome: 'completed', xp: 9999 };
  await post('start', b, {...start, minutes: 1}, 400);
  await post('finish', b, finish, 404);
  await post('start', b, start);
  await post('start', b, start);
  await post('start', a, start, 409);
  await post('start', b, {...start, id: random()}, 409);
  await post('finish', b, finish, 409);
  advance(15);
  await post('finish', a, finish, 404);
  const replies = await Promise.all([post('finish', b, finish), post('finish', b, finish)]);
  assert.deepEqual(replies[0], { outcome: 'completed', xp: 45 });
  assert.deepEqual(replies[0], replies[1]);
  const id = random();
  await post('start', b, {...start, id});
  await post('finish', b, {id, outcome:'failed'});
  advance(16);
  assert.deepEqual(await post('finish', b, {...finish, id}), { outcome:'failed', xp:0 });
  assert.deepEqual((await post('friends', a)).ranking, [{name:'brook', xp:45}, {name:'alba', xp:0}]);
});
