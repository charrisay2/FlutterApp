import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/auth_errors.dart';
import '../../domain/models/user_settings.dart';
import '../../domain/repositories/repositories.dart';
import '../../firebase/firebase_config.dart';

/// Google sign-in backed by Firebase Authentication.
///
/// Three flows, picked automatically:
///  * **Web** → `signInWithPopup` (Firebase JS SDK).
///  * **Android / iOS with client IDs** → native Google sheet via
///    `google_sign_in`, then exchanged for a Firebase credential.
///  * **Anything else / native not configured** → `signInWithProvider`, which
///    opens the system browser. This works with zero native setup, so the app
///    is never blocked on a missing `GoogleService-Info.plist`.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  static bool _googleInitialized = false;

  @override
  AppUser? currentUser() => _map(_auth.currentUser);

  @override
  Stream<AppUser?> watch() => _auth.authStateChanges().map(_map);

  @override
  Future<AppUser> signInWithGoogle() async {
    final credential = await _signIn();
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Google sign-in returned no Firebase user.',
      );
    }
    return _map(user)!;
  }

  @override
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Not initialised / not supported — Firebase sign-out below is enough.
    }
    await _auth.signOut();
  }

  // ---------------------------------------------------------------------------

  Future<UserCredential> _signIn() async {
    if (kIsWeb) {
      return _auth.signInWithPopup(GoogleAuthProvider());
    }

    final native = await _tryNativeSignIn();
    if (native != null) return native;

    // Fallback: Firebase's own OAuth flow (ASWebAuthenticationSession on iOS,
    // Custom Tabs on Android). No plist / URL scheme required.
    return _auth.signInWithProvider(GoogleAuthProvider());
  }

  Future<UserCredential?> _tryNativeSignIn() async {
    if (!GoogleSignIn.instance.supportsAuthenticate()) return null;

    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) return null;

      return await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const SignInCancelledException();
      }
      debugPrint('[TaskFlow] native Google sign-in failed: $error');
      return null; // → fall back to signInWithProvider
    } catch (error) {
      debugPrint('[TaskFlow] native Google sign-in unavailable: $error');
      return null;
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: GoogleSignInConfig.iosClientId,
      serverClientId: GoogleSignInConfig.webClientId,
    );
    _googleInitialized = true;
  }

  AppUser? _map(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final fallbackName = email.isEmpty
        ? 'TaskFlow User'
        : email.split('@').first;
    return AppUser(
      id: user.uid,
      displayName: (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : fallbackName,
      email: email,
      photoUrl: user.photoURL,
      isDemo: false,
    );
  }
}
