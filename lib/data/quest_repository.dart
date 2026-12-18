import '../models/quest.dart';

class QuestRepository {
  final _quests = <String, Quest>{};

  Future<List<Quest>> load() async => List.unmodifiable(_quests.values);

  Future<void> save(Quest quest) async {
    _quests[quest.id] = quest;
  }

  Future<void> delete(String id) async {
    _quests.remove(id);
  }
}
