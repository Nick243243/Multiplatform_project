import 'dart:math';

import 'difficulty.dart';

String newRecordId() {
  final random = Random.secure();
  return List.generate(
      16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.subject,
    required this.difficulty,
    required this.minutes,
  });

  final String id;
  final String title;
  final String subject;
  final Difficulty difficulty;
  final int minutes;

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'difficulty': difficulty.name,
        'minutes': minutes,
      };

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: json['subject'] as String,
        difficulty: Difficulty.values.byName(json['difficulty'] as String),
        minutes: json['minutes'] as int,
      );
}
