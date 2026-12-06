import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../data/providers.dart';
import '../../domain/models/note.dart';

class NotesViewModel extends Notifier<List<Note>> {
  @override
  List<Note> build() {
    final repository = ref.watch(noteRepositoryProvider);

    var alive = true;
    final subscription = repository.watch().listen((items) {
      if (!alive) return;
      state = _sorted(items);
    });
    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    return _sorted(repository.readAll());
  }

  List<Note> _sorted(List<Note> notes) {
    final copy = [...notes];
    copy.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return copy;
  }

  Future<void> save(Note note) async {
    await ref.read(noteRepositoryProvider).upsert(note);
    state = _sorted(ref.read(noteRepositoryProvider).readAll());
  }

  Future<void> delete(String id) async {
    await ref.read(noteRepositoryProvider).deleteById(id);
    state = _sorted(ref.read(noteRepositoryProvider).readAll());
  }

  Future<void> togglePin(Note note) =>
      save(note.copyWith(pinned: !note.pinned, updatedAt: DateTime.now()));

  Future<Note> create({
    required String title,
    String content = '',
    int colorValue = 0xFFFFEAA7,
    String? projectId,
    String? stickerId,
    String? imageData,
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: idGenerator.next('note'),
      title: title.trim().isEmpty ? 'Ghi chú mới' : title.trim(),
      content: content,
      colorValue: colorValue,
      projectId: projectId,
      stickerId: stickerId,
      imageData: imageData,
      createdAt: now,
      updatedAt: now,
    );
    await save(note);
    return note;
  }
}

final notesViewModelProvider = NotifierProvider<NotesViewModel, List<Note>>(
  NotesViewModel.new,
);

final pinnedNotesProvider = Provider<List<Note>>(
  (ref) => ref.watch(notesViewModelProvider).where((n) => n.pinned).toList(),
);

final otherNotesProvider = Provider<List<Note>>(
  (ref) => ref.watch(notesViewModelProvider).where((n) => !n.pinned).toList(),
);
