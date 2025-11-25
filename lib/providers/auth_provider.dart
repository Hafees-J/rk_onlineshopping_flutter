import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _authService.isLoggedIn;
  String? get role => _authService.role;
  String? get username => _authService.username;

  Future<void> initialize() async {
    await _authService.init();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    await _authService.login(username, password);
    notifyListeners();
  }

  Future<void> register(String username, String mobile, String password) async {
    await _authService.register(username, mobile, password);
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  AuthService get service => _authService;
}
