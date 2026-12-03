import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../common/labels.dart';
import '../common/widgets.dart';
import 'task_editor_sheet.dart';
import 'tasks_view_model.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tasksViewModelProvider);
    final tasks = state.visible;
    final notifier = ref.read(tasksViewModelProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n.myTasks,
                subtitle: l10n.taskCountLabel(state.all.length),
                actions: [
                  FilledButton.icon(
                    onPressed: () => showTaskEditor(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.newTask),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                onChanged: notifier.setQuery,
                decoration: InputDecoration(
                  hintText: l10n.searchTasks,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: state.query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _search.clear();
                            notifier.setQuery('');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in TaskFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter.label(l10n)),
                          selected: state.filter == filter,
                          onSelected: (_) => notifier.setFilter(filter),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                  child: tasks.isEmpty
                      ? EmptyState(
                          icon: Icons.task_alt,
                          title: l10n.noTasks,
                          message: l10n.noTasksHint,
                          action: FilledButton.icon(
                            onPressed: () => showTaskEditor(context),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(l10n.newTask),
                          ),
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < tasks.length; i++) ...[
                              TaskTile(
                                task: tasks[i],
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
