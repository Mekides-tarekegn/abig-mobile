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
      return UserModel.fromJson(Map<String, dynamic>.from(userJson));
    }

    return await getMe();
  }

  Future<UserModel> getMe() async {
    final response = await api.get(AppConfig.me);

    final data = response is Map && response['user'] is Map
        ? Map<String, dynamic>.from(response['user'])
        : Map<String, dynamic>.from(response);

    return UserModel.fromJson(data);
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
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }
}
