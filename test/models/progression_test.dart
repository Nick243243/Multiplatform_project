import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/progression.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/models/study_session.dart';

void main() {
  final monday = DateTime(2026, 12, 14, 12);
  Quest quest(Difficulty difficulty, {String subject = 'Math'}) => Quest(
      id: 'q1',
      title: 'Review',
      subject: subject,
      difficulty: difficulty,
      minutes: 30);

  SessionResult result(int day,
      {int xp = 30, String subject = 'Math', bool failed = false}) {
    final end = monday.add(Duration(days: day));
    return SessionResult(
      session: StudySession(
          id: newRecordId(),
          quest: quest(Difficulty.easy, subject: subject),
          startedAt: end.subtract(const Duration(minutes: 30)),
          deadline: end),
      endedAt: end,
      status: failed ? SessionStatus.failed : SessionStatus.completed,
      xp: failed ? 0 : xp,
    );
  }

  test('duration and difficulty determine awards, stored XP determines level',
      () {
    expect(Difficulty.values.map((d) => completionXp(quest(d))), [30, 60, 90]);
    final before = Progression.fromHistory([result(0, xp: 99)], monday);
    expect(before.level, 1);
    expect(before.levelXp, 99);
    final after = Progression.fromHistory([result(0, xp: 100)], monday);
    expect(after.level, 2);
    expect(after.levelXp, 0);
  });

  test(
      'Monday resets subject totals, failures and duplicate days do not extend streaks',
      () {
    final history = [
      result(-3),
      result(-1),
      result(0),
      result(0),
      result(0, subject: 'Art'),
      result(0, failed: true)
    ];
    final stats = Progression.fromHistory(history, monday);
    expect(stats.weeklyMinutes, {'Math': 60, 'Art': 30});
    expect(stats.streak, 2);
    expect(stats.badges, [1, 5]);
    expect(stats.totalXp, 150);
    expect(
        Progression.fromHistory(history, monday.add(const Duration(days: 1)))
            .streak,
        2);
    expect(
        Progression.fromHistory(history, monday.add(const Duration(days: 2)))
            .streak,
        0);
    expect(
        Progression.fromHistory(
                [...history, ...List.generate(5, (_) => result(0))], monday)
            .badges,
        [1, 5, 10]);
  });
}
