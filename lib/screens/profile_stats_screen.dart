import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/progression.dart';
import '../state/focus_session_provider.dart';
import '../state/progression_provider.dart';
import '../widgets/progression_summary.dart';
import '../widgets/session_history_card.dart';

class ProfileStatsScreen extends ConsumerWidget {
  const ProfileStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(progressionProvider);
    final badges = stats.badges;
    return ref.watch(focusSessionProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
              child: TextButton(
                  onPressed: () => ref.invalidate(focusSessionProvider),
                  child: const Text('Retry loading history'))),
          data: (sessions) =>
              ListView(padding: const EdgeInsets.all(22), children: [
            Text('Profile & Stats', style: text.headlineLarge),
            const SizedBox(height: 18),
            ProgressionSummary(stats),
            const SizedBox(height: 24),
            Text('Badges', style: text.titleLarge),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final count in Progression.badgeThresholds)
                Chip(
                    avatar: Icon(
                        badges.contains(count)
                            ? Icons.emoji_events_rounded
                            : Icons.lock_outline,
                        semanticLabel:
                            badges.contains(count) ? 'Earned' : 'Locked',
                        size: 18),
                    label: Text(count == 1 ? 'First quest' : '$count quests')),
            ]),
            const SizedBox(height: 24),
            Text('This week', style: text.titleLarge),
            const SizedBox(height: 8),
            if (stats.weeklyMinutes.isEmpty)
              const Text('Complete a quest to see study time by subject.'),
            for (final entry in stats.weeklyMinutes.entries)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Expanded(child: Text(entry.key)),
                    Text('${entry.value} min')
                  ])),
            const SizedBox(height: 24),
            Text('Session history', style: text.titleLarge),
            const SizedBox(height: 8),
            if (sessions.history.isEmpty) const Text('No sessions yet.'),
            for (final result in sessions.history) SessionHistoryCard(result),
          ]),
        );
  }
}
