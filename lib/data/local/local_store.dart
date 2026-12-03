import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'seed_data.dart';

/// Thin persistence layer on top of `SharedPreferences`.
///
/// The app talks to repositories, never to this class directly. Swapping the
/// storage for Cloud Firestore only means providing a different repository
/// implementation (see `docs/firebase_integration.md`).
class LocalStore {
  LocalStore._(this._prefs);

  static const String _prefix = 'taskflow.v1';
  static const String _seededKey = '$_prefix.seeded';

  static const String tasksKey = '$_prefix.tasks';
  static const String projectsKey = '$_prefix.projects';
  static const String notesKey = '$_prefix.notes';
  static const String sessionsKey = '$_prefix.sessions';
  static const String notificationsKey = '$_prefix.notifications';
  static const String settingsKey = '$_prefix.settings';
  static const String userKey = '$_prefix.user';

  final SharedPreferences _prefs;

  /// Opens the store and seeds demo content the first time the app runs.
  static Future<LocalStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = LocalStore._(prefs);
    if (!store.isSeeded) {
      await store.seedDemoData();
    }
    return store;
  }

  /// Builds a store from an already-created instance (used by tests).
  static LocalStore fromPreferences(SharedPreferences prefs) =>
      LocalStore._(prefs);

  bool get isSeeded => _prefs.getBool(_seededKey) ?? false;

  List<Map<String, dynamic>> readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> items) =>
      _prefs.setString(key, jsonEncode(items));

  Map<String, dynamic>? readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic> value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<void> remove(String key) => _prefs.remove(key);

  /// Writes the demo dataset. Also used by the "Reset demo data" action.
  Future<void> seedDemoData({DateTime? now}) async {
    final clock = now ?? DateTime.now();
    await writeList(
      tasksKey,
      SeedData.tasks(clock).map((t) => t.toJson()).toList(),
    );
    await writeList(
      projectsKey,
      SeedData.projects(clock).map((p) => p.toJson()).toList(),
    );
    await writeList(
      notesKey,
      SeedData.notes(clock).map((n) => n.toJson()).toList(),
    );
    await writeList(
      sessionsKey,
      SeedData.sessions(clock).map((s) => s.toJson()).toList(),
    );
    await writeList(
      notificationsKey,
      SeedData.notifications(clock).map((n) => n.toJson()).toList(),
    );
    await _prefs.setBool(_seededKey, true);
  }

  /// Clears every TaskFlow key and reseeds.
  Future<void> resetAll() async {
    for (final key in [
      tasksKey,
      projectsKey,
      notesKey,
      sessionsKey,
      notificationsKey,
      settingsKey,
      userKey,
      _seededKey,
    ]) {
      await _prefs.remove(key);
    }
    await seedDemoData();
  }
}
