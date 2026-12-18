import 'dart:convert';

import '../models/study_session.dart';
import 'local_database.dart';

abstract interface class SessionRepository {
  factory SessionRepository() = MemorySessionRepository;
  Future<StudySession?> loadActive();
  Future<List<SessionResult>> loadHistory();
  Future<void> start(StudySession session);
  Future<SessionResult> finish(SessionResult result);
  Future<List<SessionResult>> pending();
  Future<void> acknowledge(String id);
}

class MemorySessionRepository implements SessionRepository {
  StudySession? _active;
  final _results = <String, SessionResult>{};
  final _pending = <String>{};

  @override
  Future<List<SessionResult>> pending() async =>
      List.unmodifiable(_pending.map((id) => _results[id]!));

  @override
  Future<void> acknowledge(String id) async {
    _pending.remove(id);
  }

  @override
  Future<StudySession?> loadActive() async => _active;

  @override
  Future<List<SessionResult>> loadHistory() async {
    final history = _results.values.toList()
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    return List.unmodifiable(history);
  }

  @override
  Future<void> start(StudySession session) async {
    if (_active != null || _results.containsKey(session.id)) {
      throw StateError('A session is already running or finalized.');
    }
    _active = session;
  }

  @override
  Future<SessionResult> finish(SessionResult result) async {
    final id = result.session.id;
    final saved = _results[id];
    if (saved != null) return saved;
    if (_active?.id != id) throw StateError('Session is no longer active.');
    _results[id] = result;
    if (result.session.ranked) _pending.add(id);
    _active = null;
    return result;
  }
}

class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository(this.database);
  final LocalDatabase database;

  @override
  Future<List<SessionResult>> pending() async {
    final db = await database.connection;
    final rows = await db.query('results',
        where: 'sync_pending = 1', orderBy: 'ended_at');
    return List.unmodifiable(rows.map(_readResult));
  }

  @override
  Future<void> acknowledge(String id) async {
    final db = await database.connection;
    await db.update('results', {'sync_pending': 0},
        where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<StudySession?> loadActive() async {
    final db = await database.connection;
    final rows = await db.query('active_session');
    if (rows.isEmpty) return null;
    return StudySession.fromJson(jsonDecode(rows.single['payload'] as String));
  }

  SessionResult _readResult(Map<String, Object?> row) =>
      SessionResult.fromJson(jsonDecode(row['payload'] as String));

  @override
  Future<List<SessionResult>> loadHistory() async {
    final db = await database.connection;
    final rows =
        await db.query('results', orderBy: 'ended_at DESC, rowid DESC');
    return List.unmodifiable(rows.map(_readResult));
  }

  @override
  Future<void> start(StudySession session) async {
    final db = await database.connection;
    await db.transaction((tx) async {
      final previous =
          await tx.query('results', where: 'id = ?', whereArgs: [session.id]);
      if (previous.isNotEmpty) throw StateError('Session already finalized.');
      await tx.insert('active_session', {
        'slot': 1,
        'id': session.id,
        'payload': jsonEncode(session),
      });
    });
  }

  @override
  Future<SessionResult> finish(SessionResult result) async {
    final db = await database.connection;
    final id = result.session.id;
    return db.transaction((tx) async {
      // A retry after a lost response must also leave any newer timer alone.
      final previous =
          await tx.query('results', where: 'id = ?', whereArgs: [id]);
      if (previous.isNotEmpty) return _readResult(previous.single);
      final removed =
          await tx.delete('active_session', where: 'id = ?', whereArgs: [id]);
      if (removed != 1) throw StateError('Session is no longer active.');
      await tx.insert('results', {
        'id': id,
        'sync_pending': result.session.ranked ? 1 : 0,
        'ended_at': result.endedAt.microsecondsSinceEpoch,
        'payload': jsonEncode(result),
      });
      return result;
    });
  }
}
