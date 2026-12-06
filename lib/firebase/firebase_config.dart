import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Reads the generated Firebase options and tells the app whether a real
/// Firebase project has been wired up yet.
///
/// The check is intentionally tolerant: it survives `flutterfire configure`
/// overwriting `lib/firebase_options.dart`, because it only inspects the values
/// instead of relying on a marker class.
class FirebaseConfig {
  const FirebaseConfig._();

  /// Value written by the template in `lib/firebase_options.dart`.
  static const String _placeholder = 'PASTE_ME';

  static bool get isConfigured {
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      return options.apiKey.isNotEmpty &&
          options.apiKey != _placeholder &&
          !options.apiKey.contains(_placeholder) &&
          options.appId.isNotEmpty &&
          options.appId != _placeholder &&
          options.projectId.isNotEmpty;
    } catch (_) {
      // Unsupported platform (e.g. Windows desktop) — fall back to demo mode.
      return false;
    }
  }

  /// Seed a brand-new account with the demo dataset so the first login does not
  /// land on an empty dashboard. Set to `false` for a "clean" production app.
  static const bool seedDemoDataOnFirstLogin = true;

  /// Debug helper: prints which backend the app is running against.
  static void logMode() {
    final mode = isConfigured
        ? 'Firebase (project: ${projectId()})'
        : 'Demo / local only (no Firebase options)';
    debugPrint('[TaskFlow] backend: $mode');
  }

  static String projectId() {
    try {
      return DefaultFirebaseOptions.currentPlatform.projectId;
    } catch (_) {
      return 'unknown';
    }
  }
}

/// Google Sign-In identifiers.
///
/// Only needed for the *native* Google sheet on Android/iOS. If both are left
/// empty the app automatically falls back to Firebase's browser-based OAuth
/// flow (`signInWithProvider`), which needs no extra setup at all.
///
/// Where to find them — Firebase Console → Project settings → General →
/// "Your apps" → Web app → `Web client ID` (that is [webClientId]).
/// For iOS, download `GoogleService-Info.plist`: its `CLIENT_ID` is
/// [iosClientId] and `REVERSED_CLIENT_ID` is the URL scheme.
class GoogleSignInConfig {
  const GoogleSignInConfig._();

  /// iOS OAuth client ID, e.g. `1234-abc.apps.googleusercontent.com`.
  static const String? iosClientId = null;

  /// Web OAuth client ID. Also used as `serverClientId` on Android.
  static const String? webClientId = null;

  /// `true` when at least one native identifier is available.
  static bool get hasNativeCredentials =>
      (iosClientId?.isNotEmpty ?? false) || (webClientId?.isNotEmpty ?? false);
}
