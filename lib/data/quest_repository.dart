import 'dart:convert';

import '../models/quest.dart';
import 'local_database.dart';

abstract interface class QuestRepository {
  factory QuestRepository() = MemoryQuestRepository;
  Future<List<Quest>> load();
  Future<void> save(Quest quest);
  Future<void> delete(String id);
}

class MemoryQuestRepository implements QuestRepository {
  final _quests = <String, Quest>{};

  @override
  Future<List<Quest>> load() async => List.unmodifiable(_quests.values);

  @override
  Future<void> save(Quest quest) async {
    _quests[quest.id] = quest;
  }

  @override
  Future<void> delete(String id) async {
    _quests.remove(id);
  }
}

class SqliteQuestRepository implements QuestRepository {
  SqliteQuestRepository(this.database);
  final LocalDatabase database;

  @override
  Future<List<Quest>> load() async {
    final db = await database.connection;
    final rows = await db.query('quests', orderBy: 'rowid');
    return List.unmodifiable(rows
        .map((row) => Quest.fromJson(jsonDecode(row['payload'] as String))));
  }

  @override
  Future<void> save(Quest quest) async {
    final db = await database.connection;
    final values = {'id': quest.id, 'payload': jsonEncode(quest)};
    await db.transaction((tx) async {
      final changed = await tx
          .update('quests', values, where: 'id = ?', whereArgs: [quest.id]);
      if (changed == 0) await tx.insert('quests', values);
    });
  }

  @override
  Future<void> delete(String id) async {
    final db = await database.connection;
    await db.delete('quests', where: 'id = ?', whereArgs: [id]);
  }
}
