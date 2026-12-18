import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/data/quest_repository.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';

void main() {
  test('save updates the same ID and previous reads stay intact', () async {
    final repository = QuestRepository();
    Quest quest(String title) => Quest(
        id: 'one',
        title: title,
        subject: 'Latin',
        difficulty: Difficulty.medium,
        minutes: 30);
    expect(await repository.load(), isEmpty);
    await repository.save(quest('Verbs'));
    final original = await repository.load();
    await repository.save(quest('Nouns'));
    expect((await repository.load()).single.title, 'Nouns');
    await repository.delete('one');
    expect(await repository.load(), isEmpty);
    expect(original.single.title, 'Verbs');
    expect(original.clear, throwsUnsupportedError);
  });
}
