import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:handifier/config/app_config.dart';
import 'package:handifier/models/user_model.dart';

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? token;
  final String? error;

  const AuthResult({
    required this.success,
    this.user,
    this.token,
    this.error,
  });
}

class AuthService {
  static const _tokenKey = 'auth_access_token';
  static const _userKey = 'auth_user';
  static const _requestTimeout = Duration(seconds: 20);

  final http.Client _client;
  final FlutterSecureStorage _secureStorage;

  AuthService({
    http.Client? client,
    FlutterSecureStorage? secureStorage,
  })  : _client = client ?? http.Client(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<AuthResult> login(String email, String password) async {
    return _authenticate('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  Future<AuthResult> register(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    return _authenticate('/auth/register', {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim(),
      'password': password,
    });
  }

  Future<AuthResult> _authenticate(
    String path,
    Map<String, dynamic> payload,
  ) async {
    try {
      final data = await _post(path, payload);
      final userData = data['user'];
      final token = data['token']?.toString();

      if (userData is! Map || token == null || token.isEmpty) {
        return const AuthResult(
          success: false,
          error: 'The server returned an invalid authentication response.',
        );
      }

      final user = UserModel.fromMap(Map<String, dynamic>.from(userData));
      await saveSession(token, user);
      return AuthResult(success: true, user: user, token: token);
    } on AppConfigurationException catch (error) {
      return AuthResult(success: false, error: error.message);
    } on http.ClientException {
      return const AuthResult(
        success: false,
        error: 'The service is unavailable. Check your connection and try again.',
      );
    } on FormatException {
      return const AuthResult(
        success: false,
        error: 'The server returned an invalid response.',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        error: 'Unable to complete authentication. Please try again.',
      );
    }
  }

  Future<AuthResult> forgotPassword(String email) async {
    try {
      final data = await _post('/auth/forgot-password', {
        'email': email.trim(),
      });
      return AuthResult(
        success: data['success'] == true,
        error: data['success'] == true
            ? null
            : (data['error']?.toString() ?? 'Password reset request failed.'),
      );
    } on AppConfigurationException catch (error) {
      return AuthResult(success: false, error: error.message);
    } on http.ClientException {
      return const AuthResult(
        success: false,
        error: 'The service is unavailable. Check your connection and try again.',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        error: 'Unable to request a password reset. Please try again.',
      );
    }
  }

  Future<AuthResult> updateProfile(UserModel user, String token) async {
    try {
      final response = await _client
          .patch(
            AppConfig.endpoint('/profile'),
            headers: _headers(token),
            body: jsonEncode(user.toMap()),
          )
          .timeout(_requestTimeout);

      final data = _decode(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return AuthResult(
          success: false,
          error: data['error']?.toString() ?? 'Profile update failed.',
        );
      }

      final responseUser = data['user'];
      final updatedUser = responseUser is Map
          ? UserModel.fromMap(Map<String, dynamic>.from(responseUser))
          : user;
      await saveSession(token, updatedUser);
      return AuthResult(success: true, user: updatedUser, token: token);
    } on AppConfigurationException catch (error) {
      return AuthResult(success: false, error: error.message);
    } on http.ClientException {
      return const AuthResult(
        success: false,
        error: 'The service is unavailable. Check your connection and try again.',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        error: 'Unable to update your profile. Please try again.',
      );
    }
  }

  Future<StoredSession?> readSession() async {
    final token = await _secureStorage.read(key: _tokenKey);
    final userJson = await _secureStorage.read(key: _userKey);
    if (token == null || token.isEmpty || userJson == null) return null;

    try {
      return StoredSession(token: token, user: UserModel.fromJson(userJson));
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<void> saveSession(String token, UserModel user) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    await _secureStorage.write(key: _userKey, value: user.toJson());
  }

  Future<void> clearSession() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userKey);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client
        .post(
          AppConfig.endpoint(path),
          headers: _headers(),
          body: jsonEncode(payload),
        )
        .timeout(_requestTimeout);

    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        data['error']?.toString() ?? 'Request failed.',
      );
    }
    return data;
  }

  Map<String, String> _headers([String? token]) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw const FormatException('Expected JSON object.');
    return Map<String, dynamic>.from(decoded);
  }
}

class StoredSession {
  final String token;
  final UserModel user;

  const StoredSession({required this.token, required this.user});
}
