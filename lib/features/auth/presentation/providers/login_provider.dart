import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/login_response_model.dart';
import 'auth_provider.dart';
import 'user_provider.dart';
import 'session_provider.dart';

final loginProvider = StateNotifierProvider<LoginNotifier, AsyncValue<void>>((ref) {
  return LoginNotifier(ref, ref.watch(authRepositoryProvider));
});

class LoginNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final AuthRepository _repository;

  LoginNotifier(this._ref, this._repository) : super(const AsyncValue.data(null));

  Future<void> login({
    required String email,
    required String password,
    required String deviceInfo,
  }) async {
    // මෙතන අනිවාර්යයෙන්ම "state =" විතරක් තියෙන්න ඕනේ.
    state = const AsyncValue.loading();
    try {
      final LoginResponseModel response = await _repository.login(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
      );

      _ref.read(userProvider.notifier).setUser(response.user);
      _ref.read(sessionProvider.notifier).setSession(response.session);
      _ref.read(authStateProvider.notifier).setAuthenticated(true);

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}