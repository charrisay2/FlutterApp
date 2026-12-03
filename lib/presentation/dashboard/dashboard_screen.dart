import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/services/productivity_service.dart';
import '../../l10n/app_localizations.dart';
import '../common/charts.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import '../router/app_routes.dart';
import '../settings/settings_view_model.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_view_model.dart';
import 'dashboard_view_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(dashboardViewModelProvider);
    final settings = ref.watch(settingsViewModelProvider);
    final stats = data.stats;
    final now = DateTime.now();
    final greeting = switch (Fmt.greetingBucket(now)) {
      0 => l10n.greetingMorning(settings.displayName),
      1 => l10n.greetingAfternoon(settings.displayName),
      _ => l10n.greetingEvening(settings.displayName),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1020;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 8, wide ? 28 : 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: greeting,
                    subtitle: l10n.dashboardSubtitle(stats.todayTasks),
                    actions: [
                      FilledButton.icon(
                        onPressed: () => showTaskEditor(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.newTask),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _StatsGrid(stats: stats, wide: wide),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              _WeeklyPerformanceCard(
                                days: stats.weekDays,
                                values: stats.weeklyCompleted,
                              ),
                              const SizedBox(height: 16),
                              _TodayTasksCard(data: data),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              _TodayProgressCard(stats: stats),
                              const SizedBox(height: 16),
                              _ActiveProjectsCard(data: data),
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _TodayProgressCard(stats: stats),
                    const SizedBox(height: 16),
                    _WeeklyPerformanceCard(
                      days: stats.weekDays,
                      values: stats.weeklyCompleted,
                    ),
                    const SizedBox(height: 16),
                    _TodayTasksCard(data: data),
                    const SizedBox(height: 16),
                    _ActiveProjectsCard(data: data),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.wide});

  final DashboardStats stats;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [
      StatCard(
        label: l10n.statTodayTasks,
        value: '${stats.todayTasks}',
        icon: Icons.today_outlined,
        color: AppTheme.seed,
      ),
      StatCard(
        label: l10n.statCompleted,
        value: '${stats.completedToday}',
        icon: Icons.check_circle_outline,
        color: AppTheme.accent,
      ),
      StatCard(
        label: l10n.statInProgress,
        value: '${stats.inProgress}',
        icon: Icons.timelapse,
        color: const Color(0xFF0984E3),
      ),
      StatCard(
        label: l10n.statOverdue,
        value: '${stats.overdue}',
        icon: Icons.warning_amber_rounded,
        color: AppTheme.danger,
      ),
      StatCard(
        label: l10n.statCompletionRate,
        value: Fmt.percent(stats.completionRate),
        icon: Icons.donut_large,
        color: AppTheme.seed,
      ),
      StatCard(
        label: l10n.statFocusTime,
        value: Fmt.duration(stats.focusMinutesToday, l10n),
        icon: Icons.timer_outlined,
        color: AppTheme.accent,
      ),
      StatCard(
        label: l10n.statActiveProjects,
        value: '${stats.activeProjects}',
        icon: Icons.folder_outlined,
        color: const Color(0xFFE17055),
      ),
      StatCard(
        label: l10n.statDueSoon,
        value: '${stats.dueSoon}',
        icon: Icons.schedule,
        color: const Color(0xFFF0A500),
      ),
    ];

    final columns = wide ? 4 : 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}

class _WeeklyPerformanceCard extends StatelessWidget {
  const _WeeklyPerformanceCard({required this.days, required this.values});

  final List<DateTime> days;
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = values.fold<int>(0, (sum, v) => sum + v);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: l10n.weeklyPerformance,
              action: StatusPill(
                label: '$total',
                color: AppTheme.seed,
                icon: Icons.check,
              ),
            ),
            if (days.isEmpty)
              ChartEmpty(label: l10n.noData, height: 180)
            else
              WeeklyBarChart(
                days: days,
                values: values,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final percent = stats.completionRate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: l10n.todayProgress),
            Center(
              child: ProgressRing(
                percent: percent,
                label: Fmt.percent(percent),
                caption: '${stats.completedToday}/${stats.todayTasks}',
                size: 140,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    icon: Icons.timer_outlined,
                    color: AppTheme.accent,
                    value: Fmt.duration(stats.focusMinutesToday, l10n),
                    label: l10n.statFocusTime,
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.schedule,
                    color: const Color(0xFFF0A500),
                    value: '${stats.dueSoon}',
                    label: l10n.statDueSoon,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.pomodoroHint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayTasksCard extends ConsumerWidget {
  const _TodayTasksCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tasks = data.todayTasks;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: l10n.priorityTasks,
              action: TextButton(
                onPressed: () => context.go(const TasksRoute().location),
                child: Text(l10n.seeAll),
              ),
            ),
            if (tasks.isEmpty)
              EmptyState(icon: Icons.self_improvement, title: l10n.nothingDue)
            else
              for (final task in tasks.take(6))
                TaskTile(
                  task: task,
                  onToggle: () => ref
                      .read(tasksViewModelProvider.notifier)
                      .toggleDone(task),
                  onTap: () => showTaskEditor(context, task: task),
                ),
          ],
        ),
      ),
    );
  }
}

class _ActiveProjectsCard extends StatelessWidget {
  const _ActiveProjectsCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: l10n.activeProjects,
              action: TextButton(
                onPressed: () => context.go(const ProjectsRoute().location),
                child: Text(l10n.seeAll),
              ),
            ),
            if (data.projects.isEmpty)
              EmptyState(
                icon: Icons.folder_open,
                title: l10n.noProjects,
                message: l10n.noProjectsHint,
              )
            else
              for (final summary in data.projects)
                ProjectProgressRow(
                  summary: summary,
                  onTap: () => context.go(
                    ProjectDetailRoute(id: summary.project.id).location,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
