import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/data/quest_repository.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/state/quest_provider.dart';

void main() {
  test(
      'saving through state replaces the quest list using the injected repository',
      () async {
    final repository = QuestRepository();
    final container = ProviderContainer.test(
        overrides: [questRepositoryProvider.overrideWithValue(repository)]);
    final initial = await container.read(questProvider.future);
    const quest = Quest(
        id: 'q1',
        title: 'Trees',
        subject: 'Botany',
        difficulty: Difficulty.easy,
        minutes: 60);
    await container.read(questProvider.notifier).save(quest);
    expect(initial, isEmpty);
    expect(container.read(questProvider).requireValue, [quest]);
    expect(await repository.load(), [quest]);
  });
}
