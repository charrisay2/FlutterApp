import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/repositories.dart';
import '../domain/services/productivity_service.dart';
import '../firebase/firebase_bootstrap.dart';
import '../presentation/auth/auth_view_model.dart';
import 'firebase/firebase_auth_repository.dart';
import 'firebase/firestore_repositories.dart';
import 'local/local_repositories.dart';
import 'local/local_store.dart';

/// Overridden in `main()` (and in tests) with a ready-to-use store.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw UnimplementedError(
    'localStoreProvider must be overridden with a LocalStore instance.',
  ),
);

/// Overridden in `main()` with the result of `FirebaseBootstrap.initialize()`.
/// Defaults to demo mode so widget/unit tests never touch the network.
final firebaseStatusProvider = Provider<FirebaseStatus>(
  (ref) => FirebaseBootstrap.status,
);

/// `true` when a real Firebase project is wired up and initialised.
final isCloudProvider = Provider<bool>(
  (ref) => ref.watch(firebaseStatusProvider).isCloud,
);

/// UID of the signed-in Firebase user, or `null` in demo mode / signed out.
///
/// Every Firestore repository watches this, so signing in or out rebuilds the
/// whole data layer against the correct `users/{uid}` subtree.
final currentUidProvider = Provider<String?>((ref) {
  if (!ref.watch(isCloudProvider)) return null;
  return ref.watch(authViewModelProvider)?.id;
});

// ---------------------------------------------------------------------------
// Repositories — the single place where the backend is chosen.
// ---------------------------------------------------------------------------

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalTaskRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreTaskRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalProjectRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreProjectRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalNoteRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreNoteRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalFocusRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreFocusRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalNotificationRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreNotificationRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) {
    return LocalSettingsRepository(ref.watch(localStoreProvider));
  }
  final repository = FirestoreSettingsRepository(
    db: FirebaseFirestore.instance,
    uid: uid,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(isCloudProvider)) {
    return FirebaseAuthRepository(FirebaseAuth.instance);
  }
  return LocalAuthRepository(ref.watch(localStoreProvider));
});

final productivityServiceProvider = Provider<ProductivityService>(
  (ref) => const ProductivityService(),
);
