import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quest_repository.dart';
import '../models/quest.dart';

final questRepositoryProvider = Provider((ref) => QuestRepository());
final questProvider = AsyncNotifierProvider<Quests, List<Quest>>(Quests.new);

class Quests extends AsyncNotifier<List<Quest>> {
  @override
  Future<List<Quest>> build() => ref.watch(questRepositoryProvider).load();

  Future<void> save(Quest quest) async {
    final repository = ref.read(questRepositoryProvider);
    await repository.save(quest);
    final quests = await repository.load();
    if (ref.mounted) state = AsyncData(quests);
  }
}
