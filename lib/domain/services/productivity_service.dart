import '../../core/utils/date_x.dart';
import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/project.dart';
import '../models/task.dart';

/// Aggregated numbers shown on the dashboard.
class DashboardStats {
  const DashboardStats({
    required this.todayTasks,
    required this.completedToday,
    required this.inProgress,
    required this.overdue,
    required this.dueSoon,
    required this.completionRate,
    required this.focusMinutesToday,
    required this.activeProjects,
    required this.weeklyCompleted,
    required this.weekDays,
  });

  final int todayTasks;
  final int completedToday;
  final int inProgress;
  final int overdue;
  final int dueSoon;

  /// 0..100
  final double completionRate;
  final int focusMinutesToday;
  final int activeProjects;
  final List<int> weeklyCompleted;
  final List<DateTime> weekDays;

  static const empty = DashboardStats(
    todayTasks: 0,
    completedToday: 0,
    inProgress: 0,
    overdue: 0,
    dueSoon: 0,
    completionRate: 0,
    focusMinutesToday: 0,
    activeProjects: 0,
    weeklyCompleted: [0, 0, 0, 0, 0, 0, 0],
    weekDays: [],
  );
}

/// Everything the analytics screen needs, pre-computed.
class AnalyticsData {
  const AnalyticsData({
    required this.days,
    required this.completedPerDay,
    required this.focusMinutesPerDay,
    required this.projectPerformance,
    required this.completionRate,
    required this.overdueRate,
    required this.streak,
    required this.totalFocusMinutes,
    required this.totalCompleted,
    required this.heatmap,
  });

  final List<DateTime> days;
  final List<int> completedPerDay;
  final List<int> focusMinutesPerDay;
  final List<ProjectSummary> projectPerformance;
  final double completionRate;
  final double overdueRate;
  final int streak;
  final int totalFocusMinutes;
  final int totalCompleted;

  /// 28 values, oldest first, used by the productivity heatmap.
  final List<int> heatmap;

  static const empty = AnalyticsData(
    days: [],
    completedPerDay: [],
    focusMinutesPerDay: [],
    projectPerformance: [],
    completionRate: 0,
    overdueRate: 0,
    streak: 0,
    totalFocusMinutes: 0,
    totalCompleted: 0,
    heatmap: [],
  );
}

/// Pure business rules for productivity numbers.
///
/// Keeping them free of Flutter imports makes them trivial to unit test.
class ProductivityService {
  const ProductivityService();

  /// Percentage of the tasks due on [day] that are done (0..100).
  double completionRateForDay(List<Task> tasks, DateTime day) {
    final due = tasks.where((t) => isSameDay(t.dueDate, day)).toList();
    if (due.isEmpty) return 0;
    final done = due.where((t) => t.isDone).length;
    return (done / due.length) * 100;
  }

  /// Number of tasks completed on each of the last [days] days (oldest first).
  List<int> completedPerDay(List<Task> tasks, DateTime today, {int days = 7}) {
    final result = List<int>.filled(days, 0);
    for (var i = 0; i < days; i++) {
      final day = dateOnly(today).subtract(Duration(days: days - 1 - i));
      result[i] = tasks
          .where((t) => t.completedAt != null && isSameDay(t.completedAt!, day))
          .length;
    }
    return result;
  }

  /// Focus minutes per day for the last [days] days (oldest first).
  List<int> focusMinutesPerDay(
    List<FocusSession> sessions,
    DateTime today, {
    int days = 7,
  }) {
    final result = List<int>.filled(days, 0);
    for (var i = 0; i < days; i++) {
      final day = dateOnly(today).subtract(Duration(days: days - 1 - i));
      result[i] = sessions
          .where(
            (s) =>
                s.type == FocusSessionType.focus &&
                s.completed &&
                isSameDay(s.startedAt, day),
          )
          .fold<int>(0, (sum, s) => sum + s.durationMinutes);
    }
    return result;
  }

  int focusMinutesOn(List<FocusSession> sessions, DateTime day) => sessions
      .where(
        (s) =>
            s.type == FocusSessionType.focus &&
            s.completed &&
            isSameDay(s.startedAt, day),
      )
      .fold<int>(0, (sum, s) => sum + s.durationMinutes);

  int totalFocusMinutes(List<FocusSession> sessions) => sessions
      .where((s) => s.type == FocusSessionType.focus && s.completed)
      .fold<int>(0, (sum, s) => sum + s.durationMinutes);

  /// Percentage of unfinished tasks whose deadline already passed.
  double overdueRate(List<Task> tasks, DateTime now) {
    final open = tasks.where((t) => !t.isDone).toList();
    if (open.isEmpty) return 0;
    final overdue = open.where((t) => t.isOverdueAt(now)).length;
    return (overdue / open.length) * 100;
  }

  /// Consecutive days (ending today or yesterday) with at least one completion.
  int streakDays(List<Task> tasks, DateTime now) {
    final completedDays = <DateTime>{
      for (final task in tasks)
        if (task.completedAt != null) dateOnly(task.completedAt!),
    };
    if (completedDays.isEmpty) return 0;

    var cursor = dateOnly(now);
    if (!completedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!completedDays.contains(cursor)) return 0;
    }

    var streak = 0;
    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Task counts for a single project.
  ProjectSummary summarizeProject(Project project, List<Task> tasks) {
    final scoped = tasks.where((t) => t.projectId == project.id).toList();
    return ProjectSummary(
      project: project,
      totalTasks: scoped.length,
      completedTasks: scoped.where((t) => t.isDone).length,
    );
  }

  List<ProjectSummary> summarizeProjects(
    List<Project> projects,
    List<Task> tasks,
  ) => projects.map((p) => summarizeProject(p, tasks)).toList();

  DashboardStats buildDashboard({
    required List<Task> tasks,
    required List<FocusSession> sessions,
    required List<Project> projects,
    required DateTime now,
  }) {
    final today = dateOnly(now);
    final todayTasks = tasks.where((t) => isSameDay(t.dueDate, today)).toList();
    final weekDays = List<DateTime>.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );

    return DashboardStats(
      todayTasks: todayTasks.length,
      completedToday: todayTasks.where((t) => t.isDone).length,
      inProgress: tasks
          .where((t) => t.status == TaskStatus.inProgress && !t.isDone)
          .length,
      overdue: tasks.where((t) => t.isOverdueAt(now)).length,
      dueSoon: tasks.where((t) => t.isDueWithin(now, 2)).length,
      completionRate: completionRateForDay(tasks, today),
      focusMinutesToday: focusMinutesOn(sessions, today),
      activeProjects: projects.where((p) => !p.isOverdueAt(now)).length,
      weeklyCompleted: completedPerDay(tasks, today),
      weekDays: weekDays,
    );
  }

  AnalyticsData buildAnalytics({
    required List<Task> tasks,
    required List<FocusSession> sessions,
    required List<Project> projects,
    required DateTime now,
  }) {
    final today = dateOnly(now);
    final days = List<DateTime>.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );
    final heatmap = List<int>.generate(28, (i) {
      final day = today.subtract(Duration(days: 27 - i));
      return tasks
          .where((t) => t.completedAt != null && isSameDay(t.completedAt!, day))
          .length;
    });

    final completed = tasks.where((t) => t.isDone).length;

    return AnalyticsData(
      days: days,
      completedPerDay: completedPerDay(tasks, today),
      focusMinutesPerDay: focusMinutesPerDay(sessions, today),
      projectPerformance: summarizeProjects(projects, tasks)
        ..sort((a, b) => b.progress.compareTo(a.progress)),
      completionRate: tasks.isEmpty ? 0 : (completed / tasks.length) * 100,
      overdueRate: overdueRate(tasks, now),
      streak: streakDays(tasks, now),
      totalFocusMinutes: totalFocusMinutes(sessions),
      totalCompleted: completed,
      heatmap: heatmap,
    );
  }

  /// Tasks that should be shown first on the dashboard.
  List<Task> priorityTasks(List<Task> tasks, DateTime now, {int limit = 5}) {
    final open = tasks.where((t) => !t.isDone).toList()
      ..sort((a, b) {
        final overdueCompare = (b.isOverdueAt(now) ? 1 : 0).compareTo(
          a.isOverdueAt(now) ? 1 : 0,
        );
        if (overdueCompare != 0) return overdueCompare;
        final priorityCompare = b.priority.index.compareTo(a.priority.index);
        if (priorityCompare != 0) return priorityCompare;
        return a.dueDate.compareTo(b.dueDate);
      });
    return open.take(limit).toList();
  }
}
