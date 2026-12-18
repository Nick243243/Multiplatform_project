import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/friends.dart';
import '../state/account_provider.dart';
import '../state/friends_provider.dart';

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _username = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !ref.read(friendsProvider).loading) {
        ref.read(friendsProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    await ref.read(friendsProvider.notifier).change('invite', _username.text);
    if (mounted && ref.read(friendsProvider).error == null) _username.clear();
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountProvider);
    final state = ref.watch(friendsProvider);
    final theme = Theme.of(context);
    final board = state.board;
    final controller = ref.read(friendsProvider.notifier);
    return ListView(padding: const EdgeInsets.all(22), children: [
      Text('Friends', style: theme.textTheme.headlineLarge),
      const SizedBox(height: 16),
      if (account == null) ...[
        const Icon(Icons.people_outline_rounded, size: 72),
        const SizedBox(height: 18),
        Text('Study together',
            textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
            'Sign in to invite friends and compare XP. Guest quests and history stay on this device.',
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        FilledButton(
            onPressed: () => context.push('/sign-in'),
            child: const Text('Sign in or register')),
      ] else ...[
        Row(children: [
          Expanded(
              child:
                  Text('@${account.name}', style: theme.textTheme.titleMedium)),
          TextButton(
              onPressed: () {
                _username.clear();
                ref.read(accountProvider.notifier).signOut();
              },
              child: const Text('Sign out')),
        ]),
        const SizedBox(height: 14),
        TextField(
            controller: _username,
            autocorrect: false,
            enabled: !state.loading,
            onSubmitted: (_) => _invite(),
            decoration: InputDecoration(
                labelText: 'Friend username',
                suffixIcon: IconButton(
                    tooltip: 'Send invitation',
                    onPressed: state.loading ? null : _invite,
                    icon: const Icon(Icons.person_add_alt_1_rounded)))),
        const SizedBox(height: 16),
        if (state.loading)
          const LinearProgressIndicator(semanticsLabel: 'Updating Friends'),
        if (state.pending > 0) Text('Sessions awaiting sync: ${state.pending}'),
        if (state.error != null) ...[
          Semantics(
              liveRegion: true,
              child: Text(state.error!,
                  style: TextStyle(color: theme.colorScheme.error))),
          TextButton(
              onPressed: controller.refresh,
              child: const Text('Retry refresh')),
        ],
        if (board != null) ...[
          for (final name in board.incoming)
            _Invitation(
                name: name,
                busy: state.loading,
                onAction: (action) => controller.change(action, name)),
          for (final name in board.outgoing)
            ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(name),
                subtitle: const Text('Invitation sent'),
                trailing: IconButton(
                    tooltip: 'Cancel invitation',
                    icon: const Icon(Icons.close),
                    onPressed: state.loading
                        ? null
                        : () => controller.change('remove', name))),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: Text('All-time XP', style: theme.textTheme.titleLarge)),
            IconButton(
                tooltip: 'Refresh ranking',
                icon: const Icon(Icons.refresh),
                onPressed: state.loading ? null : controller.refresh),
          ]),
          if (board.ranking.length == 1)
            const Text('Your ranking will include friends once they accept.'),
          for (final (index, entry) in board.ranking.indexed)
            _RankingRow(
                rank: index + 1,
                entry: entry,
                isSelf: entry.name == account.name,
                onAction: state.loading
                    ? null
                    : (action) => controller.change(action, entry.name)),
          const SizedBox(height: 12),
          const Text(
              'Only sessions started with a server connection earn shared XP. Personal XP stays on this device.'),
          for (final name in board.blocked)
            ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(name),
                trailing: TextButton(
                    onPressed: state.loading
                        ? null
                        : () => controller.change('unblock', name),
                    child: const Text('Unblock'))),
        ],
      ],
    ]);
  }
}

class _Invitation extends StatelessWidget {
  const _Invitation(
      {required this.name, required this.busy, required this.onAction});
  final String name;
  final bool busy;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) => Card(
          child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('@$name invited you',
              style: Theme.of(context).textTheme.titleMedium),
          Wrap(children: [
            for (final action in ['Accept', 'Decline', 'Block'])
              TextButton(
                  onPressed: busy ? null : () => onAction(action.toLowerCase()),
                  child: Text(action)),
          ]),
        ]),
      ));
}

class _RankingRow extends StatelessWidget {
  const _RankingRow(
      {required this.rank,
      required this.entry,
      required this.isSelf,
      required this.onAction});
  final int rank;
  final Ranking entry;
  final bool isSelf;
  final ValueChanged<String>? onAction;

  @override
  Widget build(BuildContext context) => Card(
        color: isSelf ? Theme.of(context).colorScheme.secondaryContainer : null,
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Text('#$rank', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(isSelf ? '${entry.name} (you)' : entry.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('${entry.xp} XP'),
                  ])),
              if (!isSelf)
                PopupMenuButton<String>(
                  tooltip: 'Manage ${entry.name}',
                  onSelected: onAction,
                  enabled: onAction != null,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: 'remove', child: Text('Remove friend')),
                    PopupMenuItem(value: 'block', child: Text('Block')),
                  ],
                ),
            ])),
      );
}
