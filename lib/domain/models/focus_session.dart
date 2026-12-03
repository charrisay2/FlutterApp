import 'enums.dart';

/// One completed (or aborted) Pomodoro interval.
class FocusSession {
  const FocusSession({
    required this.id,
    this.taskId,
    this.taskTitle,
    required this.startedAt,
    required this.durationMinutes,
    this.type = FocusSessionType.focus,
    this.completed = true,
  });

  final String id;
  final String? taskId;
  final String? taskTitle;
  final DateTime startedAt;
  final int durationMinutes;
  final FocusSessionType type;
  final bool completed;

  Map<String, dynamic> toJson() => {
    'id': id,
    'taskId': taskId,
    'taskTitle': taskTitle,
    'startedAt': startedAt.toIso8601String(),
    'durationMinutes': durationMinutes,
    'type': type.id,
    'completed': completed,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
    id: json['id'] as String? ?? '',
    taskId: json['taskId'] as String?,
    taskTitle: json['taskTitle'] as String?,
    startedAt:
        DateTime.tryParse(json['startedAt'] as String? ?? '') ?? DateTime.now(),
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 25,
    type: FocusSessionType.fromId(json['type'] as String?),
    completed: json['completed'] as bool? ?? true,
  );
}
