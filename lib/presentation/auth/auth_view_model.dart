import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models/user_settings.dart';

/// Authentication ViewModel.
///
/// In demo mode `signIn` creates a local profile; with Firebase it becomes a
/// `GoogleAuthProvider` call and the state is driven by `authStateChanges()`.
class AuthViewModel extends Notifier<AppUser?> {
  @override
  AppUser? build() => ref.read(authRepositoryProvider).currentUser();

  Future<void> signInWithGoogle() async {
    state = await ref.read(authRepositoryProvider).signInWithGoogle();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AppUser?>(
  AuthViewModel.new,
);

final isSignedInProvider = Provider<bool>(
  (ref) => ref.watch(authViewModelProvider) != null,
);
