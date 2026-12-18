import 'package:material_ui/material_ui.dart';

import '../models/study_session.dart';

class SessionHistoryCard extends StatelessWidget {
  const SessionHistoryCard(this.result, {super.key});

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    final completed = result.status == SessionStatus.completed;
    final quest = result.session.quest;
    final end = result.endedAt.toLocal();
    final date = MaterialLocalizations.of(context).formatShortDate(end);
    final time = TimeOfDay.fromDateTime(end).format(context);
    final minutes = end.difference(result.session.startedAt).inMinutes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(quest.title, style: Theme.of(context).textTheme.titleMedium),
          Text('${quest.subject} · $minutes min · $date $time'),
          const SizedBox(height: 8),
          Wrap(spacing: 12, children: [
            Text(completed ? 'Completed' : 'Failed',
                style: TextStyle(
                  color: completed
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                )),
            Text('+${result.xp} XP'),
          ]),
        ]),
      ),
    );
  }
}
