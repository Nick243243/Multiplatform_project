import 'quest.dart';

class StudySession {
  const StudySession(
      {required this.id,
      required this.quest,
      this.ranked = false,
      required this.startedAt,
      required this.deadline});

  final String id;
  final Quest quest;
  final bool ranked;
  final DateTime startedAt;
  final DateTime deadline;

  Map<String, Object> toJson() => {
        'id': id,
        'quest': quest.toJson(),
        'ranked': ranked,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'deadline': deadline.toUtc().toIso8601String(),
      };

  factory StudySession.fromJson(Map<String, dynamic> json) => StudySession(
        id: json['id'] as String,
        quest: Quest.fromJson(json['quest'] as Map<String, dynamic>),
        ranked: json['ranked'] as bool? ?? false,
        startedAt: DateTime.parse(json['startedAt'] as String),
        deadline: DateTime.parse(json['deadline'] as String),
      );
}

enum SessionStatus { completed, failed }

class SessionResult {
  const SessionResult(
      {required this.session,
      required this.endedAt,
      required this.status,
      required this.xp});

  final StudySession session;
  final DateTime endedAt;
  final SessionStatus status;
  final int xp;

  Map<String, Object> toJson() => {
        'session': session.toJson(),
        'endedAt': endedAt.toUtc().toIso8601String(),
        'status': status.name,
        'xp': xp,
      };

  factory SessionResult.fromJson(Map<String, dynamic> json) => SessionResult(
        session: StudySession.fromJson(json['session'] as Map<String, dynamic>),
        endedAt: DateTime.parse(json['endedAt'] as String),
        status: SessionStatus.values.byName(json['status'] as String),
        xp: json['xp'] as int,
      );
}
