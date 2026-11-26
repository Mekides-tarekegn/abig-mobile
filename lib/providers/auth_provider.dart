import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../services/api_service.dart';

// Reuse your existing ApiService.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ApiService());
});

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<UserModel?> {
  late final AuthRepository repository;

  @override
  Future<UserModel?> build() async {
    repository = ref.read(authRepositoryProvider);

    try {
      if (await repository.isLoggedIn()) {
        return await repository.getMe();
      }

      return null;
    } catch (e) {
      await repository.logout();
      return null;
    }
  }

  Future<bool> login({
    required String companyCode,
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      final loggedInUser = await repository.login(
        companyCode: companyCode,
        username: username,
        password: password,
      );

      state = AsyncData(loggedInUser);
      return true;
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
      return false;
    }
  }

  Future<void> checkLogin() async {
    state = const AsyncLoading();

    try {
      if (await repository.isLoggedIn()) {
        final loggedInUser = await repository.getMe();
        state = AsyncData(loggedInUser);
      } else {
        state = const AsyncData(null);
      }
    } catch (e, stackTrace) {
      await repository.logout();
      state = AsyncError(e, stackTrace);
    }
  }

  Future<void> logout() async {
    await repository.logout();
    state = const AsyncData(null);
  }
}
