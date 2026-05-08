import '../../models/auth_models.dart';
import 'api_client.dart';

class AuthService {
  Future<AuthBootstrapStatus> getBootstrapStatus(ApiClient client) {
    return client.get<AuthBootstrapStatus>(
      '/api/auth/bootstrap-status',
      (json) => AuthBootstrapStatus.fromJson(json as Map<String, dynamic>),
      authorized: false,
    );
  }

  Future<AuthSession> login(ApiClient client, LoginRequest request) {
    return client.post<AuthSession>(
      '/api/auth/login',
      request.toJson(),
      (json) => AuthSession.fromJson(json as Map<String, dynamic>),
      authorized: false,
    );
  }

  Future<AuthSession> register(ApiClient client, RegisterRequest request) {
    return client.post<AuthSession>(
      '/api/auth/register',
      request.toJson(),
      (json) => AuthSession.fromJson(json as Map<String, dynamic>),
      authorized: false,
    );
  }

  Future<List<UserInfo>> getUsers(ApiClient client) {
    return client.get<List<UserInfo>>(
      '/api/auth/users',
      (json) => ((json as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(UserInfo.fromJson)
          .toList(),
    );
  }
}
