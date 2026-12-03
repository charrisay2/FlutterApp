import '../../core/utils/date_x.dart';
import 'enums.dart';

/// A single sub-item of a task.
class SubTask {
  const SubTask({required this.id, required this.title, this.done = false});

  final String id;
  final String title;
  final bool done;

  SubTask copyWith({String? title, bool? done}) =>
      SubTask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    done: json['done'] as bool? ?? false,
  );
}

/// The central entity of TaskFlow.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.projectId,
    required this.startDate,
    required this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.progress = 0,
    this.labels = const <String>[],
    this.reminderMinutes,
    this.attachmentName,
    this.recurrence = RecurrenceType.none,
    this.subtasks = const <SubTask>[],
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final String? projectId;
  final DateTime startDate;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;

  /// Manual progress in percent (0-100).
  final int progress;
  final List<String> labels;
  final int? reminderMinutes;
  final String? attachmentName;
  final RecurrenceType recurrence;
  final List<SubTask> subtasks;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isDone => status == TaskStatus.done;

  /// Progress shown in the UI: a finished task is always 100%.
  int get effectiveProgress => isDone ? 100 : progress.clamp(0, 100);

  int get completedSubtasks => subtasks.where((s) => s.done).length;

  double get subtaskRatio =>
      subtasks.isEmpty ? 0 : completedSubtasks / subtasks.length;

  bool isOverdueAt(DateTime now) =>
      !isDone && dateOnly(dueDate).isBefore(dateOnly(now));

  bool isDueTodayAt(DateTime now) => isSameDay(dueDate, now);

  bool isDueTomorrowAt(DateTime now) =>
      isSameDay(dueDate, now.add(const Duration(days: 1)));

  bool isUpcomingAt(DateTime now) =>
      !isDone && dateOnly(dueDate).isAfter(dateOnly(now));

  /// A task is "due soon" when it is not done and falls inside the next
  /// [days] days (inclusive of today).
  bool isDueWithin(DateTime now, int days) {
    if (isDone) return false;
    final diff = daysBetween(now, dueDate);
    return diff >= 0 && diff <= days;
  }

  Task copyWith({
    String? title,
    String? description,
    String? projectId,
    bool clearProject = false,
    DateTime? startDate,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    int? progress,
    List<String>? labels,
    int? reminderMinutes,
    bool clearReminder = false,
    String? attachmentName,
    bool clearAttachment = false,
    RecurrenceType? recurrence,
    List<SubTask>? subtasks,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      projectId: clearProject ? null : (projectId ?? this.projectId),
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      labels: labels ?? this.labels,
      reminderMinutes: clearReminder
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
      attachmentName: clearAttachment
          ? null
          : (attachmentName ?? this.attachmentName),
      recurrence: recurrence ?? this.recurrence,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  /// Moves the task to a new status, keeping progress/completedAt coherent.
  Task withStatus(TaskStatus next) {
    final done = next == TaskStatus.done;
    return copyWith(
      status: next,
      progress: done ? 100 : (progress >= 100 ? 60 : progress),
      completedAt: done ? DateTime.now() : null,
      clearCompletedAt: !done,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'projectId': projectId,
    'startDate': startDate.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'priority': priority.id,
    'status': status.id,
    'progress': progress,
    'labels': labels,
    'reminderMinutes': reminderMinutes,
    'attachmentName': attachmentName,
    'recurrence': recurrence.id,
    'subtasks': subtasks.map((s) => s.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      projectId: json['projectId'] as String?,
      startDate:
          DateTime.tryParse(json['startDate'] as String? ?? '') ??
          DateTime.now(),
      dueDate:
          DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
      priority: TaskPriority.fromId(json['priority'] as String?),
      status: TaskStatus.fromId(json['status'] as String?),
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      labels: (json['labels'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      reminderMinutes: (json['reminderMinutes'] as num?)?.toInt(),
      attachmentName: json['attachmentName'] as String?,
      recurrence: RecurrenceType.fromId(json['recurrence'] as String?),
      subtasks: (json['subtasks'] as List<dynamic>? ?? const [])
          .map((e) => SubTask.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
    );
  }
}
