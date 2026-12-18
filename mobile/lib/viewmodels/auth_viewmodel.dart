import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/user.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _sessionExpired = false;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get sessionExpired => _sessionExpired;

  Future<void> restoreSession() async {
    _user = await _repository.restoreSession();
    _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) =>
      _run(() => _repository.login(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _repository.register(name, email, password));

  Future<void> logout({bool sessionExpired = false}) async {
    if (_status == AuthStatus.unauthenticated) return;
    await _repository.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _sessionExpired = sessionExpired;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<User> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    _sessionExpired = false;
    notifyListeners();
    try {
      _user = await action();
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
