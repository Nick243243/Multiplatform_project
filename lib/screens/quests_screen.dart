import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/quest.dart';
import '../state/focus_session_provider.dart';
import '../state/quest_provider.dart';
import '../state/selected_quest_provider.dart';
import '../widgets/quest_card.dart';

class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Quest quest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete quest?'),
        content: Text(
            'Remove “${quest.title}”? Your session history and XP will be kept.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(questProvider.notifier).delete(quest.id);
      if (context.mounted && ref.read(selectedQuestProvider) == quest.id) {
        ref.read(selectedQuestProvider.notifier).select(null);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not delete quest. Try again.')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sessions = ref.watch(focusSessionProvider);
    final active = sessions.asData?.value.active;
    final quests = ref.watch(questProvider);
    return ListView(padding: const EdgeInsets.all(22), children: [
      Text('My quests', style: theme.textTheme.headlineLarge),
      const SizedBox(height: 20),
      if (sessions.hasError)
        TextButton(
            onPressed: () => ref.invalidate(focusSessionProvider),
            child: const Text('Retry loading sessions')),
      if (active != null)
        Card(
            child: ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: Text(active.quest.title),
          subtitle: Text(sessions.requireValue.pending == null
              ? 'Return to active timer'
              : 'Retry saving session'),
          onTap: () => context.go('/timer'),
        )),
      if (sessions.isLoading)
        const Center(child: CircularProgressIndicator())
      else if (!sessions.hasError)
        ...quests.when<List<Widget>>(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (error, stack) => [
            const Text('Could not load quests.'),
            TextButton(
                onPressed: () => ref.invalidate(questProvider),
                child: const Text('Retry')),
          ],
          data: (items) => [
            if (items.isEmpty) ...[
              Center(
                  child: ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .25),
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: const AspectRatio(
                              aspectRatio: 2.1,
                              child: CustomPaint(painter: _Trail()))))),
              const SizedBox(height: 28),
              Text('Start your first quest',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                  'Pick a subject and a focus time. Finish your session to earn XP.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
            ],
            for (final quest
                in items.where((quest) => quest.id != active?.quest.id))
              QuestCard(
                  quest: quest,
                  onEdit: () => context.push('/quests/${quest.id}/edit'),
                  onDelete: () => _delete(context, ref, quest),
                  onSelect: active != null
                      ? null
                      : () {
                          ref
                              .read(selectedQuestProvider.notifier)
                              .select(quest.id);
                          context.go('/timer');
                        }),
            FilledButton.icon(
              onPressed: () => context.push('/quests/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Quest'),
            ),
          ],
        ),
    ]);
  }
}

// Draw at a fixed aspect ratio so the trail and flag scale together on phones and web.
class _Trail extends CustomPainter {
  const _Trail();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 420, size.height / 200);
    final paint = Paint();
    canvas.drawColor(const Color(0xffc7e8df), BlendMode.src);
    canvas.drawCircle(
        const Offset(290, 65), 38, paint..color = const Color(0xffffd477));
    canvas.drawPath(
        Path()
          ..moveTo(0, 92)
          ..lineTo(84, 36)
          ..lineTo(172, 111)
          ..lineTo(225, 59)
          ..lineTo(305, 124)
          ..lineTo(388, 52)
          ..lineTo(420, 73)
          ..lineTo(420, 200)
          ..lineTo(0, 200)
          ..close(),
        paint..color = const Color(0xff73b29d));
    canvas.drawPath(
        Path()
          ..moveTo(0, 109)
          ..quadraticBezierTo(110, 150, 244, 98)
          ..quadraticBezierTo(320, 70, 420, 133)
          ..lineTo(420, 200)
          ..lineTo(0, 200)
          ..close(),
        paint..color = const Color(0xff378577));
    canvas.drawRect(const Rect.fromLTWH(247, 48, 3, 51),
        paint..color = const Color(0xff163d34));
    canvas.drawPath(
        Path()
          ..moveTo(250, 48)
          ..lineTo(283, 56)
          ..lineTo(250, 68)
          ..close(),
        paint..color = const Color(0xffe75f32));
    canvas.drawPath(
        Path()
          ..moveTo(0, 154)
          ..quadraticBezierTo(160, 95, 420, 169)
          ..lineTo(420, 200)
          ..lineTo(0, 200)
          ..close(),
        paint..color = const Color(0xff185949));
    canvas.drawPath(
        Path()
          ..moveTo(248, 99)
          ..cubicTo(158, 118, 307, 132, 115, 200)
          ..lineTo(199, 200)
          ..cubicTo(343, 117, 184, 124, 248, 99),
        paint..color = const Color(0xfff8d49b));
    for (final (x, y, h) in [
      (40.0, 169.0, 98.0),
      (89.0, 154.0, 66.0),
      (363.0, 178.0, 94.0),
      (398.0, 187.0, 66.0)
    ]) {
      canvas.drawPath(
          Path()
            ..moveTo(x, y - h)
            ..lineTo(x + h * .3, y)
            ..lineTo(x - h * .3, y)
            ..close(),
          paint..color = const Color(0xff103f36));
    }
  }

  @override
  bool shouldRepaint(_Trail oldDelegate) => false;
}
