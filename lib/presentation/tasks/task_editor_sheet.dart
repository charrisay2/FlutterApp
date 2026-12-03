import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_x.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/labels.dart';
import '../projects/projects_view_model.dart';
import 'tasks_view_model.dart';

/// Opens the create/edit task sheet.
Future<void> showTaskEditor(
  BuildContext context, {
  Task? task,
  DateTime? initialDate,
  String? projectId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: TaskEditorSheet(
        task: task,
        initialDate: initialDate,
        projectId: projectId,
      ),
    ),
  );
}

class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({
    super.key,
    this.task,
    this.initialDate,
    this.projectId,
  });

  final Task? task;
  final DateTime? initialDate;
  final String? projectId;

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _labels;
  late final TextEditingController _attachment;
  late final TextEditingController _subtaskInput;

  late String? _projectId;
  late DateTime _startDate;
  late DateTime _dueDate;
  late TaskPriority _priority;
  late TaskStatus _status;
  late int _progress;
  late int? _reminder;
  late RecurrenceType _recurrence;
  late List<SubTask> _subtasks;

  String? _titleError;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    final base = widget.initialDate ?? DateTime.now();
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _labels = TextEditingController(text: task?.labels.join(', ') ?? '');
    _attachment = TextEditingController(text: task?.attachmentName ?? '');
    _subtaskInput = TextEditingController();

    _projectId = task?.projectId ?? widget.projectId;
    _startDate = task?.startDate ?? dateOnly(base);
    _dueDate = task?.dueDate ?? DateTime(base.year, base.month, base.day, 18);
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.todo;
    _progress = task?.progress ?? 0;
    _reminder = task?.reminderMinutes;
    _recurrence = task?.recurrence ?? RecurrenceType.none;
    _subtasks = [...?task?.subtasks];
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _labels.dispose();
    _attachment.dispose();
    _subtaskInput.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final initial = isDue ? _dueDate : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isDue) {
        _dueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _dueDate.hour,
          _dueDate.minute,
        );
      } else {
        _startDate = picked;
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (picked == null) return;
    setState(() {
      _dueDate = DateTime(
        _dueDate.year,
        _dueDate.month,
        _dueDate.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _addSubtask() {
    final value = _subtaskInput.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _subtasks = [
        ..._subtasks,
        SubTask(
          id: 'local-${DateTime.now().microsecondsSinceEpoch}',
          title: value,
        ),
      ];
      _subtaskInput.clear();
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_title.text.trim().isEmpty) {
      setState(() => _titleError = l10n.titleRequired);
      return;
    }

    final labels = _labels.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final vm = ref.read(tasksViewModelProvider.notifier);
    final existing = widget.task;

    if (existing == null) {
      await vm.createTask(
        title: _title.text,
        description: _description.text,
        projectId: _projectId,
        startDate: _startDate,
        dueDate: _dueDate,
        priority: _priority,
        status: _status,
        progress: _progress,
        labels: labels,
        reminderMinutes: _reminder,
        attachmentName: _attachment.text.trim().isEmpty
            ? null
            : _attachment.text.trim(),
        recurrence: _recurrence,
        subtasks: _subtasks,
      );
    } else {
      await vm.save(
        existing.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
          projectId: _projectId,
          clearProject: _projectId == null,
          startDate: _startDate,
          dueDate: _dueDate,
          priority: _priority,
          status: _status,
          progress: _progress,
          labels: labels,
          reminderMinutes: _reminder,
          clearReminder: _reminder == null,
          attachmentName: _attachment.text.trim().isEmpty
              ? null
              : _attachment.text.trim(),
          clearAttachment: _attachment.text.trim().isEmpty,
          recurrence: _recurrence,
          subtasks: _subtasks,
          completedAt: _status == TaskStatus.done ? DateTime.now() : null,
          clearCompletedAt: _status != TaskStatus.done,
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
    final projects = ref.watch(projectsViewModelProvider);
    final isEdit = widget.task != null;

    final availableHeight = MediaQuery.sizeOf(context).height;
    return SizedBox(
      height: availableHeight * 0.88,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEdit ? l10n.editTask : l10n.newTask,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _title,
                        autofocus: !isEdit,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.taskTitle,
                          errorText: _titleError,
                        ),
                        onChanged: (_) {
                          if (_titleError != null) {
                            setState(() => _titleError = null);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _description,
                        minLines: 2,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: l10n.taskDescription,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(text: l10n.project),
                      _DropdownField<String>(
                        value: _projectId ?? '',
                        items: [
                          DropdownMenuItem<String>(
                            value: '',
                            child: Text(l10n.none),
                          ),
                          for (final Project project in projects)
                            DropdownMenuItem<String>(
                              value: project.id,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: Color(project.colorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(project.name),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (value) => setState(
                          () => _projectId = (value == null || value.isEmpty)
                              ? null
                              : value,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _DateField(
                              label: l10n.startDate,
                              value: Fmt.fullDate(_startDate),
                              onTap: () => _pickDate(isDue: false),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DateField(
                              label: l10n.dueDate,
                              value:
                                  '${Fmt.fullDate(_dueDate)} · ${Fmt.time(_dueDate)}',
                              onTap: () => _pickDate(isDue: true),
                              onTimeTap: _pickTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(text: l10n.priority),
                      SegmentedButton<TaskPriority>(
                        showSelectedIcon: false,
                        segments: [
                          for (final priority in TaskPriority.values)
                            ButtonSegment<TaskPriority>(
                              value: priority,
                              label: Text(priority.label(l10n)),
                              icon: Icon(priority.icon, size: 16),
                            ),
                        ],
                        selected: {_priority},
                        onSelectionChanged: (value) =>
                            setState(() => _priority = value.first),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(text: l10n.status),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final status in TaskStatus.values)
                            ChoiceChip(
                              label: Text(status.label(l10n)),
                              selected: _status == status,
                              onSelected: (_) => setState(() {
                                _status = status;
                                if (status == TaskStatus.done) _progress = 100;
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _SectionLabel(text: l10n.progress),
                          const Spacer(),
                          Text(
                            '$_progress%',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _progress.toDouble(),
                        max: 100,
                        divisions: 20,
                        label: '$_progress%',
                        onChanged: (value) =>
                            setState(() => _progress = value.round()),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _labels,
                        decoration: InputDecoration(
                          labelText: l10n.labels,
                          hintText: 'Học tập, Đồ án',
                          prefixIcon: const Icon(Icons.sell_outlined, size: 18),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _attachment,
                        decoration: InputDecoration(
                          labelText: l10n.attachment,
                          hintText: 'TaiLieu.pdf',
                          prefixIcon: const Icon(Icons.attach_file, size: 18),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionLabel(text: l10n.reminder),
                                _DropdownField<int>(
                                  value: _reminder ?? 0,
                                  items: [
                                    DropdownMenuItem<int>(
                                      value: 0,
                                      child: Text(l10n.noReminder),
                                    ),
                                    for (final minutes in const [
                                      10,
                                      30,
                                      60,
                                      120,
                                    ])
                                      DropdownMenuItem<int>(
                                        value: minutes,
                                        child: Text(l10n.reminderLead(minutes)),
                                      ),
                                  ],
                                  onChanged: (value) => setState(
                                    () => _reminder =
                                        (value == null || value == 0)
                                        ? null
                                        : value,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionLabel(text: l10n.recurrence),
                                _DropdownField<RecurrenceType>(
                                  value: _recurrence,
                                  items: [
                                    for (final type in RecurrenceType.values)
                                      DropdownMenuItem<RecurrenceType>(
                                        value: type,
                                        child: Text(type.label(l10n)),
                                      ),
                                  ],
                                  onChanged: (value) => setState(
                                    () => _recurrence =
                                        value ?? RecurrenceType.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _SectionLabel(text: l10n.subtasks),
                      for (final subtask in _subtasks)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Checkbox(
                                value: subtask.done,
                                onChanged: (value) => setState(() {
                                  _subtasks = _subtasks
                                      .map(
                                        (s) => s.id == subtask.id
                                            ? s.copyWith(done: value ?? false)
                                            : s,
                                      )
                                      .toList();
                                }),
                              ),
                              Expanded(
                                child: Text(
                                  subtask.title,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    decoration: subtask.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(() {
                                  _subtasks = _subtasks
                                      .where((s) => s.id != subtask.id)
                                      .toList();
                                }),
                                icon: const Icon(Icons.close, size: 16),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _subtaskInput,
                              decoration: InputDecoration(
                                hintText: l10n.subtaskHint,
                                isDense: true,
                              ),
                              onSubmitted: (_) => _addSubtask(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: _addSubtask,
                            icon: const Icon(Icons.add),
                            tooltip: l10n.addSubtask,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    if (isEdit)
                      TextButton.icon(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(l10n.delete),
                              content: Text(l10n.deleteTaskConfirm),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: Text(l10n.cancel),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: Text(l10n.delete),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true) return;
                          await ref
                              .read(tasksViewModelProvider.notifier)
                              .delete(widget.task!.id);
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(l10n.delete),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: _save, child: Text(l10n.save)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.onTimeTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onTimeTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onTimeTap != null)
                  InkResponse(
                    onTap: onTimeTap,
                    radius: 16,
                    child: Icon(
                      Icons.access_time,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: theme.inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
