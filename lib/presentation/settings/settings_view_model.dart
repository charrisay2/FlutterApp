import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase/firestore_seeder.dart';
import '../../data/providers.dart';
import '../../domain/models/user_settings.dart';
import '../auth/auth_view_model.dart';
import '../focus/focus_view_model.dart';
import '../notes/notes_view_model.dart';
import '../notifications/notifications_view_model.dart';
import '../projects/projects_view_model.dart';
import '../tasks/tasks_view_model.dart';

/// Owns the theme mode, locale and notification/Pomodoro preferences.
class SettingsViewModel extends Notifier<UserSettings> {
  @override
  UserSettings build() {
    final repository = ref.watch(settingsRepositoryProvider);

    var alive = true;
    final subscription = repository.watch().listen((settings) {
      if (!alive) return;
      state = settings;
    });
    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    return repository.read();
  }

  Future<void> _save(UserSettings next) async {
    await ref.read(settingsRepositoryProvider).save(next);
    state = next;
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _save(state.copyWith(themeMode: mode));

  Future<void> setLocale(String localeCode) =>
      _save(state.copyWith(localeCode: localeCode));

  Future<void> setNotificationsEnabled(bool enabled) =>
      _save(state.copyWith(notificationsEnabled: enabled));

  Future<void> setReminderLead(int minutes) =>
      _save(state.copyWith(reminderLeadMinutes: minutes));

  Future<void> setPomodoro({int? focus, int? shortBreak, int? longBreak}) =>
      _save(
        state.copyWith(
          focusMinutes: focus,
          shortBreakMinutes: shortBreak,
          longBreakMinutes: longBreak,
        ),
      );

  Future<void> setBiometricLock(bool enabled) =>
      _save(state.copyWith(biometricLock: enabled));

  Future<void> setProfile({String? displayName, String? email}) =>
      _save(state.copyWith(displayName: displayName, email: email));

  /// Wipes the current account (local or Firestore), reseeds the demo dataset
  /// and refreshes every ViewModel.
  Future<void> resetDemoData() async {
    final uid = ref.read(currentUidProvider);
    if (uid != null && ref.read(isCloudProvider)) {
      await FirestoreSeeder.wipeUserData(uid);
      final user = ref.read(authViewModelProvider);
      if (user != null) {
        await FirestoreSeeder.ensureUserData(user);
      }
    } else {
      await ref.read(localStoreProvider).resetAll();
    }
    ref.invalidate(tasksViewModelProvider);
    ref.invalidate(projectsViewModelProvider);
    ref.invalidate(notesViewModelProvider);
    ref.invalidate(notificationsViewModelProvider);
    ref.invalidate(focusViewModelProvider);
    ref.invalidate(settingsViewModelProvider);
  }
}

final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, UserSettings>(SettingsViewModel.new);

/// Convenience provider used by `MaterialApp`.
final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(settingsViewModelProvider).themeMode,
);

final localeCodeProvider = Provider<String>(
  (ref) => ref.watch(settingsViewModelProvider).localeCode,
);
