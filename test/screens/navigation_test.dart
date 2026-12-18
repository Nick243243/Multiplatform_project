import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiplatform_project/main.dart';
import 'package:multiplatform_project/router.dart';

void main() {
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
