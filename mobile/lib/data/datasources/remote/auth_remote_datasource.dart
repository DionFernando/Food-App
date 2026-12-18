import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../models/user.dart';

class AuthResult {
  const AuthResult(this.token, this.user);
  final String token;
  final User user;
}

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);
  final ApiClient _api;

  Future<AuthResult> login(String email, String password) async {
    final res = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    return _parse(res);
  }

  Future<AuthResult> register(String name, String email, String password) async {
    final res = await _api.post(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    return _parse(res);
  }

  AuthResult _parse(Map<String, dynamic> res) {
    final token = res['token'];
    final user = res['user'];
    if (token is! String || user is! Map) {
      throw const ApiException(
        'Invalid response from the server',
        type: ApiErrorType.invalidResponse,
      );
    }
    return AuthResult(token, User.fromJson(Map<String, dynamic>.from(user)));
  }
}
