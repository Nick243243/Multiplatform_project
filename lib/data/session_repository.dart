import '../models/study_session.dart';

class SessionRepository {
  StudySession? _active;
  final _results = <String, SessionResult>{};

  Future<StudySession?> loadActive() async => _active;

  Future<List<SessionResult>> loadHistory() async {
    final history = _results.values.toList()
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    return List.unmodifiable(history);
  }

  Future<void> start(StudySession session) async {
    if (_active != null || _results.containsKey(session.id)) {
      throw StateError('A session is already running or finalized.');
    }
    _active = session;
  }

  Future<SessionResult> finish(SessionResult result) async {
    final id = result.session.id;
    final saved = _results[id];
    if (saved != null) return saved;
    if (_active?.id != id) throw StateError('Session is no longer active.');
    _results[id] = result;
    _active = null;
    return result;
  }
}
