import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/focus_session_provider.dart';
import '../state/progression_provider.dart';
import '../state/friends_provider.dart';
import '../state/account_provider.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell(
      {super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  ConsumerState<MainNavigationShell> createState() =>
      _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  static const paths = ['/quests', '/timer', '/profile', '/friends'];
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ref.listenManual(focusSessionProvider, (previous, next) {
      final history = next.asData?.value.history;
      if (history != null &&
          history != previous?.asData?.value.history &&
          ref.read(accountProvider) != null) {
        ref.read(friendsProvider.notifier).refresh();
      }
    });
    _lifecycle = AppLifecycleListener(onResume: () {
      ref
          .read(focusSessionProvider.notifier)
          .reconcile(ref.read(clockProvider)());
      ref.invalidate(progressionProvider);
      ref.read(friendsProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final xp = ref.watch(progressionProvider).totalXp;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
                child: Row(children: [
                  const Icon(Icons.landscape_rounded,
                      color: Color(0xff12614e), size: 32),
                  const SizedBox(width: 8),
                  Expanded(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('FocusQuest',
                              style: Theme.of(context).textTheme.titleLarge))),
                  const SizedBox(width: 8),
                  const Icon(Icons.bolt_rounded, color: Color(0xffb96509)),
                  Text('$xp XP',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ),
              Expanded(child: widget.child),
            ]),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: paths.indexOf(widget.path).clamp(0, paths.length - 1),
        onDestinationSelected: (index) => context.go(paths[index]),
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag_rounded),
              label: 'Quests'),
          NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer_rounded),
              label: 'Timer'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile'),
          NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Friends'),
        ],
      ),
    );
  }
}
