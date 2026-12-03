import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/repositories.dart';
import '../domain/services/productivity_service.dart';
import 'local/local_repositories.dart';
import 'local/local_store.dart';

/// Overridden in `main()` (and in tests) with a ready-to-use store.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw UnimplementedError(
    'localStoreProvider must be overridden with a LocalStore instance.',
  ),
);

/// Dependency injection: every repository is a provider, so the whole data
/// layer can be swapped in one place.
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => LocalTaskRepository(ref.watch(localStoreProvider)),
);

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => LocalProjectRepository(ref.watch(localStoreProvider)),
);

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => LocalNoteRepository(ref.watch(localStoreProvider)),
);

final focusRepositoryProvider = Provider<FocusRepository>(
  (ref) => LocalFocusRepository(ref.watch(localStoreProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => LocalNotificationRepository(ref.watch(localStoreProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(localStoreProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(ref.watch(localStoreProvider)),
);

final productivityServiceProvider = Provider<ProductivityService>(
  (ref) => const ProductivityService(),
);
