import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/note.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import 'notes_view_model.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Note> _filter(List<Note> notes) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return notes;
    return notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = ref.watch(notesViewModelProvider);
    final notifier = ref.read(notesViewModelProvider.notifier);
    final notes = _filter(all);
    final pinned = notes.where((n) => n.pinned).toList();
    final others = notes.where((n) => !n.pinned).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n.notesTitle,
                subtitle: l10n.noteCountLabel(all.length),
                actions: [
                  FilledButton.icon(
                    onPressed: () => _showNoteDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.newNote),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                ),
              ),
              const SizedBox(height: 18),
              if (notes.isEmpty)
                Card(
                  child: EmptyState(
                    icon: Icons.sticky_note_2_outlined,
                    title: l10n.noNotes,
                    message: l10n.noNotesHint,
                    action: FilledButton.icon(
                      onPressed: () => _showNoteDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.newNote),
                    ),
                  ),
                )
              else ...[
                if (pinned.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.push_pin,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.pinned,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _NotesGrid(
                    notes: pinned,
                    onTap: (note) => _showNoteDialog(context, note: note),
                    onPin: notifier.togglePin,
                  ),
                  const SizedBox(height: 20),
                ],
                if (others.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.notes,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.others,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _NotesGrid(
                    notes: others,
                    onTap: (note) => _showNoteDialog(context, note: note),
                    onPin: notifier.togglePin,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showNoteDialog(BuildContext context, {Note? note}) {
    return showDialog<void>(
      context: context,
      builder: (context) => _NoteDialog(note: note),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  const _NotesGrid({
    required this.notes,
    required this.onTap,
    required this.onPin,
  });

  final List<Note> notes;
  final void Function(Note) onTap;
  final void Function(Note) onPin;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1040
            ? 4
            : constraints.maxWidth >= 760
            ? 3
            : constraints.maxWidth >= 480
            ? 2
            : 1;
        const spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final note in notes)
              SizedBox(
                width: width,
                child: _NoteCard(
                  note: note,
                  onTap: () => onTap(note),
                  onPin: () => onPin(note),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onTap,
    required this.onPin,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final base = Color(note.colorValue);
    final background = isDark
        ? Color.alphaBlend(
            base.withValues(alpha: 0.16),
            theme.colorScheme.surface,
          )
        : base;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? theme.colorScheme.outlineVariant
                : base.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? theme.colorScheme.onSurface
                          : Colors.black87,
                    ),
                  ),
                ),
                InkResponse(
                  onTap: onPin,
                  radius: 16,
                  child: Icon(
                    note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                    size: 15,
                    color: isDark
                        ? theme.colorScheme.onSurfaceVariant
                        : Colors.black54,
                  ),
                ),
              ],
            ),
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                note.content,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.45,
                  color: isDark
                      ? theme.colorScheme.onSurfaceVariant
                      : Colors.black87,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              Fmt.dateTime(note.updatedAt),
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: isDark
                    ? theme.colorScheme.onSurfaceVariant
                    : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteDialog extends ConsumerStatefulWidget {
  const _NoteDialog({this.note});

  final Note? note;

  @override
  ConsumerState<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends ConsumerState<_NoteDialog> {
  late final TextEditingController _title;
  late final TextEditingController _content;
  late int _colorValue;

  static const List<int> _palette = [
    0xFFFFEAA7,
    0xFFB2F2BB,
    0xFFA5D8FF,
    0xFFFFD6A5,
    0xFFFFC9C9,
    0xFFE5DBFF,
  ];

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _content = TextEditingController(text: widget.note?.content ?? '');
    _colorValue = widget.note?.colorValue ?? _palette.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(notesViewModelProvider.notifier);
    final existing = widget.note;
    if (existing == null) {
      await notifier.create(
        title: _title.text,
        content: _content.text,
        colorValue: _colorValue,
      );
    } else {
      await notifier.save(
        existing.copyWith(
          title: _title.text.trim().isEmpty
              ? l10n.noteTitle
              : _title.text.trim(),
          content: _content.text,
          colorValue: _colorValue,
          updatedAt: DateTime.now(),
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
        widget.note == null ? l10n.newNote : l10n.edit,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _title,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.noteTitle),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _content,
                minLines: 6,
                maxLines: 12,
                decoration: InputDecoration(
                  hintText: l10n.noteContent,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (final value in _palette)
                    InkWell(
                      onTap: () => setState(() => _colorValue = value),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Color(value),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == value
                                ? theme.colorScheme.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.note != null)
          TextButton.icon(
            onPressed: () async {
              final confirmed = await confirmDialog(
                context,
                title: l10n.delete,
                message: l10n.deleteNoteConfirm,
                confirmLabel: l10n.delete,
                cancelLabel: l10n.cancel,
              );
              if (!confirmed) return;
              await ref
                  .read(notesViewModelProvider.notifier)
                  .delete(widget.note!.id);
              if (context.mounted) Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            icon: const Icon(Icons.delete_outline, size: 16),
            label: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
