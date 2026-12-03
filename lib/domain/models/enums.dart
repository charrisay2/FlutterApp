/// Core enumerations used across the domain layer.
///
/// Every enum keeps an explicit `id` so the value can be persisted to
/// Firestore (or any other backend) without relying on `index`.
library;

enum TaskPriority {
  low('low'),
  medium('medium'),
  high('high');

  const TaskPriority(this.id);

  final String id;

  static TaskPriority fromId(String? value) => TaskPriority.values.firstWhere(
    (e) => e.id == value,
    orElse: () => TaskPriority.medium,
  );
}

/// Kanban columns. The order matches the board left-to-right.
enum TaskStatus {
  todo('todo'),
  inProgress('inProgress'),
  review('review'),
  done('done');

  const TaskStatus(this.id);

  final String id;

  static TaskStatus fromId(String? value) => TaskStatus.values.firstWhere(
    (e) => e.id == value,
    orElse: () => TaskStatus.todo,
  );

  bool get isDone => this == TaskStatus.done;
}

enum RecurrenceType {
  none('none'),
  daily('daily'),
  weekly('weekly'),
  monthly('monthly');

  const RecurrenceType(this.id);

  final String id;

  static RecurrenceType fromId(String? value) => RecurrenceType.values
      .firstWhere((e) => e.id == value, orElse: () => RecurrenceType.none);
}

enum FocusSessionType {
  focus('focus'),
  shortBreak('shortBreak'),
  longBreak('longBreak');

  const FocusSessionType(this.id);

  final String id;

  static FocusSessionType fromId(String? value) => FocusSessionType.values
      .firstWhere((e) => e.id == value, orElse: () => FocusSessionType.focus);
}

enum AppNotificationType {
  deadline('deadline'),
  overdue('overdue'),
  pomodoro('pomodoro'),
  system('system');

  const AppNotificationType(this.id);

  final String id;

  static AppNotificationType fromId(String? value) =>
      AppNotificationType.values.firstWhere(
        (e) => e.id == value,
        orElse: () => AppNotificationType.system,
      );
}

/// Quick filters used by the "My Tasks" screen.
enum TaskFilter {
  all('all'),
  today('today'),
  tomorrow('tomorrow'),
  upcoming('upcoming'),
  overdue('overdue'),
  completed('completed');

  const TaskFilter(this.id);

  final String id;
}
