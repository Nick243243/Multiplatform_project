import 'difficulty.dart';
import 'quest.dart';
import 'study_session.dart';

int completionXp(Quest quest) {
  final rate = switch (quest.difficulty) {
    Difficulty.easy => 1,
    Difficulty.medium => 2,
    Difficulty.hard => 3,
  };
  return rate * quest.minutes;
}

// Store local calendar dates as UTC midnights so a day step is always 24 hours.
DateTime _day(DateTime timestamp) {
  final local = timestamp.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

class Progression {
  const Progression._(
      this.totalXp, this.streak, this.completions, this.weeklyMinutes);

  final int totalXp;
  final int streak;
  final int completions;
  final Map<String, int> weeklyMinutes;

  static const xpPerLevel = 100;
  static const badgeThresholds = [1, 5, 10];
  int get level => 1 + totalXp ~/ xpPerLevel;
  int get levelXp => totalXp % xpPerLevel;
  List<int> get badges =>
      badgeThresholds.where((count) => completions >= count).toList();

  factory Progression.fromHistory(List<SessionResult> history, DateTime now) {
    final today = _day(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final days = <DateTime>{};
    final minutes = <String, int>{};
    var xp = 0;
    var count = 0;
    for (final result in history) {
      if (result.status != SessionStatus.completed) continue;
      xp += result.xp;
      count++;
      final day = _day(result.endedAt);
      days.add(day);
      if (!day.isBefore(monday) && !day.isAfter(today)) {
        final quest = result.session.quest;
        minutes[quest.subject] = (minutes[quest.subject] ?? 0) + quest.minutes;
      }
    }

    const oneDay = Duration(days: 1);
    var cursor = days.contains(today) ? today : today.subtract(oneDay);
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(oneDay);
    }
    return Progression._(xp, streak, count, Map.unmodifiable(minutes));
  }
}
