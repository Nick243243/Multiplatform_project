import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiplatform_project/data/quest_repository.dart';
import 'package:multiplatform_project/main.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/router.dart';
import 'package:multiplatform_project/state/quest_provider.dart';
import 'package:multiplatform_project/state/selected_quest_provider.dart';

void main() {
  testWidgets('edit by ID, cancel deletion, then confirm and clear selection',
      (tester) async {
    final repository = QuestRepository();
    await repository.save(const Quest(
        id: 'q1',
        title: 'Vocabulary',
        subject: 'Latin',
        difficulty: Difficulty.hard,
        minutes: 60));
    final container = ProviderContainer(
        overrides: [questRepositoryProvider.overrideWithValue(repository)]);
    container.read(selectedQuestProvider.notifier).select('q1');
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const FocusQuest()));
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Manage Vocabulary'));
    await tap(find.text('Edit'));
    expect(find.text('Edit quest'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Inflections');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap(find.text('Save quest'));
    final updated = (await repository.load()).single;
    expect(updated.id, 'q1');
    expect(updated.title, 'Inflections');
    expect(updated.difficulty, Difficulty.hard);
    expect(updated.minutes, 60);
    for (final choice in ['Cancel', 'Delete']) {
      await tap(find.byTooltip('Manage Inflections'));
      await tap(find.text('Delete'));
      await tap(find.text(choice));
      expect((await repository.load()).isEmpty, choice == 'Delete');
    }
    expect(container.read(selectedQuestProvider), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets(
      'open a form, go back, select each tab and recover from an unknown URL',
      (tester) async {
    final container = ProviderContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const FocusQuest()));
    await tester.pumpAndSettle();
    expect(find.text('My quests'), findsOneWidget);
    await tester.ensureVisible(find.text('New Quest'));
    await tester.tap(find.text('New Quest'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Start your first quest'), findsOneWidget);
    await tester.tap(find.text('Timer'));
    await tester.pumpAndSettle();
    expect(find.text('Choose quest'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Level 1'), findsOneWidget);
    container.read(routerProvider).go('/unknown');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to quests'));
    await tester.pumpAndSettle();
    expect(find.text('My quests'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
