import 'package:taskflow/domain/models/enums.dart';
import 'package:taskflow/domain/models/task.dart';

/// Test helpers shared by unit and widget tests.
Task makeTask({
  String id = 't',
  String title = 'Task',
  String? projectId,
  DateTime? startDate,
  DateTime? dueDate,
  TaskPriority priority = TaskPriority.medium,
  TaskStatus status = TaskStatus.todo,
  int progress = 0,
  DateTime? completedAt,
  List<SubTask> subtasks = const [],
  List<String> labels = const [],
}) {
  final now = DateTime(2026, 12, 2, 12);
  return Task(
    id: id,
    title: title,
    projectId: projectId,
    startDate: startDate ?? now,
    dueDate: dueDate ?? now,
    priority: priority,
    status: status,
    progress: progress,
    labels: labels,
    subtasks: subtasks,
    createdAt: now.subtract(const Duration(days: 1)),
    completedAt: completedAt,
  );
}

/// A fixed "today" used across tests so results never depend on the clock.
final DateTime testToday = DateTime(2026, 12, 2, 9);

DateTime dayOffset(int days, {int hour = 18}) => DateTime(
  testToday.year,
  testToday.month,
  testToday.day,
  hour,
).add(Duration(days: days));
