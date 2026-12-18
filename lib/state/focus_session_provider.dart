import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_repository.dart';
import '../models/progression.dart';
import '../models/quest.dart';
import '../models/study_session.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final sessionRepositoryProvider = Provider((ref) => SessionRepository());
final focusSessionProvider =
    AsyncNotifierProvider<FocusSessions, FocusState>(FocusSessions.new);

class FocusState {
  const FocusState(this.history,
      {this.active,
      this.saving = false,
      this.pending,
      this.startFailed = false});

  final List<SessionResult> history;
  final StudySession? active;
  final bool saving;
  final SessionResult? pending;
  final bool startFailed;
}

class FocusSessions extends AsyncNotifier<FocusState> {
  Timer? _deadlineTimer;

  @override
  Future<FocusState> build() async {
    ref.onDispose(() => _deadlineTimer?.cancel());
    final repository = ref.watch(sessionRepositoryProvider);
    final active = await repository.loadActive();
    final history = await repository.loadHistory();
    if (active != null && ref.mounted) _schedule(active);
    return FocusState(history, active: active);
  }

  void _schedule(StudySession session) {
    _deadlineTimer?.cancel();
    final now = ref.read(clockProvider)();
    _deadlineTimer = Timer(session.deadline.difference(now),
        () => reconcile(ref.read(clockProvider)()));
  }

  Future<void> start(Quest quest, DateTime now) async {
    final current = state.asData?.value;
    if (current == null || current.saving || current.active != null) return;
    final session = StudySession(
        id: newRecordId(),
        quest: quest,
        startedAt: now,
        deadline: now.add(Duration(minutes: quest.minutes)));
    state = AsyncData(FocusState(current.history, saving: true));
    try {
      await ref.read(sessionRepositoryProvider).start(session);
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(FocusState(current.history, startFailed: true));
      }
      return;
    }
    if (!ref.mounted) return;
    state = AsyncData(FocusState(current.history, active: session));
    _schedule(session);
  }

  Future<void> reconcile(DateTime now, {String? giveUpId}) async {
    final current = state.asData?.value;
    final session = current?.active;
    if (current == null ||
        session == null ||
        current.saving ||
        current.pending != null) {
      return;
    }
    if (giveUpId != null && session.id != giveUpId) return;
    final finished = !now.isBefore(session.deadline);
    if (!finished && giveUpId == null) {
      _schedule(session);
      return;
    }
    final result = SessionResult(
      session: session,
      endedAt: finished ? session.deadline : now,
      status: finished ? SessionStatus.completed : SessionStatus.failed,
      xp: finished ? completionXp(session.quest) : 0,
    );
    await _save(current.history, result);
  }

  Future<void> retry() async {
    final current = state.asData?.value;
    if (current == null || current.pending == null || current.saving) return;
    await _save(current.history, current.pending!);
  }

  Future<void> _save(List<SessionResult> history, SessionResult result) async {
    _deadlineTimer?.cancel();
    state =
        AsyncData(FocusState(history, active: result.session, saving: true));
    try {
      final saved = await ref.read(sessionRepositoryProvider).finish(result);
      if (ref.mounted) {
        state = AsyncData(FocusState(List.unmodifiable([saved, ...history])));
      }
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(
            FocusState(history, active: result.session, pending: result));
      }
    }
  }
}
