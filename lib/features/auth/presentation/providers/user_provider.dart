import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
// 100% Safe Relative Imports
import '../../data/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_provider.dart';

final userProvider = StateNotifierProvider<UserNotifier, AsyncValue<UserModel?>>((ref) {
  return UserNotifier(ref.watch(authRepositoryProvider));
});

class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _repository;

  UserNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchCurrentUser();
  }

  Future<void> fetchCurrentUser() async {
    try {
      final user = await _repository.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void setUser(UserModel? user) {
    state = AsyncValue.data(user);
  }

  Future<void> updateUserProfile(UserModel updatedUser) async {
    state = const AsyncValue.loading();
    try {
      final newUserData = await _repository.updateUserProfile(user: updatedUser);
      state = AsyncValue.data(newUserData);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}