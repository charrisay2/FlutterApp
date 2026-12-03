import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task.dart';
import '../../domain/services/productivity_service.dart';
import '../focus/focus_view_model.dart';
import '../projects/projects_view_model.dart';
import '../tasks/tasks_view_model.dart';

/// Everything the dashboard needs, derived from the task/project/session state.
class DashboardData {
  const DashboardData({
    required this.stats,
    required this.priorityTasks,
    required this.projects,
    required this.todayTasks,
  });

  final DashboardStats stats;
  final List<Task> priorityTasks;
  final List<ProjectSummary> projects;
  final List<Task> todayTasks;
}

final dashboardViewModelProvider = Provider<DashboardData>((ref) {
  final tasks = ref.watch(tasksViewModelProvider).all;
  final projects = ref.watch(projectsViewModelProvider);
  final sessions = ref.watch(focusSessionsProvider);
  final service = ref.watch(productivityServiceProvider);
  final now = DateTime.now();

  return DashboardData(
    stats: service.buildDashboard(
      tasks: tasks,
      sessions: sessions,
      projects: projects,
      now: now,
    ),
    priorityTasks: service.priorityTasks(tasks, now),
    projects: service
        .summarizeProjects(projects, tasks)
        .where((p) => p.totalTasks > 0)
        .take(4)
        .toList(),
    todayTasks: tasks.where((t) => t.isDueTodayAt(now)).toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return a.dueDate.compareTo(b.dueDate);
      }),
  );
});
