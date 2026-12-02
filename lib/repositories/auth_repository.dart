import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthRepository {
  final ApiService api;

  AuthRepository(this.api);

  Future<UserModel> login({
    required String companyCode,
    required String username,
    required String password,
  }) async {
    final response = await api.post(
      AppConfig.login,
      data: {
        'company_code': companyCode,
        'username': username,
        'password': password,
      },
    );

    if (response is! Map) {
      throw Exception('Invalid login response');
    }

    final data = Map<String, dynamic>.from(response);
    final token = data['access_token'] ?? data['token'];

    if (token == null) {
      throw Exception('Login response does not contain a token');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token.toString());

    final userJson = data['user'];

    if (userJson is Map) {
      final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));

      await saveUserLocally(user);
      return user;
    }

    return getMe();
  }

  Future<UserModel> getMe() async {
    final response = await api.get(AppConfig.me);

    if (response is! Map) {
      throw Exception('Invalid user profile response');
    }

    final data = Map<String, dynamic>.from(response);

    final user = UserModel.fromJson(data);

    await saveUserLocally(user);

    return user;
  }

  Future<void> saveUserLocally(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('cached_user', jsonEncode(user.toJson()));
  }

  Future<UserModel?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedUser = prefs.getString('cached_user');

    if (cachedUser == null) return null;

    try {
      final decoded = jsonDecode(cachedUser);

      if (decoded is! Map) return null;

      return UserModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await api.post(
      AppConfig.changePassword,
      data: {'current_password': currentPassword, 'new_password': newPassword},
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('cached_user');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }
}
