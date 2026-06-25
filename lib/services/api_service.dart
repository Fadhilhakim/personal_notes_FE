import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<http.Response> get(String endpoint) async =>
      http.get(Uri.parse('$baseUrl$endpoint'), headers: await _headers());

  static Future<http.Response> post(String endpoint, Map<String, dynamic> body,
          {bool auth = true}) async =>
      http.post(Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(auth: auth), body: jsonEncode(body));

  static Future<http.Response> put(
          String endpoint, Map<String, dynamic> body) async =>
      http.put(Uri.parse('$baseUrl$endpoint'),
          headers: await _headers(), body: jsonEncode(body));

  static Future<http.Response> delete(String endpoint) async =>
      http.delete(Uri.parse('$baseUrl$endpoint'), headers: await _headers());
}