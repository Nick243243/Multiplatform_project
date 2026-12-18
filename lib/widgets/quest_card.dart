import 'package:material_ui/material_ui.dart';

import '../models/quest.dart';
import 'difficulty_chip.dart';

class QuestCard extends StatelessWidget {
  const QuestCard({super.key, required this.quest, required this.onSelect});

  final Quest quest;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(quest.subject,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text(quest.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DifficultyChip(quest.difficulty),
                        Text('${quest.minutes} min'),
                      ]),
                ])),
            if (onSelect != null) const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      ),
    );
  }
}
