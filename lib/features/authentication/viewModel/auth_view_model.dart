
import 'package:material_ui/material_ui.dart';

import '../models/auth_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);
  final AuthRepository _repository;
  AuthResult? _session;
  bool _isLoading = false;
  bool _isInitialised = false;
  String? _errorMessage;
  AuthUser? get user => _session?.user;
  String? get token => _session?.token;
  bool get isAuthenticated => _session != null;
  bool get isLoading => _isLoading;
  bool get isInitialised => _isInitialised;
  String? get errorMessage => _errorMessage;
  Future<void> restoreSession() async {
    if (_isInitialised || _isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await _repository.restoreSession();
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      _session = null;
    } finally {
      _isLoading = false;
      _isInitialised = true;
      notifyListeners();
    }
  }
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await _repository.register(
        name: name,
        email: email,
        password: password,
      );

      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _session = await _repository.login(
        email: email,
        password: password,
      );

      return true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.logout();
      _session = null;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

