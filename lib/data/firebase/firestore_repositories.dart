import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/app_notification.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/note.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task.dart';
import '../../domain/models/user_settings.dart';
import '../../domain/repositories/repositories.dart';

/// Every user's data lives under `users/{uid}/<collection>` so the security
/// rules can be a one-liner (see `firestore.rules`).
///
/// Firestore has no synchronous API, but the whole UI was written against
/// `List<T> readAll()`. This helper bridges the gap: it keeps a live listener
/// running and mirrors the latest snapshot into an in-memory cache, so
/// `readAll()` is instant while `watch()` still streams realtime updates.
class _UserCollection<T> {
  _UserCollection({
    required FirebaseFirestore db,
    required String uid,
    required String name,
    required this.decode,
    required this.encode,
    required this.idOf,
  }) : _db = db,
       _ref = db.collection('users').doc(uid).collection(name) {
    _subscription = _ref.snapshots().listen(
      _onSnapshot,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('[TaskFlow] Firestore "$name" stream error: $error');
        if (!_controller.isClosed) _controller.addError(error, stackTrace);
      },
    );
  }

  final FirebaseFirestore _db;
  final CollectionReference<Map<String, dynamic>> _ref;
  final T Function(Map<String, dynamic> data) decode;
  final Map<String, dynamic> Function(T item) encode;
  final String Function(T item) idOf;

  final StreamController<List<T>> _controller =
      StreamController<List<T>>.broadcast();
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;

  List<T> _cache = const [];

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    _cache = snapshot.docs
        .map((doc) => decode(doc.data()))
        .toList(growable: false);
    if (!_controller.isClosed) _controller.add(_cache);
  }

  List<T> readAll() => _cache;

  Stream<List<T>> watch() async* {
    yield _cache;
    yield* _controller.stream;
  }

  Future<void> upsert(T item) => _ref.doc(idOf(item)).set(encode(item));

  Future<void> deleteById(String id) => _ref.doc(id).delete();

  Future<void> replaceAll(List<T> items) async {
    final batch = _db.batch();
    final existing = await _ref.get();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final item in items) {
      batch.set(_ref.doc(idOf(item)), encode(item));
    }
    await batch.commit();
  }

  Future<void> mutateAll(T Function(T item) transform) async {
    final batch = _db.batch();
    for (final item in _cache) {
      batch.set(_ref.doc(idOf(item)), encode(transform(item)));
    }
    await batch.commit();
  }

  Future<void> deleteAll() async {
    final batch = _db.batch();
    final existing = await _ref.get();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  void dispose() {
    _subscription.cancel();
    _controller.close();
  }
}

class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository({required FirebaseFirestore db, required String uid})
    : _collection = _UserCollection<Task>(
        db: db,
        uid: uid,
        name: 'tasks',
        decode: Task.fromJson,
        encode: (item) => item.toJson(),
        idOf: (task) => task.id,
      );

  final _UserCollection<Task> _collection;

  @override
  List<Task> readAll() => _collection.readAll();

  @override
  Stream<List<Task>> watch() => _collection.watch();

  @override
  Future<void> upsert(Task task) => _collection.upsert(task);

  @override
  Future<void> deleteById(String id) => _collection.deleteById(id);

  @override
  Future<void> replaceAll(List<Task> tasks) => _collection.replaceAll(tasks);

  void dispose() => _collection.dispose();
}

class FirestoreProjectRepository implements ProjectRepository {
  FirestoreProjectRepository({
    required FirebaseFirestore db,
    required String uid,
  }) : _collection = _UserCollection<Project>(
         db: db,
         uid: uid,
         name: 'projects',
         decode: Project.fromJson,
         encode: (item) => item.toJson(),
         idOf: (project) => project.id,
       );

  final _UserCollection<Project> _collection;

  @override
  List<Project> readAll() => _collection.readAll();

  @override
  Stream<List<Project>> watch() => _collection.watch();

  @override
  Future<void> upsert(Project project) => _collection.upsert(project);

  @override
  Future<void> deleteById(String id) => _collection.deleteById(id);

  void dispose() => _collection.dispose();
}

class FirestoreNoteRepository implements NoteRepository {
  FirestoreNoteRepository({required FirebaseFirestore db, required String uid})
    : _collection = _UserCollection<Note>(
        db: db,
        uid: uid,
        name: 'notes',
        decode: Note.fromJson,
        encode: (item) => item.toJson(),
        idOf: (note) => note.id,
      );

  final _UserCollection<Note> _collection;

  @override
  List<Note> readAll() => _collection.readAll();

  @override
  Stream<List<Note>> watch() => _collection.watch();

  @override
  Future<void> upsert(Note note) => _collection.upsert(note);

  @override
  Future<void> deleteById(String id) => _collection.deleteById(id);

  void dispose() => _collection.dispose();
}

class FirestoreFocusRepository implements FocusRepository {
  FirestoreFocusRepository({required FirebaseFirestore db, required String uid})
    : _collection = _UserCollection<FocusSession>(
        db: db,
        uid: uid,
        name: 'focus_sessions',
        decode: FocusSession.fromJson,
        encode: (item) => item.toJson(),
        idOf: (session) => session.id,
      );

  final _UserCollection<FocusSession> _collection;

  @override
  List<FocusSession> readAll() => _collection.readAll();

  @override
  Stream<List<FocusSession>> watch() => _collection.watch();

  @override
  Future<void> add(FocusSession session) => _collection.upsert(session);

  void dispose() => _collection.dispose();
}

class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({
    required FirebaseFirestore db,
    required String uid,
  }) : _collection = _UserCollection<AppNotification>(
         db: db,
         uid: uid,
         name: 'notifications',
         decode: AppNotification.fromJson,
         encode: (item) => item.toJson(),
         idOf: (notification) => notification.id,
       );

  final _UserCollection<AppNotification> _collection;

  @override
  List<AppNotification> readAll() => _collection.readAll();

  @override
  Stream<List<AppNotification>> watch() => _collection.watch();

  @override
  Future<void> add(AppNotification notification) =>
      _collection.upsert(notification);

  @override
  Future<void> markAllRead() =>
      _collection.mutateAll((n) => n.copyWith(read: true));

  @override
  Future<void> clear() => _collection.deleteAll();

  void dispose() => _collection.dispose();
}

/// Settings are a single document: `users/{uid}/settings/preferences`.
class FirestoreSettingsRepository implements SettingsRepository {
  FirestoreSettingsRepository({
    required FirebaseFirestore db,
    required String uid,
  }) : _doc = db
           .collection('users')
           .doc(uid)
           .collection('settings')
           .doc('preferences') {
    _subscription = _doc.snapshots().listen(
      (snapshot) {
        final data = snapshot.data();
        if (data == null) return;
        _cache = UserSettings.fromJson(data);
        if (!_controller.isClosed) _controller.add(_cache);
      },
      onError: (Object error) {
        debugPrint('[TaskFlow] Firestore settings stream error: $error');
      },
    );
  }

  final DocumentReference<Map<String, dynamic>> _doc;
  final StreamController<UserSettings> _controller =
      StreamController<UserSettings>.broadcast();
  late final StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>
  _subscription;

  UserSettings _cache = const UserSettings();

  @override
  UserSettings read() => _cache;

  @override
  Future<void> save(UserSettings settings) async {
    _cache = settings;
    await _doc.set(settings.toJson());
    if (!_controller.isClosed) _controller.add(settings);
  }

  @override
  Stream<UserSettings> watch() async* {
    yield _cache;
    yield* _controller.stream;
  }

  void dispose() {
    _subscription.cancel();
    _controller.close();
  }
}
