import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthRepository {
  static const String _tokenKey = 'token';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<User> login(String email, String password) async {
    final res = await ApiService.post(
      '/login',
      {'email': email, 'password': password},
      auth: false,
    );

    if (res.statusCode != 200) {
      final decoded = jsonDecode(res.body);
      throw AuthException(decoded['message'] ?? 'Login gagal');
    }

    final decoded = jsonDecode(res.body);
    final token = decoded['token'] as String;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    return fetchProfile();
  }

  Future<User> fetchProfile() async {
    final res = await ApiService.get('/profile');
    if (res.statusCode != 200) {
      throw AuthException('Gagal memuat profil');
    }
    return User.fromJson(jsonDecode(res.body));
  }

  Future<void> logout() async {
    try {
      await ApiService.post('/logout', {});
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
