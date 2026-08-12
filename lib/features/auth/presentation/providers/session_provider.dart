import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
// 100% Safe Relative Imports
import '../../data/models/session_model.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_provider.dart';

final sessionProvider = StateNotifierProvider<SessionNotifier, AsyncValue<SessionModel?>>((ref) {
  return SessionNotifier(ref, ref.watch(authRepositoryProvider));
});

class SessionNotifier extends StateNotifier<AsyncValue<SessionModel?>> {
  final Ref _ref;
  final AuthRepository _repository;

  SessionNotifier(this._ref, this._repository) : super(const AsyncValue.data(null));

  void setSession(SessionModel? session) {
    state = AsyncValue.data(session);
  }

  Future<void> validateCurrentSession(String sessionId) async {
    try {
      final session = await _repository.validateSession(sessionId: sessionId);
      state = AsyncValue.data(session);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      _ref.read(authStateProvider.notifier).autoLogout('Session Expired or Invalidated');
    }
  }
}