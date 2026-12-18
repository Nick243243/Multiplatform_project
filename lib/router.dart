import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/focus_timer_screen.dart';
import 'screens/new_quest_screen.dart';
import 'screens/profile_stats_screen.dart';
import 'screens/quests_screen.dart';
import 'screens/friends_screen.dart';
import 'screens/sign_in_screen.dart';
import 'state/quest_provider.dart';
import 'state/focus_session_provider.dart';
import 'widgets/main_navigation_shell.dart';

final routerProvider = Provider((ref) {
  const durations = [15, 30, 60];
  final router = GoRouter(
    initialLocation: '/quests',
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainNavigationShell(
          path: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
              path: '/quests',
              pageBuilder: (_, state) =>
                  const NoTransitionPage(child: QuestsScreen())),
          GoRoute(
              path: '/timer',
              pageBuilder: (_, state) =>
                  const NoTransitionPage(child: FocusTimerScreen())),
          GoRoute(
              path: '/profile',
              pageBuilder: (_, state) =>
                  const NoTransitionPage(child: ProfileStatsScreen())),
          GoRoute(
              path: '/friends',
              pageBuilder: (_, state) =>
                  const NoTransitionPage(child: FriendsScreen())),
        ],
      ),
      GoRoute(
        path: '/sign-in',
        builder: (_, state) => const SignInScreen(),
      ),
      GoRoute(
          path: '/quests/new',
          builder: (context, state) => NewQuestScreen(
                durations: durations,
                onSave: (quest) => ref.read(questProvider.notifier).save(quest),
                onSaved: () => context.go('/quests'),
              )),
      GoRoute(
        path: '/quests/:id/edit',
        builder: (context, state) => Consumer(builder: (context, ref, child) {
          final id = state.pathParameters['id'];
          final sessions = ref.watch(focusSessionProvider);
          final quests = ref.watch(questProvider);
          final quest =
              quests.asData?.value.where((item) => item.id == id).firstOrNull;
          if (quests.isLoading || sessions.isLoading) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (quest == null ||
              sessions.hasError ||
              sessions.requireValue.active?.quest.id == id) {
            return Scaffold(
                body: Center(
                    child: TextButton(
              onPressed: () => context.go('/quests'),
              child:
                  const Text('Quest unavailable for editing. Back to quests'),
            )));
          }
          return NewQuestScreen(
            key: ValueKey(id),
            initial: quest,
            durations: durations,
            onSave: (updated) => ref.read(questProvider.notifier).save(updated),
            onSaved: () => context.go('/quests'),
          );
        }),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Page not found'),
        TextButton(
            onPressed: () => context.go('/quests'),
            child: const Text('Back to quests')),
      ])),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});
