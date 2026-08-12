import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zinga_products/features/auth/data/models/user_role_model.dart';
import 'user_provider.dart';

final roleProvider = Provider<AsyncValue<UserRole>>((ref) {
  final userState = ref.watch(userProvider);

  return userState.when(
    data: (user) {
      if (user != null) {
        return AsyncValue.data(user.userRole);
      }
      return const AsyncValue.data(UserRole.unknown);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});