import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/screens/new_quest_screen.dart';

void main() {
  testWidgets(
      'rejects blank and overlong titles, accepts 80 characters and selected settings',
      (tester) async {
    Quest? saved;
    await tester.pumpWidget(MaterialApp(
        home: NewQuestScreen(
      durations: const [15, 30],
      onSave: (quest) async {
        saved = quest;
      },
      onSaved: () {},
    )));
    final title = find.byType(TextFormField).first;
    final submit = find.text('Save quest');
    await tester.enterText(find.byType(TextFormField).last, 'History');
    for (final text in ['', '   ', 'x' * 81]) {
      await tester.enterText(title, text);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(
          find.text(text.length > 80
              ? 'Use 80 characters or fewer.'
              : 'Enter a quest title.'),
          findsOneWidget);
      expect(saved, isNull);
    }
    await tester.enterText(title, 'x' * 80);
    await tester.tap(find.text('Hard'));
    await tester.tap(find.text('30 min'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(saved!.title.length, 80);
    expect(saved!.subject, 'History');
    expect(saved!.difficulty, Difficulty.hard);
    expect(saved!.minutes, 30);
  });

  testWidgets(
      'a failed save can be retried on a narrow phone with enlarged text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ids = <String>[];
    var finished = false;
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
      child: NewQuestScreen(
          durations: const [15, 30, 60],
          onSave: (quest) async {
            ids.add(quest.id);
            if (ids.length == 1) throw StateError('Storage unavailable');
          },
          onSaved: () => finished = true),
    )));
    await tester.enterText(find.byType(TextFormField).first, 'Grammar');
    await tester.enterText(find.byType(TextFormField).last, 'Italian');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    for (var attempt = 0; attempt < 2; attempt++) {
      final submit = find.text('Save quest');
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(finished, attempt == 1);
    }
    expect(ids.first, ids.last);
    expect(tester.takeException(), isNull);
  });
}
