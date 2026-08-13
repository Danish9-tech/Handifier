import 'package:flutter/material.dart';
import 'package:handifier/models/user_model.dart';
import 'package:handifier/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool _isAuthenticated = false;
  UserModel? _user;
  String? _token;
  String? _error;
  
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  UserModel? get user => _user;
  String? get token => _token;
  String? get error => _error;
  
  AuthProvider() {
    _checkAuthStatus();
  }
  
  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token != null) {
        final userData = prefs.getString('auth_user');
        if (userData != null) {
          _token = token;
          _user = UserModel.fromJson(userData);
          _isAuthenticated = true;
        }
      }
    } catch (e) {
      _error = 'Failed to check authentication status';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> login(String email, String password, bool rememberMe) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final result = await _authService.login(email, password);
      
      if (result.success) {
        _token = result.token;
        _user = result.user;
        _isAuthenticated = true;
        
        if (rememberMe) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', result.token!);
          await prefs.setString('auth_user', result.user!.toJson());
        }
        
        notifyListeners();
        return true;
      } else {
        _error = result.error ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> register(String firstName, String lastName, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final result = await _authService.register(firstName, lastName, email, password);
      
      if (result.success) {
        _token = result.token;
        _user = result.user;
        _isAuthenticated = true;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', result.token!);
        await prefs.setString('auth_user', result.user!.toJson());
        
        notifyListeners();
        return true;
      } else {
        _error = result.error ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final result = await _authService.forgotPassword(email);
      
      if (result.success) {
        notifyListeners();
        return true;
      } else {
        _error = result.error ?? 'Password reset request failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('auth_user');
      
      _token = null;
      _user = null;
      _isAuthenticated = false;
    } catch (e) {
      _error = 'Failed to logout';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> updateProfile(UserModel updatedUser) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final result = await _authService.updateProfile(updatedUser, _token!);
      
      if (result.success) {
        _user = updatedUser;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_user', updatedUser.toJson());
      } else {
        _error = result.error ?? 'Failed to update profile';
      }
    } catch (e) {
      _error = 'An unexpected error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

