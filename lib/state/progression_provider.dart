import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/progression.dart';
import 'focus_session_provider.dart';

final progressionProvider = Provider((ref) {
  final history = ref.watch(
      focusSessionProvider.select((value) => value.asData?.value.history));
  final now = ref.watch(clockProvider)().toLocal();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final refresh = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(refresh.cancel);
  return Progression.fromHistory(history ?? const [], now);
});
