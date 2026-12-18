import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:multiplatform_project/data/local_database.dart';
import 'package:multiplatform_project/data/quest_repository.dart';
import 'package:multiplatform_project/data/session_repository.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/models/study_session.dart';
import 'package:multiplatform_project/state/focus_session_provider.dart';
import 'package:multiplatform_project/state/progression_provider.dart';
import 'package:multiplatform_project/state/quest_provider.dart';

import 'sqlite_native.dart' if (dart.library.js_interop) 'sqlite_web.dart';

void main() {
  const quest = Quest(
      id: 'q1',
      title: 'Review maps',
      subject: 'History',
      difficulty: Difficulty.medium,
      minutes: 15);
  final start = DateTime(2026, 12, 14, 9);
  final deadline = start.add(const Duration(minutes: 15));
  final session = StudySession(
      id: 's1', quest: quest, startedAt: start, deadline: deadline);
  final completed = SessionResult(
      session: session,
      endedAt: deadline,
      status: SessionStatus.completed,
      xp: 30);

  late String path;
  late LocalDatabase database;
  late ProviderContainer container;

  void launch(DateTime now) {
    database = LocalDatabase(factory: testFactory, path: path);
    container = ProviderContainer(overrides: [
      clockProvider.overrideWithValue(() => now),
      sessionRepositoryProvider
          .overrideWithValue(SqliteSessionRepository(database)),
      questRepositoryProvider
          .overrideWithValue(SqliteQuestRepository(database)),
    ]);
  }

  Future<void> close() async {
    container.dispose();
    await database.close();
  }

  Future<FocusState> reopen(DateTime now) async {
    await close();
    launch(now);
    return container.read(focusSessionProvider.future);
  }

  setUp(() async {
    path = await testPath();
    launch(start);
    addTearDown(() async {
      await close();
      await testFactory.deleteDatabase(path);
    });
  });

  test(
      'cold start restores remaining time, awards once and preserves failed history',
      () async {
    await container.read(questProvider.future);
    await container.read(questProvider.notifier).save(quest);
    await container.read(focusSessionProvider.future);
    await container.read(focusSessionProvider.notifier).start(quest, start);

    final before = await reopen(start.add(const Duration(minutes: 5)));
    expect(before.active!.deadline.isAtSameMomentAs(deadline), isTrue);
    expect(before.history, isEmpty);
    final atDeadline = await reopen(deadline);
    expect(atDeadline.active, isNull);
    expect(atDeadline.history.single.xp, 30);
    expect(atDeadline.history.single.session.id, before.active!.id);

    final next = deadline.add(const Duration(minutes: 1));
    final owner = container.read(focusSessionProvider.notifier);
    await owner.start(quest, next);
    final id = container.read(focusSessionProvider).requireValue.active!.id;
    await owner.reconcile(next.add(const Duration(seconds: 10)), giveUpId: id);
    for (var attempt = 0; attempt < 2; attempt++) {
      final restored = await reopen(next.add(const Duration(hours: 1)));
      expect((await container.read(questProvider.future)).single.toJson(),
          quest.toJson());
      expect(restored.history.map((item) => item.status),
          [SessionStatus.failed, SessionStatus.completed]);
      expect(restored.history.first.xp, 0);
      final stats = container.read(progressionProvider);
      expect(stats.totalXp, 30);
      expect(stats.weeklyMinutes, {'History': 15});
      expect(stats.streak, 1);
      expect(stats.badges, [1]);
    }
  });

  test(
      'a late launch preserves the original deadline and snapshot after deletion',
      () async {
    final quests = SqliteQuestRepository(database);
    await quests.save(quest);
    await SqliteSessionRepository(database).start(session);
    await quests.save(const Quest(
        id: 'q1',
        title: 'Other',
        subject: 'Music',
        difficulty: Difficulty.hard,
        minutes: 60));
    expect((await quests.load()).single.title, 'Other');
    await quests.delete('q1');
    final restored = await reopen(deadline.add(const Duration(days: 1)));
    expect(await container.read(questProvider.future), isEmpty);
    expect(restored.history.single.toJson(), completed.toJson());
  });

  test('failed insert rolls back and concurrent retries count the award once',
      () async {
    final repo = SqliteSessionRepository(database);
    await repo.start(session);
    await expectLater(repo.start(session), throwsA(isA<DatabaseException>()));
    final db = await database.connection;
    await db.execute(
        "CREATE TRIGGER fail_write BEFORE INSERT ON results BEGIN SELECT RAISE(ABORT, 'save failed'); END");
    await expectLater(
        repo.finish(completed), throwsA(isA<DatabaseException>()));
    expect((await repo.loadActive())!.id, session.id);
    expect(await repo.loadHistory(), isEmpty);
    await db.execute('DROP TRIGGER fail_write');
    final results =
        await Future.wait([repo.finish(completed), repo.finish(completed)]);
    expect(results.map((item) => item.toJson()),
        [completed.toJson(), completed.toJson()]);
    await repo.start(StudySession(
        id: 's2',
        quest: quest,
        startedAt: deadline,
        deadline: deadline.add(const Duration(minutes: 15))));
    await repo.finish(completed);
    expect((await repo.loadActive())!.id, 's2');
    expect((await repo.loadHistory()).single.xp, 30);
  });

  test('v1 upgrade preserves saved records and adds active timer recovery',
      () async {
    final old = await testFactory.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
              await db.execute(
                  'CREATE TABLE quests (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
              await db.execute(
                  'CREATE TABLE results (id TEXT PRIMARY KEY, ended_at INTEGER NOT NULL, payload TEXT NOT NULL)');
              await db.insert(
                  'quests', {'id': quest.id, 'payload': jsonEncode(quest)});
              await db.insert('results', {
                'id': session.id,
                'ended_at': deadline.microsecondsSinceEpoch,
                'payload': jsonEncode(completed)
              });
            }));
    await old.close();
    expect(await (await database.connection).getVersion(), 3);
    expect(await SqliteSessionRepository(database).pending(), isEmpty);
    expect((await SqliteQuestRepository(database).load()).single.toJson(),
        quest.toJson());
    final repo = SqliteSessionRepository(database);
    expect((await repo.loadHistory()).single.toJson(), completed.toJson());
    expect(await repo.loadActive(), isNull);
  });
}
