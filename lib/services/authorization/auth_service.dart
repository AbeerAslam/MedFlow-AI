import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/user.dart';

class AuthService {
  static const baseUrl = 'http://10.0.2.2:8005/auth';

  Future<Map<String, dynamic>> login({
    required String contact,
    required String password,
    required String role,
  }) async {
    final endpoint = role == 'admin' ? '/admin/login' : '/patient/login';
    final body = role == 'admin'
        ? {'email': contact, 'password': password}
        : {'contact': contact, 'password': password};
    print('🔍 POST to: $baseUrl$endpoint with $body');

    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Login failed');
    }

    final data = jsonDecode(response.body);

    final userResponse = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: {'Authorization': 'Bearer ${data['access_token']}'},
    );

    if (userResponse.statusCode != 200) {
      throw Exception('Failed to fetch user data');
    }

    final userData = jsonDecode(userResponse.body);

    // Save token and user locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', data['access_token']);
    await prefs.setString('auth_user', jsonEncode(userData));

    return {
      'token': data['access_token'],
      'user': User.fromJson(userData),
    };
  }

  Future<void> signup(Map<String, dynamic> userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/patient/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Signup failed');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
  }

  Future<Map<String, dynamic>?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userJson = prefs.getString('auth_user');

    if (token != null && userJson != null) {
      return {
        'token': token,
        'user': User.fromJson(jsonDecode(userJson)),
      };
    }

    return null;
  }
}
