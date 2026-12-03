import '../models/app_notification.dart';
import '../models/focus_session.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user_settings.dart';

/// Repository contracts.
///
/// The UI never knows whether data comes from `SharedPreferences` (demo mode)
/// or Cloud Firestore. Swapping backends means writing a new implementation of
/// these interfaces and changing one provider in `data/providers.dart`.
abstract interface class TaskRepository {
  List<Task> readAll();

  Future<void> upsert(Task task);

  Future<void> deleteById(String id);

  Future<void> replaceAll(List<Task> tasks);

  Stream<List<Task>> watch();
}

abstract interface class ProjectRepository {
  List<Project> readAll();

  Future<void> upsert(Project project);

  Future<void> deleteById(String id);

  Stream<List<Project>> watch();
}

abstract interface class NoteRepository {
  List<Note> readAll();

  Future<void> upsert(Note note);

  Future<void> deleteById(String id);

  Stream<List<Note>> watch();
}

abstract interface class FocusRepository {
  List<FocusSession> readAll();

  Future<void> add(FocusSession session);

  Stream<List<FocusSession>> watch();
}

abstract interface class NotificationRepository {
  List<AppNotification> readAll();

  Future<void> add(AppNotification notification);

  Future<void> markAllRead();

  Future<void> clear();

  Stream<List<AppNotification>> watch();
}

abstract interface class SettingsRepository {
  UserSettings read();

  Future<void> save(UserSettings settings);

  Stream<UserSettings> watch();
}

abstract interface class AuthRepository {
  AppUser? currentUser();

  Future<AppUser> signInWithGoogle();

  Future<void> signOut();

  Stream<AppUser?> watch();
}
