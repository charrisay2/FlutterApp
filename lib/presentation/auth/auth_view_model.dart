import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase/firestore_seeder.dart';
import '../../data/providers.dart';
import '../../domain/models/user_settings.dart';

/// Authentication ViewModel — the single source of truth for "who is signed in".
///
/// It is initialised synchronously from the repository (so the router never
/// flashes the wrong screen) and then follows the backend stream, which makes
/// sign-in on another device / tab show up here automatically.
class AuthViewModel extends Notifier<AppUser?> {
  AppUser? _current;

  @override
  AppUser? build() {
    final repository = ref.read(authRepositoryProvider);
    _current = repository.currentUser();

    var alive = true;
    final subscription = repository.watch().listen((user) {
      if (!alive) return;
      if (user?.id == _current?.id && user?.photoUrl == _current?.photoUrl) {
        _current = user;
        return;
      }
      _current = user;
      state = user;
    });

    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    return _current;
  }

  Future<void> signInWithGoogle() async {
    final repository = ref.read(authRepositoryProvider);
    final user = await repository.signInWithGoogle();

    // Prepare the Firestore document *before* publishing the new uid, so the
    // repositories do not start listening to an unseeded account.
    if (ref.read(isCloudProvider)) {
      await FirestoreSeeder.ensureUserData(user);
    }

    _current = user;
    state = user;
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    _current = null;
    state = null;
  }
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AppUser?>(
  AuthViewModel.new,
);

final isSignedInProvider = Provider<bool>(
  (ref) => ref.watch(authViewModelProvider) != null,
);
