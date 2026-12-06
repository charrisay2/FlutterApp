import 'dart:async';

import '../../domain/models/app_notification.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/note.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task.dart';
import '../../domain/models/user_settings.dart';
import '../../domain/repositories/repositories.dart';
import 'local_store.dart';

/// A tiny helper that keeps an in-memory cache in sync with storage and
/// exposes it as a broadcast stream (the "realtime" part of the demo).
class _Collection<T> {
  _Collection(this._load, this._persist);

  final List<T> Function() _load;
  final Future<void> Function(List<T>) _persist;
  final StreamController<List<T>> _controller =
      StreamController<List<T>>.broadcast();

  List<T> read() => _load();

  Future<void> write(List<T> items) async {
    await _persist(items);
    _controller.add(List<T>.unmodifiable(items));
  }

  Stream<List<T>> watch() async* {
    yield List<T>.unmodifiable(read());
    yield* _controller.stream;
  }

  void dispose() => _controller.close();
}

class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(LocalStore store)
    : _collection = _Collection<Task>(
        () => store
            .readList(LocalStore.tasksKey)
            .map(Task.fromJson)
            .toList(growable: false),
        (items) => store.writeList(
          LocalStore.tasksKey,
          items.map((t) => t.toJson()).toList(),
        ),
      );

  final _Collection<Task> _collection;

  @override
  List<Task> readAll() => _collection.read();

  @override
  Future<void> upsert(Task task) async {
    final items = [..._collection.read()];
    final index = items.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      items[index] = task;
    } else {
      items.insert(0, task);
    }
    await _collection.write(items);
  }

  @override
  Future<void> deleteById(String id) async {
    final items = _collection.read().where((t) => t.id != id).toList();
    await _collection.write(items);
  }

  @override
  Future<void> replaceAll(List<Task> tasks) => _collection.write(tasks);

  @override
  Stream<List<Task>> watch() => _collection.watch();
}

class LocalProjectRepository implements ProjectRepository {
  LocalProjectRepository(LocalStore store)
    : _collection = _Collection<Project>(
        () => store
            .readList(LocalStore.projectsKey)
            .map(Project.fromJson)
            .toList(growable: false),
        (items) => store.writeList(
          LocalStore.projectsKey,
          items.map((p) => p.toJson()).toList(),
        ),
      );

  final _Collection<Project> _collection;

  @override
  List<Project> readAll() => _collection.read();

  @override
  Future<void> upsert(Project project) async {
    final items = [..._collection.read()];
    final index = items.indexWhere((p) => p.id == project.id);
    if (index >= 0) {
      items[index] = project;
    } else {
      items.insert(0, project);
    }
    await _collection.write(items);
  }

  @override
  Future<void> deleteById(String id) async {
    final items = _collection.read().where((p) => p.id != id).toList();
    await _collection.write(items);
  }

  @override
  Stream<List<Project>> watch() => _collection.watch();
}

class LocalNoteRepository implements NoteRepository {
  LocalNoteRepository(LocalStore store)
    : _collection = _Collection<Note>(
        () => store
            .readList(LocalStore.notesKey)
            .map(Note.fromJson)
            .toList(growable: false),
        (items) => store.writeList(
          LocalStore.notesKey,
          items.map((n) => n.toJson()).toList(),
        ),
      );

  final _Collection<Note> _collection;

  @override
  List<Note> readAll() => _collection.read();

  @override
  Future<void> upsert(Note note) async {
    final items = [..._collection.read()];
    final index = items.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      items[index] = note;
    } else {
      items.insert(0, note);
    }
    await _collection.write(items);
  }

  @override
  Future<void> deleteById(String id) async {
    final items = _collection.read().where((n) => n.id != id).toList();
    await _collection.write(items);
  }

  @override
  Stream<List<Note>> watch() => _collection.watch();
}

class LocalFocusRepository implements FocusRepository {
  LocalFocusRepository(LocalStore store)
    : _collection = _Collection<FocusSession>(
        () => store
            .readList(LocalStore.sessionsKey)
            .map(FocusSession.fromJson)
            .toList(growable: false),
        (items) => store.writeList(
          LocalStore.sessionsKey,
          items.map((s) => s.toJson()).toList(),
        ),
      );

  final _Collection<FocusSession> _collection;

  @override
  List<FocusSession> readAll() => _collection.read();

  @override
  Future<void> add(FocusSession session) async {
    final items = [..._collection.read(), session];
    await _collection.write(items);
  }

  @override
  Stream<List<FocusSession>> watch() => _collection.watch();
}

class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(LocalStore store)
    : _collection = _Collection<AppNotification>(
        () => store
            .readList(LocalStore.notificationsKey)
            .map(AppNotification.fromJson)
            .toList(growable: false),
        (items) => store.writeList(
          LocalStore.notificationsKey,
          items.map((n) => n.toJson()).toList(),
        ),
      );

  final _Collection<AppNotification> _collection;

  @override
  List<AppNotification> readAll() => _collection.read();

  @override
  Future<void> add(AppNotification notification) async {
    final items = [notification, ..._collection.read()];
    await _collection.write(items);
  }

  @override
  Future<void> markAllRead() async {
    final items = _collection
        .read()
        .map((n) => n.copyWith(read: true))
        .toList();
    await _collection.write(items);
  }

  @override
  Future<void> clear() => _collection.write(const []);

  @override
  Stream<List<AppNotification>> watch() => _collection.watch();
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._store);

  final LocalStore _store;
  final StreamController<UserSettings> _controller =
      StreamController<UserSettings>.broadcast();

  @override
  UserSettings read() {
    final json = _store.readMap(LocalStore.settingsKey);
    if (json == null) return const UserSettings();
    return UserSettings.fromJson(json);
  }

  @override
  Future<void> save(UserSettings settings) async {
    await _store.writeMap(LocalStore.settingsKey, settings.toJson());
    _controller.add(settings);
  }

  @override
  Stream<UserSettings> watch() async* {
    yield read();
    yield* _controller.stream;
  }
}

/// Demo authentication.
///
/// `signInWithGoogle` returns a local profile instead of calling Google. With
/// Firebase this becomes `GoogleAuthProvider` + `signInWithProvider`
/// (see `docs/firebase_integration.md`).
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store);

  final LocalStore _store;
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  @override
  AppUser? currentUser() {
    final json = _store.readMap(LocalStore.userKey);
    return json == null ? null : AppUser.fromJson(json);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final existing = currentUser();
    final user =
        existing ??
        const AppUser(
          id: 'demo-user',
          displayName: 'Nguyễn Phú Quốc',
          email: 'phuquoc@taskflow.app',
        );
    await _store.writeMap(LocalStore.userKey, user.toJson());
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _store.remove(LocalStore.userKey);
    _controller.add(null);
  }

  @override
  Stream<AppUser?> watch() async* {
    yield currentUser();
    yield* _controller.stream;
  }
}
