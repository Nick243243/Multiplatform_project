import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/models/study_session.dart';

void main() {
  test('session snapshots preserve timing, outcome and original quest details',
      () {
    final session = StudySession(
      id: 's1',
      quest: const Quest(
          id: 'q1',
          title: 'Proofs',
          subject: 'Math',
          difficulty: Difficulty.hard,
          minutes: 15),
      startedAt: DateTime.utc(2026, 12, 18, 12),
      deadline: DateTime.utc(2026, 12, 18, 12, 15),
    );
    for (final status in SessionStatus.values) {
      final result = SessionResult(
          session: session,
          endedAt: session.deadline,
          status: status,
          xp: status == SessionStatus.failed ? 0 : 20);
      final restored = SessionResult.fromJson(jsonDecode(jsonEncode(result)));
      expect(restored.toJson(), result.toJson());
      expect(restored.session.quest.title, 'Proofs');
    }
  });
}
