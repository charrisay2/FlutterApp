import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_x.dart';
import '../../core/utils/id_generator.dart';
import '../../data/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/task.dart';

/// Immutable view state of the "My Tasks" screen.
class TasksState {
  const TasksState({
    required this.all,
    this.filter = TaskFilter.all,
    this.query = '',
  });

  final List<Task> all;
  final TaskFilter filter;
  final String query;

  TasksState copyWith({List<Task>? all, TaskFilter? filter, String? query}) =>
      TasksState(
        all: all ?? this.all,
        filter: filter ?? this.filter,
        query: query ?? this.query,
      );

  Task? byId(String id) {
    for (final task in all) {
      if (task.id == id) return task;
    }
    return null;
  }

  List<Task> byProject(String projectId) =>
      all.where((t) => t.projectId == projectId).toList()..sort(_sortTasks);

  List<Task> get visible {
    final now = DateTime.now();
    final normalized = query.trim().toLowerCase();

    final filtered = all.where((task) {
      final matchesQuery =
          normalized.isEmpty ||
          task.title.toLowerCase().contains(normalized) ||
          task.description.toLowerCase().contains(normalized) ||
          task.labels.any((l) => l.toLowerCase().contains(normalized));
      if (!matchesQuery) return false;

      return switch (filter) {
        TaskFilter.all => true,
        TaskFilter.today => isSameDay(task.dueDate, now),
        TaskFilter.tomorrow => task.isDueTomorrowAt(now),
        TaskFilter.upcoming => task.isUpcomingAt(now),
        TaskFilter.overdue => task.isOverdueAt(now),
        TaskFilter.completed => task.isDone,
      };
    }).toList();

    filtered.sort(_sortTasks);
    return filtered;
  }

  static int _sortTasks(Task a, Task b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    final priority = b.priority.index.compareTo(a.priority.index);
    if (priority != 0) return priority;
    return a.dueDate.compareTo(b.dueDate);
  }
}

/// ViewModel for tasks: owns the list and every mutation.
class TasksViewModel extends Notifier<TasksState> {
  @override
  TasksState build() {
    // `watch` (not `read`) so switching backend — e.g. signing in to Firebase —
    // rebuilds this ViewModel against the new repository.
    final repository = ref.watch(taskRepositoryProvider);

    var alive = true;
    final subscription = repository.watch().listen((items) {
      if (!alive) return;
      state = state.copyWith(all: items);
    });
    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    return TasksState(all: repository.readAll());
  }

  void setFilter(TaskFilter filter) => state = state.copyWith(filter: filter);

  void setQuery(String query) => state = state.copyWith(query: query);

  Future<void> save(Task task) async {
    await ref.read(taskRepositoryProvider).upsert(task);
    state = state.copyWith(all: ref.read(taskRepositoryProvider).readAll());
  }

  Future<void> delete(String id) async {
    await ref.read(taskRepositoryProvider).deleteById(id);
    state = state.copyWith(all: ref.read(taskRepositoryProvider).readAll());
  }

  Future<void> toggleDone(Task task) =>
      save(task.withStatus(task.isDone ? TaskStatus.todo : TaskStatus.done));

  Future<void> moveToStatus(Task task, TaskStatus status) {
    if (task.status == status) return Future<void>.value();
    return save(task.withStatus(status));
  }

  Future<void> setProgress(Task task, int progress) =>
      save(task.copyWith(progress: progress.clamp(0, 100)));

  Future<void> toggleSubtask(Task task, String subtaskId) {
    final subtasks = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
        .toList();
    final done = subtasks.where((s) => s.done).length;
    final progress = subtasks.isEmpty
        ? task.progress
        : ((done / subtasks.length) * 100).round();
    return save(
      task.copyWith(subtasks: subtasks, progress: task.isDone ? 100 : progress),
    );
  }

  Future<void> addSubtask(Task task, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future<void>.value();
    final subtasks = [
      ...task.subtasks,
      SubTask(id: idGenerator.next('sub'), title: trimmed),
    ];
    return save(task.copyWith(subtasks: subtasks));
  }

  Future<void> removeSubtask(Task task, String subtaskId) => save(
    task.copyWith(
      subtasks: task.subtasks.where((s) => s.id != subtaskId).toList(),
    ),
  );

  Future<Task> createTask({
    required String title,
    String description = '',
    String? projectId,
    required DateTime startDate,
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.todo,
    int progress = 0,
    List<String> labels = const [],
    int? reminderMinutes,
    String? attachmentName,
    RecurrenceType recurrence = RecurrenceType.none,
    List<SubTask> subtasks = const [],
  }) async {
    final task = Task(
      id: idGenerator.next('task'),
      title: title.trim(),
      description: description.trim(),
      projectId: projectId,
      startDate: startDate,
      dueDate: dueDate,
      priority: priority,
      status: status,
      progress: status == TaskStatus.done ? 100 : progress,
      labels: labels,
      reminderMinutes: reminderMinutes,
      attachmentName: attachmentName,
      recurrence: recurrence,
      subtasks: subtasks,
      createdAt: DateTime.now(),
      completedAt: status == TaskStatus.done ? DateTime.now() : null,
    );
    await save(task);
    return task;
  }
}

final tasksViewModelProvider = NotifierProvider<TasksViewModel, TasksState>(
  TasksViewModel.new,
);
