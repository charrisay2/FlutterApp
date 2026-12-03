import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import '../notes/notes_view_model.dart';
import '../projects/projects_view_model.dart';
import '../router/app_routes.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_view_model.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();

    final tasks = q.isEmpty
        ? const []
        : ref
              .watch(tasksViewModelProvider)
              .all
              .where(
                (t) =>
                    t.title.toLowerCase().contains(q) ||
                    t.description.toLowerCase().contains(q) ||
                    t.labels.any((l) => l.toLowerCase().contains(q)),
              )
              .toList();
    final projects = q.isEmpty
        ? const []
        : ref
              .watch(projectsViewModelProvider)
              .where(
                (p) =>
                    p.name.toLowerCase().contains(q) ||
                    p.description.toLowerCase().contains(q),
              )
              .toList();
    final notes = q.isEmpty
        ? const []
        : ref
              .watch(notesViewModelProvider)
              .where(
                (n) =>
                    n.title.toLowerCase().contains(q) ||
                    n.content.toLowerCase().contains(q),
              )
              .toList();

    final hasResults =
        tasks.isNotEmpty || projects.isNotEmpty || notes.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(title: l10n.navSearch),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 18),
              if (q.isEmpty)
                EmptyState(
                  icon: Icons.search,
                  title: l10n.searchHint,
                  message: l10n.searchEmpty,
                )
              else if (!hasResults)
                EmptyState(icon: Icons.search_off, title: l10n.searchEmpty)
              else ...[
                if (tasks.isNotEmpty) ...[
                  _ResultSection(title: l10n.sectionTasks, count: tasks.length),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        children: [
                          for (var i = 0; i < tasks.length; i++) ...[
                            TaskTile(
                              task: tasks[i],
                              onTap: () =>
                                  showTaskEditor(context, task: tasks[i]),
                            ),
                            if (i != tasks.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (projects.isNotEmpty) ...[
                  _ResultSection(
                    title: l10n.sectionProjects,
                    count: projects.length,
                  ),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < projects.length; i++) ...[
                          ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: Color(projects[i].colorValue)
                                  .withValues(alpha: 0.18),
                              child: Icon(
                                Icons.folder,
                                size: 16,
                                color: Color(projects[i].colorValue),
                              ),
                            ),
                            title: Text(projects[i].name),
                            subtitle: Text(
                              Fmt.fullDate(projects[i].deadline),
                              style: theme.textTheme.labelSmall,
                            ),
                            onTap: () => context.go(
                              ProjectDetailRoute(id: projects[i].id).location,
                            ),
                          ),
                          if (i != projects.length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (notes.isNotEmpty) ...[
                  _ResultSection(title: l10n.sectionNotes, count: notes.length),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < notes.length; i++) ...[
                          ListTile(
                            leading: const Icon(Icons.sticky_note_2_outlined),
                            title: Text(notes[i].title),
                            subtitle: Text(
                              notes[i].content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () =>
                                context.go(const NotesRoute().location),
                          ),
                          if (i != notes.length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
