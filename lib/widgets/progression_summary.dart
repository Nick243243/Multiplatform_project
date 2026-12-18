import 'package:material_ui/material_ui.dart';

import '../models/progression.dart';

class ProgressionSummary extends StatelessWidget {
  const ProgressionSummary(this.stats, {super.key});

  final Progression stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: const Color(0xff164f42),
          borderRadius: BorderRadius.circular(22)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Level ${stats.level}',
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          Text('${stats.totalXp} XP total'),
          const SizedBox(height: 18),
          LinearProgressIndicator(
            minHeight: 10,
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xffffce72),
            backgroundColor: Colors.white24,
            value: stats.levelXp / Progression.xpPerLevel,
          ),
          const SizedBox(height: 8),
          Text('${Progression.xpPerLevel - stats.levelXp} XP to next level'),
          const Divider(height: 32, color: Colors.white30),
          Text('${stats.streak}-day streak  ·  ${stats.completions} completed'),
        ]),
      ),
    );
  }
}
