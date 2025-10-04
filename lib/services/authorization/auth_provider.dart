import 'package:flutter/material.dart';
import '../../models/user.dart';
import 'auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String? _token;
  bool _isLoading = true;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    final session = await _authService.loadSession();
    if (session != null) {
      _user = session['user'];
      _token = session['token'];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String contact, String password, String role) async {
    final result = await _authService.login(
        contact: contact, password: password, role: role);
    _user = result['user'];
    _token = result['token'];
    notifyListeners();
  }

  Future<void> signup(Map<String, dynamic> userData) async {
    await _authService.signup(userData);
    await login(userData['contact'], userData['password'], 'patient');
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _token = null;
    notifyListeners();
  }
}
