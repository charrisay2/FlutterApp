import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_x.dart';
import '../../domain/models/project.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import '../router/app_routes.dart';
import 'projects_view_model.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summaries = ref.watch(projectSummariesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n.projectsTitle,
                subtitle: '${summaries.length} ${l10n.projects}',
                actions: [
                  FilledButton.icon(
                    onPressed: () => showProjectDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.newProject),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (summaries.isEmpty)
                Card(
                  child: EmptyState(
                    icon: Icons.folder_open,
                    title: l10n.noProjects,
                    message: l10n.noProjectsHint,
                    action: FilledButton.icon(
                      onPressed: () => showProjectDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.newProject),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1000
                        ? 3
                        : constraints.maxWidth >= 660
                        ? 2
                        : 1;
                    const spacing = 14.0;
                    final width =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                        columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final summary in summaries)
                          SizedBox(
                            width: width,
                            child: _ProjectCard(summary: summary),
                          ),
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

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.summary});

  final ProjectSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final project = summary.project;
    final color = Color(project.colorValue);
    final overdue = project.isOverdueAt(DateTime.now());

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(ProjectDetailRoute(id: project.id).location),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 5, color: color),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _iconFor(project.iconKey),
                          size: 18,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.projectTaskCount(
                                summary.completedTasks,
                                summary.totalTasks,
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        Fmt.percent(summary.progress),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (project.description.isNotEmpty)
                    Text(
                      project.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  const SizedBox(height: 14),
                  ProgressLine(value: summary.progress, color: color),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.flag_outlined,
                        size: 13,
                        color: overdue
                            ? AppTheme.danger
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        Fmt.fullDate(project.deadline),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: overdue
                              ? AppTheme.danger
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      if (summary.totalTasks > 0)
                        StatusPill(
                          label:
                              '${summary.totalTasks - summary.completedTasks}',
                          color: color,
                          icon: Icons.pending_actions,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String key) => switch (key) {
    'school' => Icons.school_outlined,
    'phone_iphone' => Icons.phone_iphone,
    'work' => Icons.work_outline,
    'terminal' => Icons.terminal,
    'self_improvement' => Icons.self_improvement,
    _ => Icons.folder_outlined,
  };
}

Future<void> showProjectDialog(BuildContext context, {Project? project}) {
  return showDialog<void>(
    context: context,
    builder: (context) => _ProjectDialog(project: project),
  );
}

class _ProjectDialog extends ConsumerStatefulWidget {
  const _ProjectDialog({this.project});

  final Project? project;

  @override
  ConsumerState<_ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends ConsumerState<_ProjectDialog> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late int _colorValue;
  late DateTime _deadline;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.project?.name ?? '');
    _description = TextEditingController(
      text: widget.project?.description ?? '',
    );
    _colorValue =
        widget.project?.colorValue ?? AppTheme.projectPalette.first.toARGB32();
    _deadline =
        widget.project?.deadline ??
        dateOnly(DateTime.now()).add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l10n.titleRequired);
      return;
    }
    final notifier = ref.read(projectsViewModelProvider.notifier);
    final existing = widget.project;
    if (existing == null) {
      await notifier.create(
        name: _name.text,
        description: _description.text,
        colorValue: _colorValue,
        startDate: dateOnly(DateTime.now()),
        deadline: _deadline,
      );
    } else {
      await notifier.save(
        existing.copyWith(
          name: _name.text.trim(),
          description: _description.text.trim(),
          colorValue: _colorValue,
          deadline: _deadline,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        widget.project == null ? l10n.newProject : l10n.edit,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.projectName,
                  errorText: _error,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _description,
                minLines: 2,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.projectDescription),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.projectColor,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in AppTheme.projectPalette)
                    InkWell(
                      onTap: () =>
                          setState(() => _colorValue = color.toARGB32()),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == color.toARGB32()
                                ? theme.colorScheme.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: _colorValue == color.toARGB32()
                            ? const Icon(
                                Icons.check,
                                size: 15,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _deadline,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _deadline = picked);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: theme.inputDecorationTheme.fillColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${l10n.projectDeadline}: ${Fmt.fullDate(_deadline)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
