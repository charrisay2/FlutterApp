import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/labels.dart';
import '../common/widgets.dart';
import '../projects/projects_view_model.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_view_model.dart';

class KanbanScreen extends ConsumerWidget {
  const KanbanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tasksViewModelProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageHeader(
            title: l10n.kanbanTitle,
            subtitle: l10n.kanbanHint,
            actions: [
              FilledButton.icon(
                onPressed: () => showTaskEditor(context),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.newTask),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1000;
                const gap = 14.0;
                final columnWidth = wide
                    ? (constraints.maxWidth - gap * 3) / 4
                    : 286.0;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final status in TaskStatus.values) ...[
                        SizedBox(
                          width: columnWidth,
                          height: constraints.maxHeight,
                          child: _KanbanColumn(
                            status: status,
                            tasks:
                                state.all
                                    .where((t) => t.status == status)
                                    .toList()
                                  ..sort((a, b) {
                                    final priority = b.priority.index.compareTo(
                                      a.priority.index,
                                    );
                                    if (priority != 0) return priority;
                                    return a.dueDate.compareTo(b.dueDate);
                                  }),
                          ),
                        ),
                        if (status != TaskStatus.values.last)
                          const SizedBox(width: gap),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KanbanColumn extends ConsumerWidget {
  const _KanbanColumn({required this.status, required this.tasks});

  final TaskStatus status;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return DragTarget<Task>(
      onWillAcceptWithDetails: (details) => details.data.status != status,
      onAcceptWithDetails: (details) {
        ref
            .read(tasksViewModelProvider.notifier)
            .moveToStatus(details.data, status);
      },
      builder: (context, candidateData, rejectedData) {
        final highlighted = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: highlighted
                ? status.color.withValues(alpha: 0.10)
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.32,
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlighted
                  ? status.color
                  : theme.colorScheme.outlineVariant,
              width: highlighted ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: status.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status.label(l10n),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${tasks.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                  child: Column(
                    children: [
                      for (final task in tasks)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LongPressDraggable<Task>(
                            data: task,
                            delay: const Duration(milliseconds: 120),
                            feedback: Material(
                              color: Colors.transparent,
                              child: SizedBox(
                                width: 260,
                                child: Opacity(
                                  opacity: 0.92,
                                  child: _KanbanCard(
                                    task: task,
                                    dragging: true,
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.35,
                              child: _KanbanCard(task: task),
                            ),
                            child: _KanbanCard(task: task),
                          ),
                        ),
                      if (tasks.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            l10n.noTasks,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KanbanCard extends ConsumerWidget {
  const _KanbanCard({required this.task, this.dragging = false});

  final Task task;
  final bool dragging;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final project = task.projectId == null
        ? null
        : ref.watch(projectLookupProvider)[task.projectId];
    final overdue = task.isOverdueAt(DateTime.now());

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      elevation: dragging ? 8 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showTaskEditor(context, task: task),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  StatusPill(
                    label: task.priority.label(l10n),
                    color: task.priority.color,
                  ),
                  if (project != null)
                    StatusPill(
                      label: project.name,
                      color: Color(project.colorValue),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.event,
                    size: 12,
                    color: overdue
                        ? AppTheme.danger
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    Fmt.dueLabel(task.dueDate, l10n),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: overdue
                          ? AppTheme.danger
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (task.subtasks.isNotEmpty)
                    Text(
                      '${task.completedSubtasks}/${task.subtasks.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(width: 6),
                  Text(
                    Fmt.percent(task.effectiveProgress.toDouble()),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
