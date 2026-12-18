import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multiplatform_project/models/difficulty.dart';
import 'package:multiplatform_project/models/quest.dart';

void main() {
  test('quest survives JSON storage with every difficulty', () {
    for (final difficulty in Difficulty.values) {
      final quest = Quest(
          id: newRecordId(),
          title: 'Review maps',
          subject: 'Geography',
          difficulty: difficulty,
          minutes: 30);
      final copy = Quest.fromJson(jsonDecode(jsonEncode(quest)));
      expect(copy.toJson(), quest.toJson());
    }
  });
}
