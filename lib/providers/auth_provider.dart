import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import 'api_service_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiServiceProvider));
});

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<UserModel?> {
  late final AuthRepository repository;

  @override
  Future<UserModel?> build() async {
    repository = ref.read(authRepositoryProvider);

    if (!await repository.isLoggedIn()) {
      return null;
    }

    try {
      return await repository.getMe();
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;

      if (statusCode == 401 || statusCode == 403) {
        await repository.logout();
        return null;
      }

      return await repository.getCachedUser();
    } catch (_) {
      return await repository.getCachedUser();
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
      if (!await repository.isLoggedIn()) {
        state = const AsyncData(null);
        return;
      }

      try {
        final user = await repository.getMe();
        state = AsyncData(user);
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;

        if (statusCode == 401 || statusCode == 403) {
          await repository.logout();
          state = const AsyncData(null);
          return;
        }

        state = AsyncData(await repository.getCachedUser());
      } catch (_) {
        state = AsyncData(await repository.getCachedUser());
      }
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
    }
  }

  Future<void> logout() async {
    await repository.logout();
    state = const AsyncData(null);
  }
}
