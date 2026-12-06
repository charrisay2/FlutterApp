import 'package:flutter/material.dart';

/// Signed-in user. In demo mode it is created locally; with Firebase it comes
/// from `FirebaseAuth.instance.currentUser`.
class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.isDemo = true,
  });

  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final bool isDemo;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'TF';
    String head(String value) => value.isEmpty ? '' : value.substring(0, 1);
    if (parts.length == 1) return head(parts.first).toUpperCase();
    return (head(parts.first) + head(parts.last)).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
    'isDemo': isDemo,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String? ?? 'demo',
    displayName: json['displayName'] as String? ?? 'TaskFlow User',
    email: json['email'] as String? ?? 'demo@taskflow.app',
    photoUrl: json['photoUrl'] as String?,
    isDemo: json['isDemo'] as bool? ?? true,
  );
}

/// All user preferences, persisted as a single document.
class UserSettings {
  const UserSettings({
    this.displayName = 'Nguyễn Phú Quốc',
    this.email = 'phuquoc@taskflow.app',
    this.themeMode = ThemeMode.system,
    this.localeCode = 'vi',
    this.notificationsEnabled = true,
    this.reminderLeadMinutes = 30,
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.biometricLock = false,
  });

  final String displayName;
  final String email;
  final ThemeMode themeMode;

  /// `vi` or `en`.
  final String localeCode;
  final bool notificationsEnabled;
  final int reminderLeadMinutes;
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final bool biometricLock;

  UserSettings copyWith({
    String? displayName,
    String? email,
    ThemeMode? themeMode,
    String? localeCode,
    bool? notificationsEnabled,
    int? reminderLeadMinutes,
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    bool? biometricLock,
  }) => UserSettings(
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode ?? this.localeCode,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
    longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
    biometricLock: biometricLock ?? this.biometricLock,
  );

  static String themeModeToId(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
  };

  static ThemeMode themeModeFromId(String? id) => switch (id) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'email': email,
    'themeMode': themeModeToId(themeMode),
    'localeCode': localeCode,
    'notificationsEnabled': notificationsEnabled,
    'reminderLeadMinutes': reminderLeadMinutes,
    'focusMinutes': focusMinutes,
    'shortBreakMinutes': shortBreakMinutes,
    'longBreakMinutes': longBreakMinutes,
    'biometricLock': biometricLock,
  };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
    displayName: json['displayName'] as String? ?? 'Nguyễn Phú Quốc',
    email: json['email'] as String? ?? 'phuquoc@taskflow.app',
    themeMode: themeModeFromId(json['themeMode'] as String?),
    localeCode: json['localeCode'] as String? ?? 'vi',
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    reminderLeadMinutes: (json['reminderLeadMinutes'] as num?)?.toInt() ?? 30,
    focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 25,
    shortBreakMinutes: (json['shortBreakMinutes'] as num?)?.toInt() ?? 5,
    longBreakMinutes: (json['longBreakMinutes'] as num?)?.toInt() ?? 15,
    biometricLock: json['biometricLock'] as bool? ?? false,
  );
}
