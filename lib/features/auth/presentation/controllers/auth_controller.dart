// lib/features/auth/presentation/controllers/auth_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<firebase_auth.User?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

final authControllerProvider = NotifierProvider<AuthController, bool>(() {
  return AuthController();
});

class AuthController extends Notifier<bool> {
  @override
  bool build() {
    return false; // initial loading state = false
  }

  Future<bool> login(String email, String password, Function(String) onError) async {
    state = true; // loading start
    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.loginWithEmail(email, password);
      state = false;
      return true;
    } catch (e) {
      state = false;
      onError(e.toString());
      return false;
    }
  }

  Future<bool> resetPassword(String email, Function(String) onSuccess, Function(String) onError) async {
    state = true;
    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.sendPasswordResetEmail(email);
      state = false;
      onSuccess('Password reset email sent successfully!');
      return true;
    } catch (e) {
      state = false;
      onError(e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.logout();
  }
}