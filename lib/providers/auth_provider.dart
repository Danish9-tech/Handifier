import 'package:flutter/material.dart';

import 'package:handifier/models/user_model.dart';
import 'package:handifier/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  bool _isLoading = true;
  bool _isAuthenticated = false;
  UserModel? _user;
  String? _token;
  String? _error;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _checkAuthStatus();
  }

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  UserModel? get user => _user;
  String? get token => _token;
  String? get error => _error;

  Future<void> _checkAuthStatus() async {
    try {
      final session = await _authService.readSession();
      if (session != null) {
        _token = session.token;
        _user = session.user;
        _isAuthenticated = true;
      }
    } catch (_) {
      _error = 'Failed to restore your session.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password, bool rememberMe) async {
    return _runAuth(() async {
      final result = await _authService.login(email, password);
      if (!result.success || result.user == null || result.token == null) {
        _error = result.error ?? 'Login failed.';
        return false;
      }
      _setSession(result.user!, result.token!);
      return true;
    });
  }

  Future<bool> register(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    return _runAuth(() async {
      final result = await _authService.register(
        firstName,
        lastName,
        email,
        password,
      );
      if (!result.success || result.user == null || result.token == null) {
        _error = result.error ?? 'Registration failed.';
        return false;
      }
      _setSession(result.user!, result.token!);
      return true;
    });
  }

  Future<bool> forgotPassword(String email) async {
    return _runAuth(() async {
      final result = await _authService.forgotPassword(email);
      if (!result.success) {
        _error = result.error ?? 'Password reset request failed.';
        return false;
      }
      return true;
    });
  }

  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.clearSession();
      _token = null;
      _user = null;
      _isAuthenticated = false;
    } catch (_) {
      _error = 'Failed to log out securely.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    final token = _token;
    if (token == null || token.isEmpty) {
      _error = 'Your session has expired. Please sign in again.';
      notifyListeners();
      return false;
    }

    return _runAuth(() async {
      final result = await _authService.updateProfile(updatedUser, token);
      if (!result.success || result.user == null) {
        _error = result.error ?? 'Failed to update profile.';
        return false;
      }
      _user = result.user;
      return true;
    });
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void _setSession(UserModel user, String token) {
    _user = user;
    _token = token;
    _isAuthenticated = true;
  }

  Future<bool> _runAuth(Future<bool> Function() operation) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      return await operation();
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
