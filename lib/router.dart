import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/focus_timer_screen.dart';
import 'screens/new_quest_screen.dart';
import 'screens/profile_stats_screen.dart';
import 'screens/quests_screen.dart';
import 'state/quest_provider.dart';
import 'widgets/main_navigation_shell.dart';

final routerProvider = Provider((ref) {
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
        ],
      ),
      GoRoute(
          path: '/quests/new',
          builder: (context, state) => NewQuestScreen(
                durations: const [15, 30, 60],
                onSave: (quest) => ref.read(questProvider.notifier).save(quest),
                onSaved: () => context.go('/quests'),
              )),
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
