import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/data/session_repository.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/models/study_session.dart';

void main() {
  test(
      'a repeated finish returns the original result and preserves the next active session',
      () async {
    final repository = SessionRepository();
    StudySession session(int hour) => StudySession(
          id: 's$hour',
          quest: const Quest(
              id: 'q1',
              title: 'Cells',
              subject: 'Biology',
              difficulty: Difficulty.easy,
              minutes: 15),
          startedAt: DateTime.utc(2026, 1, 1, hour),
          deadline: DateTime.utc(2026, 1, 1, hour, 15),
        );
    final first = session(9);
    final second = session(10);
    await repository.start(first);
    await expectLater(repository.start(second), throwsStateError);
    final completed = SessionResult(
        session: first,
        endedAt: first.deadline,
        status: SessionStatus.completed,
        xp: 10);
    await repository.finish(completed);
    await repository.start(second);
    expect(await repository.finish(completed), same(completed));
    expect(await repository.loadActive(), same(second));
    final failed = SessionResult(
        session: second,
        endedAt: second.startedAt,
        status: SessionStatus.failed,
        xp: 0);
    await repository.finish(failed);
    expect(await repository.loadActive(), isNull);
    expect(await repository.loadHistory(), [failed, completed]);
  });
}
