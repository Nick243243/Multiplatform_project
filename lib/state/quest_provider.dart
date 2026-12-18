import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quest_repository.dart';
import '../models/quest.dart';
import 'account_provider.dart';

final questRepositoryProvider = Provider((ref) {
  ref.watch(accountProvider);
  final db = ref.watch(studyDatabaseProvider);
  return db == null ? QuestRepository() : SqliteQuestRepository(db);
});
final questProvider = AsyncNotifierProvider<Quests, List<Quest>>(Quests.new);

class Quests extends AsyncNotifier<List<Quest>> {
  @override
  Future<List<Quest>> build() => ref.watch(questRepositoryProvider).load();

  Future<void> save(Quest quest) async {
    final repository = ref.read(questRepositoryProvider);
    await repository.save(quest);
    final quests = await repository.load();
    if (ref.mounted && repository == ref.read(questRepositoryProvider)) {
      state = AsyncData(quests);
    }
  }

  Future<void> delete(String id) async {
    final repository = ref.read(questRepositoryProvider);
    await repository.delete(id);
    final quests = await repository.load();
    if (ref.mounted && repository == ref.read(questRepositoryProvider)) {
      state = AsyncData(quests);
    }
  }
}
