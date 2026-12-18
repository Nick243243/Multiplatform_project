import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiplatform_project/main.dart';
import 'package:multiplatform_project/state/focus_session_provider.dart';

void main() {
  testWidgets(
      'create, select, finish across tabs, then give up without gaining more XP',
      (tester) async {
    var now = DateTime(2026, 12, 18, 12);
    await tester.pumpWidget(ProviderScope(
        overrides: [clockProvider.overrideWithValue(() => now)],
        child: const FocusQuest()));
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('New Quest');
    await tester.enterText(find.byType(TextFormField).first, 'Read chapter');
    await tester.enterText(find.byType(TextFormField).last, 'History');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap('Medium');
    await tap('Save quest');
    await tap('Read chapter');
    expect(find.text('15:00'), findsOneWidget);
    await tap('Start');
    now = now.add(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('14:50'), findsOneWidget);
    await tap('Quests');
    expect(find.text('Return to active timer'), findsOneWidget);
    now = now.add(const Duration(minutes: 15));
    await tester.pump(const Duration(minutes: 15));
    await tester.pumpAndSettle();
    await tap('Timer');
    expect(find.text('30 XP'), findsOneWidget);
    await tap('Start');
    final transition = tester.binding.handleAppLifecycleStateChanged;
    transition(AppLifecycleState.inactive);
    transition(AppLifecycleState.hidden);
    transition(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 2));
    transition(AppLifecycleState.hidden);
    transition(AppLifecycleState.inactive);
    transition(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('13:00'), findsOneWidget);
    await tap('Give Up');
    expect(find.text('Failed · 0 XP · View history'), findsOneWidget);
    await tap('Profile');
    expect(find.text('30 XP total'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Failed')).dy,
        lessThan(tester.getTopLeft(find.text('Completed')).dy));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
