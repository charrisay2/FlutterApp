import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../common/charts.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import 'analytics_view_model.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(analyticsViewModelProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n.analyticsTitle,
                subtitle: l10n.last7Days,
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1000 ? 4 : 2;
                  const spacing = 12.0;
                  final width =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  final cards = [
                    StatCard(
                      label: l10n.completionRate,
                      value: Fmt.percent(data.completionRate),
                      icon: Icons.donut_large,
                      color: AppTheme.seed,
                    ),
                    StatCard(
                      label: l10n.statCompleted,
                      value: '${data.totalCompleted}',
                      icon: Icons.check_circle_outline,
                      color: AppTheme.accent,
                    ),
                    StatCard(
                      label: l10n.totalFocus,
                      value: Fmt.duration(data.totalFocusMinutes, l10n),
                      icon: Icons.timer_outlined,
                      color: const Color(0xFF0984E3),
                    ),
                    StatCard(
                      label: l10n.streak,
                      value: '${data.streak}',
                      icon: Icons.local_fire_department,
                      color: const Color(0xFFE17055),
                      caption: l10n.streakDays(data.streak),
                    ),
                  ];
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final card in cards)
                        SizedBox(width: width, child: card),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final completedChart = _ChartCard(
                    title: l10n.completedPerDay,
                    trailing: Text(
                      l10n.thisWeek,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    child: data.days.isEmpty
                        ? ChartEmpty(label: l10n.noData)
                        : WeeklyBarChart(
                            days: data.days,
                            values: data.completedPerDay,
                          ),
                  );
                  final focusChart = _ChartCard(
                    title: l10n.focusTimeChart,
                    trailing: Text(
                      Fmt.duration(
                        data.focusMinutesPerDay.fold<int>(
                          0,
                          (sum, v) => sum + v,
                        ),
                        l10n,
                      ),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: data.days.isEmpty
                        ? ChartEmpty(label: l10n.noData)
                        : FocusLineChart(
                            days: data.days,
                            values: data.focusMinutesPerDay,
                          ),
                  );

                  if (!wide) {
                    return Column(
                      children: [
                        completedChart,
                        const SizedBox(height: 16),
                        focusChart,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: completedChart),
                      const SizedBox(width: 16),
                      Expanded(child: focusChart),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final performance = _ChartCard(
                    title: l10n.projectPerformance,
                    child: data.projectPerformance.isEmpty
                        ? EmptyState(
                            icon: Icons.folder_open,
                            title: l10n.noProjects,
                          )
                        : Column(
                            children: [
                              for (final summary in data.projectPerformance)
                                ProjectProgressRow(summary: summary),
                            ],
                          ),
                  );
                  final heatmap = _ChartCard(
                    title: l10n.heatmap,
                    trailing: HeatmapLegend(label: l10n.tasks),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HeatmapGrid(values: data.heatmap, columns: 14),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ChartValue(
                                value: Fmt.percent(data.overdueRate),
                                label: l10n.overdueRate,
                                color: AppTheme.danger,
                              ),
                            ),
                            Expanded(
                              child: ChartValue(
                                value: l10n.streakDays(data.streak),
                                label: l10n.streak,
                                color: AppTheme.accent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (!wide) {
                    return Column(
                      children: [
                        performance,
                        const SizedBox(height: 16),
                        heatmap,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: performance),
                      const SizedBox(width: 16),
                      Expanded(child: heatmap),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: title, action: trailing),
            child,
          ],
        ),
      ),
    );
  }
}
