import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'firebase_config.dart';

/// Why the app is (or is not) talking to Firebase.
enum FirebaseMode {
  /// Real Firebase project configured and initialised.
  cloud,

  /// No `firebase_options.dart` values yet — everything stays on-device.
  demo,

  /// Options look valid but `initializeApp` failed (bad key, no network, ...).
  error,
}

/// Result of the one-time bootstrap, exposed to the widget tree as a provider.
class FirebaseStatus {
  const FirebaseStatus({required this.mode, this.error, this.projectId});

  final FirebaseMode mode;
  final Object? error;
  final String? projectId;

  bool get isCloud => mode == FirebaseMode.cloud;

  String get label => switch (mode) {
    FirebaseMode.cloud => 'Firebase · ${projectId ?? 'connected'}',
    FirebaseMode.demo => 'Demo mode · local storage',
    FirebaseMode.error => 'Firebase error · local fallback',
  };
}

/// Initialises Firebase exactly once, before `runApp`.
///
/// Design goal: **never block the app**. If there is no configuration or the
/// network is down, TaskFlow still starts in offline/demo mode and every screen
/// keeps working against `LocalStore`.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static FirebaseStatus _status = const FirebaseStatus(mode: FirebaseMode.demo);

  static FirebaseStatus get status => _status;

  static Future<FirebaseStatus> initialize() async {
    if (!FirebaseConfig.isConfigured) {
      debugPrint('[TaskFlow] Firebase options are placeholders → demo mode.');
      return _status = const FirebaseStatus(mode: FirebaseMode.demo);
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      // Wait for the persisted session to be restored, otherwise the router
      // would flash the login screen on every cold start.
      try {
        await FirebaseAuth.instance.authStateChanges().first.timeout(
          const Duration(seconds: 4),
        );
      } on TimeoutException {
        debugPrint('[TaskFlow] Auth restore timed out, continuing.');
      }

      final projectId = Firebase.app().options.projectId;
      debugPrint('[TaskFlow] Firebase ready (project: $projectId).');
      return _status = FirebaseStatus(
        mode: FirebaseMode.cloud,
        projectId: projectId,
      );
    } catch (error, stack) {
      debugPrint('[TaskFlow] Firebase init failed: $error');
      debugPrintStack(stackTrace: stack);
      return _status = FirebaseStatus(mode: FirebaseMode.error, error: error);
    }
  }
}
