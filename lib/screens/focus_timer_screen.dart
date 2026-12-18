import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/quest.dart';
import '../models/study_session.dart';
import '../state/focus_session_provider.dart';
import '../state/account_provider.dart';
import '../state/quest_provider.dart';
import '../state/selected_quest_provider.dart';
import '../widgets/difficulty_chip.dart';

class FocusTimerScreen extends ConsumerWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(focusSessionProvider);
    final selectedId = ref.watch(selectedQuestProvider);
    final quests = ref.watch(questProvider).asData?.value;
    final selected =
        quests?.where((quest) => quest.id == selectedId).firstOrNull;
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(22), children: [
      Text('Focus timer', style: theme.textTheme.headlineLarge),
      const SizedBox(height: 24),
      sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => TextButton(
            onPressed: () => ref.invalidate(focusSessionProvider),
            child: const Text('Retry loading sessions')),
        data: (data) {
          final active = data.active;
          final quest = active?.quest ?? selected;
          if (quest == null) {
            return Column(children: [
              const Icon(Icons.timer_outlined, size: 72),
              const SizedBox(height: 20),
              const Text('Select a quest to start a focus session.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(
                  onPressed: () => context.go('/quests'),
                  child: const Text('Choose quest')),
            ]);
          }
          final clock = ref.watch(clockProvider);
          final owner = ref.read(focusSessionProvider.notifier);
          final last = data.history.firstOrNull;
          final signedIn = ref.watch(accountProvider) != null;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(quest.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(quest.subject),
                      DifficultyChip(quest.difficulty)
                    ]),
                const SizedBox(height: 24),
                if (active != null && signedIn)
                  Text(
                      active.ranked
                          ? 'Eligible for shared XP'
                          : 'Personal XP only · Timer started without server confirmation',
                      textAlign: TextAlign.center),
                if (data.pending != null) ...[
                  const Text('Could not save your result.'),
                  FilledButton(
                      onPressed: owner.retry, child: const Text('Retry save')),
                ] else ...[
                  _Countdown(
                      key: ValueKey(active?.id),
                      quest: quest,
                      active: active,
                      clock: clock),
                  const SizedBox(height: 24),
                  if (data.saving)
                    const Center(child: CircularProgressIndicator())
                  else if (active == null) ...[
                    if (data.startFailed)
                      const Text('Could not start the session. Try again.'),
                    FilledButton.icon(
                        onPressed: () => owner.start(quest, clock()),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start')),
                    if (last != null && last.session.quest.id == quest.id)
                      TextButton(
                          onPressed: () => context.go('/profile'),
                          child: Text(last.status == SessionStatus.completed
                              ? 'Completed · +${last.xp} XP · View history'
                              : 'Failed · 0 XP · View history')),
                  ] else
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          foregroundColor: theme.colorScheme.error),
                      onPressed: () =>
                          owner.reconcile(clock(), giveUpId: active.id),
                      child: const Text('Give Up'),
                    ),
                ],
              ]);
        },
      ),
    ]);
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown(
      {super.key,
      required this.quest,
      required this.active,
      required this.clock});

  final Quest quest;
  final StudySession? active;
  final DateTime Function() clock;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.active != null) {
      _timer =
          Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.quest.minutes * 60;
    final remaining = widget.active?.deadline.difference(widget.clock());
    final seconds = remaining == null
        ? total
        : (remaining.inMilliseconds / 1000).ceil().clamp(0, total);
    final minutesText = (seconds ~/ 60).toString().padLeft(2, '0');
    final secondsText = (seconds % 60).toString().padLeft(2, '0');
    final diameter =
        (MediaQuery.sizeOf(context).height * .29).clamp(150.0, 248.0);
    return Center(
        child: SizedBox.square(
            dimension: diameter,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                  child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                        value: seconds / total,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        backgroundColor: const Color(0xffdae7de),
                      ))),
              Padding(
                  padding: const EdgeInsets.all(28),
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('$minutesText:$secondsText',
                          semanticsLabel:
                              '${seconds ~/ 60} minutes ${seconds % 60} seconds remaining',
                          style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()])))),
            ])));
  }
}
