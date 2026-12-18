import '../../core/network/api_client.dart';
import '../datasources/local/session_storage.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._remote, this._session, this._api);

  final AuthRemoteDataSource _remote;
  final SessionStorage _session;
  final ApiClient _api;

  Future<User> login(String email, String password) async {
    final result = await _remote.login(email, password);
    await _saveSession(result);
    return result.user;
  }

  Future<User> register(String name, String email, String password) async {
    final result = await _remote.register(name, email, password);
    await _saveSession(result);
    return result.user;
  }

  Future<User?> restoreSession() async {
    final token = await _session.getToken();
    final user = await _session.getUser();
    if (token == null || user == null) return null;
    _api.setToken(token);
    return user;
  }

  Future<void> logout() async {
    await _session.clear();
    _api.setToken(null);
  }

  Future<void> _saveSession(AuthResult result) async {
    await _session.save(result.token, result.user);
    _api.setToken(result.token);
  }
}
