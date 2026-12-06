import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/note.dart';
import '../../domain/models/note_sticker.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/sticker_view.dart';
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
    final ink = isDark ? theme.colorScheme.onSurface : Colors.black87;
    final inkSoft = isDark
        ? theme.colorScheme.onSurfaceVariant
        : Colors.black54;
    final sticker = note.sticker;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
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
                if (note.hasImage) ...[
                  PolaroidFrame(
                    child: NoteImageView(source: note.imageData!, height: 116),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  note.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                if (note.content.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    note.content,
                    maxLines: note.hasImage ? 4 : 6,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.45,
                      color: ink,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.dateTime(note.updatedAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: inkSoft,
                        ),
                      ),
                    ),
                    InkResponse(
                      onTap: onPin,
                      radius: 16,
                      child: Icon(
                        note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                        size: 15,
                        color: inkSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Sticker stuck on the corner of the card, like on real paper.
          if (sticker != null)
            Positioned(
              top: -11,
              right: 10,
              child: StickerView(sticker: sticker, size: 48),
            ),
        ],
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
  final ImagePicker _picker = ImagePicker();

  late int _colorValue;
  String? _stickerId;
  String? _imageData;
  bool _picking = false;

  // Firestore caps a document at 1 MiB and base64 grows by ~4/3, so a
  // 600 KB source stays comfortably inside the limit.
  static const int _maxPhotoBytes = 600 * 1024;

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
    _stickerId = widget.note?.stickerId;
    _imageData = widget.note?.imageData;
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
        stickerId: _stickerId,
        imageData: _imageData,
      );
    } else {
      await notifier.save(
        existing.copyWith(
          title: _title.text.trim().isEmpty
              ? l10n.noteTitle
              : _title.text.trim(),
          content: _content.text,
          colorValue: _colorValue,
          stickerId: _stickerId,
          clearSticker: _stickerId == null,
          imageData: _imageData,
          clearImage: _imageData == null,
          updatedAt: DateTime.now(),
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _picking = true);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 60,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > _maxPhotoBytes) {
        messenger?.showSnackBar(SnackBar(content: Text(l10n.photoTooLarge)));
        return;
      }
      if (!mounted) return;
      setState(
        () => _imageData =
            'data:${_mimeOf(picked)};base64,'
            '${base64Encode(bytes)}',
      );
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.pickPhotoFailed)));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String _mimeOf(XFile file) {
    final mime = file.mimeType;
    if (mime != null && mime.startsWith('image/')) return mime;
    final name = file.name.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.gif')) return 'image/gif';
    if (name.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final previewSticker = stickerById(_stickerId);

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
                minLines: 5,
                maxLines: 10,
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
              const SizedBox(height: 18),
              _DialogSectionLabel(
                text: l10n.noteSticker,
                hint: l10n.noteStickerHint,
                preview: previewSticker == null
                    ? null
                    : StickerView(
                        sticker: previewSticker,
                        size: 28,
                        rotation: 0,
                      ),
              ),
              const SizedBox(height: 10),
              StickerSelector(
                selectedId: _stickerId,
                onSelect: (id) => setState(() => _stickerId = id),
              ),
              const SizedBox(height: 18),
              _DialogSectionLabel(
                text: l10n.notePhoto,
                hint: l10n.notePhotoHint,
              ),
              const SizedBox(height: 10),
              if (_imageData == null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _picking ? null : _pickPhoto,
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 18,
                    ),
                    label: Text(l10n.pickPhoto),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PolaroidFrame(
                      child: NoteImageView(source: _imageData!, height: 132),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      children: [
                        TextButton.icon(
                          onPressed: _picking ? null : _pickPhoto,
                          icon: const Icon(Icons.swap_horiz, size: 16),
                          label: Text(l10n.changePhoto),
                        ),
                        TextButton.icon(
                          onPressed: () => setState(() => _imageData = null),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.danger,
                          ),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: Text(l10n.removePhoto),
                        ),
                      ],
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

/// Small label + hint used above the sticker/photo sections.
class _DialogSectionLabel extends StatelessWidget {
  const _DialogSectionLabel({
    required this.text,
    required this.hint,
    this.preview,
  });

  final String text;
  final String hint;

  /// Optional live preview of the chosen sticker, shown next to the label.
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (preview != null) ...[const SizedBox(width: 8), preview!],
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
