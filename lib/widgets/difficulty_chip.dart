import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';

class DifficultyChip extends StatelessWidget {
  const DifficultyChip(this.difficulty, {super.key});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (difficulty) {
      Difficulty.easy => (const Color(0xffdef2e5), const Color(0xff195c48)),
      Difficulty.medium => (const Color(0xffffebc6), const Color(0xff84480b)),
      Difficulty.hard => (const Color(0xffffdfd6), const Color(0xff923727)),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(difficulty.label,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
