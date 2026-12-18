import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_repository.dart';
import '../data/friends_api.dart';
import '../models/progression.dart';
import '../models/quest.dart';
import '../models/study_session.dart';
import 'account_provider.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final sessionRepositoryProvider = Provider((ref) {
  ref.watch(accountProvider);
  final db = ref.watch(studyDatabaseProvider);
  return db == null ? SessionRepository() : SqliteSessionRepository(db);
});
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
    if (active != null &&
        ref.mounted &&
        repository == ref.read(sessionRepositoryProvider)) {
      if (!ref.read(clockProvider)().isBefore(active.deadline)) {
        return _persist(history, _completed(active));
      }
      _schedule(active);
    }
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
    final account = ref.read(accountProvider);
    final repository = ref.read(sessionRepositoryProvider);
    final id = newRecordId();
    state = AsyncData(FocusState(current.history, saving: true));
    var ranked = false;
    if (account != null) {
      try {
        ranked = await ref
            .read(friendsApiProvider)
            .registerTimer(account, id, quest);
      } on ApiFailure catch (error) {
        if (error.status == 401 && ref.mounted) {
          ref.read(accountProvider.notifier).expire(account);
          return;
        }
        // A network failure must never prevent personal study.
      }
      if (!ref.mounted || account != ref.read(accountProvider)) return;
      now = ref.read(clockProvider)();
    }
    final session = StudySession(
        id: id,
        ranked: ranked,
        quest: quest,
        startedAt: now,
        deadline: now.add(Duration(minutes: quest.minutes)));
    try {
      await repository.start(session);
    } catch (_) {
      if (ref.mounted && repository == ref.read(sessionRepositoryProvider)) {
        state = AsyncData(FocusState(current.history, startFailed: true));
      }
      return;
    }
    if (!ref.mounted || repository != ref.read(sessionRepositoryProvider)) {
      return;
    }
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
    final result = finished
        ? _completed(session)
        : SessionResult(
            session: session,
            endedAt: now,
            status: SessionStatus.failed,
            xp: 0);
    await _save(current.history, result);
  }

  SessionResult _completed(StudySession session) => SessionResult(
      session: session,
      endedAt: session.deadline,
      status: SessionStatus.completed,
      xp: completionXp(session.quest));

  Future<void> retry() async {
    final current = state.asData?.value;
    if (current == null || current.pending == null || current.saving) return;
    await _save(current.history, current.pending!);
  }

  Future<void> _save(List<SessionResult> history, SessionResult result) async {
    _deadlineTimer?.cancel();
    state =
        AsyncData(FocusState(history, active: result.session, saving: true));
    final repository = ref.read(sessionRepositoryProvider);
    final updated = await _persist(history, result);
    if (ref.mounted && repository == ref.read(sessionRepositoryProvider)) {
      state = AsyncData(updated);
    }
  }

  Future<FocusState> _persist(
      List<SessionResult> history, SessionResult result) async {
    try {
      final saved = await ref.read(sessionRepositoryProvider).finish(result);
      final otherResults =
          history.where((item) => item.session.id != saved.session.id);
      return FocusState(List.unmodifiable([saved, ...otherResults]));
    } catch (_) {
      return FocusState(history, active: result.session, pending: result);
    }
  }
}
