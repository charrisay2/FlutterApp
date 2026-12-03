import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import '../router/app_routes.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_view_model.dart';
import 'projects_screen.dart';
import 'projects_view_model.dart';

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(projectSummaryByIdProvider(projectId));
    final tasksState = ref.watch(tasksViewModelProvider);
    final notifier = ref.read(tasksViewModelProvider.notifier);

    if (summary == null) {
      return Center(
        child: EmptyState(
          icon: Icons.folder_off_outlined,
          title: l10n.noProjects,
          action: TextButton(
            onPressed: () => context.go(const ProjectsRoute().location),
            child: Text(l10n.seeAll),
          ),
        ),
      );
    }

    final project = summary.project;
    final color = Color(project.colorValue);
    final tasks = tasksState.byProject(projectId);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(const ProjectsRoute().location),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: Text(l10n.projectsTitle),
                ),
              ),
              const SizedBox(height: 4),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.folder, color: color, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.name,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (project.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    project.description,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.edit,
                            onPressed: () =>
                                showProjectDialog(context, project: project),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            onPressed: () async {
                              final confirmed = await confirmDialog(
                                context,
                                title: l10n.delete,
                                message: l10n.deleteProjectConfirm,
                                confirmLabel: l10n.delete,
                                cancelLabel: l10n.cancel,
                              );
                              if (!confirmed) return;
                              await ref
                                  .read(projectsViewModelProvider.notifier)
                                  .delete(project.id);
                              if (context.mounted) {
                                context.go(const ProjectsRoute().location);
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailStat(
                              label: l10n.projectProgress,
                              value: Fmt.percent(summary.progress),
                              color: color,
                            ),
                          ),
                          Expanded(
                            child: _DetailStat(
                              label: l10n.tasks,
                              value:
                                  '${summary.completedTasks}/${summary.totalTasks}',
                            ),
                          ),
                          Expanded(
                            child: _DetailStat(
                              label: l10n.projectDeadline,
                              value: Fmt.fullDate(project.deadline),
                              color: project.isOverdueAt(DateTime.now())
                                  ? AppTheme.danger
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ProgressLine(value: summary.progress, color: color),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: l10n.projectTasks,
                        action: FilledButton.icon(
                          onPressed: () =>
                              showTaskEditor(context, projectId: project.id),
                          icon: const Icon(Icons.add, size: 16),
                          label: Text(l10n.add),
                        ),
                      ),
                      if (tasks.isEmpty)
                        EmptyState(
                          icon: Icons.playlist_add,
                          title: l10n.noTasks,
                          message: l10n.noTasksHint,
                        )
                      else
                        for (var i = 0; i < tasks.length; i++) ...[
                          TaskTile(
                            task: tasks[i],
                            showProject: false,
                            onToggle: () => notifier.toggleDone(tasks[i]),
                            onTap: () =>
                                showTaskEditor(context, task: tasks[i]),
                          ),
                          if (i != tasks.length - 1) const Divider(),
                        ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Used by the router to read the `:id` path parameter.
String projectIdFromState(GoRouterState state) =>
    state.pathParameters['id'] ?? '';
