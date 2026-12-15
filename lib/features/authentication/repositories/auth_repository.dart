
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_user.dart';
import '../services/auth_api_service.dart';

class AuthRepository {
  AuthRepository({
    AuthApiService? apiService,
    FlutterSecureStorage? secureStorage,
  }) : _apiService = apiService ?? AuthApiService(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final AuthApiService _apiService;
  final FlutterSecureStorage _secureStorage;
  static const String _tokenKey = 'pulsefit_auth_token';
  static const String _userIdKey = 'pulsefit_user_id';
  static const String _userNameKey = 'pulsefit_user_name';
  static const String _userEmailKey = 'pulsefit_user_email';
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _apiService.register(
      name: name,
      email: email,
      password: password,
    );
    await _saveSession(result);
    return result;
  }
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final result = await _apiService.login(
      email: email,
      password: password,
    );
    await _saveSession(result);
    return result;
  }
  Future<void> _saveSession(AuthResult result) async {
    await _secureStorage.write(
      key: _tokenKey,
      value: result.token,
    );

    await _secureStorage.write(
      key: _userIdKey,
      value: result.user.id,
    );

    await _secureStorage.write(
      key: _userNameKey,
      value: result.user.name,
    );

    await _secureStorage.write(
      key: _userEmailKey,
      value: result.user.email,
    );
  }
  Future<AuthResult?> restoreSession() async {
    final token = await _secureStorage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      return null;
    }

    final userId = await _secureStorage.read(key: _userIdKey);
    final userName = await _secureStorage.read(key: _userNameKey);
    final userEmail = await _secureStorage.read(key: _userEmailKey);
    if (userId == null || userName == null || userEmail == null) {
      return null;
    }

    final cachedUser = AuthUser(
      id: userId,
      name: userName,
      email: userEmail,
    );

    final cachedSession = AuthResult(
      token: token,
      user: cachedUser,
    );

    try {
      final currentUser = await _apiService.getCurrentUser(token);

      final updatedSession = AuthResult(
        token: token,
        user: currentUser,
      );

      await _saveSession(updatedSession);

      return updatedSession;
    } on AuthApiException catch (error) {
      if (error.statusCode == 401) {
        await logout();
        return null;
      }

      rethrow;
    } catch (error) {
      if (_isConnectionError(error)) {
        return cachedSession;
      }

      rethrow;
    }
  }

  Future<String?> getToken() async {
    return _secureStorage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _userNameKey);
    await _secureStorage.delete(key: _userEmailKey);
  }
  bool _isConnectionError(Object error) {
    final message = error.toString().toLowerCase();

    return message.contains('cannot connect to the server') ||
        message.contains('request timed out') ||
        message.contains('timed out') ||
        message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('connection refused') ||
        message.contains('connection reset') ||
        message.contains('network is unreachable') ||
        message.contains('unable to communicate with the server');
  }
}
