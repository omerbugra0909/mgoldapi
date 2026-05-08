class LoginRequest {
  const LoginRequest({required this.username, required this.password});

  final String username;
  final String password;

  Map<String, dynamic> toJson() => {'username': username, 'password': password};
}

class RegisterRequest {
  const RegisterRequest({
    required this.username,
    required this.fullName,
    required this.password,
    required this.role,
  });

  final String username;
  final String fullName;
  final String password;
  final String role;

  Map<String, dynamic> toJson() => {
    'username': username,
    'fullName': fullName,
    'password': password,
    'role': role,
  };
}

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.username,
    required this.fullName,
    required this.role,
    required this.token,
    required this.expiresAtUtc,
  });

  final int userId;
  final String username;
  final String fullName;
  final String role;
  final String token;
  final DateTime expiresAtUtc;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final user = _asMap(
      json['user'] ?? json['User'] ?? json['account'] ?? json['Account'],
    );

    return AuthSession(
      userId: _asInt(
        json['userId'] ?? json['UserId'] ?? user?['userId'] ?? user?['UserId'],
      ),
      username: _asString(
        json['username'] ??
            json['Username'] ??
            user?['username'] ??
            user?['Username'],
      ),
      fullName: _asString(
        json['fullName'] ??
            json['FullName'] ??
            user?['fullName'] ??
            user?['FullName'] ??
            json['name'] ??
            json['Name'],
      ),
      role: _asString(
        json['role'] ?? json['Role'] ?? user?['role'] ?? user?['Role'],
      ),
      token: _asString(
        json['token'] ??
            json['Token'] ??
            json['accessToken'] ??
            json['AccessToken'] ??
            json['jwt'] ??
            json['Jwt'],
      ),
      expiresAtUtc: _parseDate(
        json['expiresAtUtc'] ??
            json['ExpiresAtUtc'] ??
            json['expiresAt'] ??
            json['ExpiresAt'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'username': username,
    'fullName': fullName,
    'role': role,
    'token': token,
    'expiresAtUtc': expiresAtUtc.toIso8601String(),
  };
}

class UserInfo {
  const UserInfo({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  final int id;
  final String username;
  final String fullName;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      username:
          json['username'] as String? ?? json['Username'] as String? ?? '',
      fullName:
          json['fullName'] as String? ?? json['FullName'] as String? ?? '',
      role: json['role'] as String? ?? json['Role'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? json['IsActive'] as bool? ?? false,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ??
            json['CreatedAt'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      lastLoginAt: _parseNullableDate(
        json['lastLoginAt'] ?? json['LastLoginAt'],
      ),
    );
  }
}

class AuthBootstrapStatus {
  const AuthBootstrapStatus({
    required this.hasUsers,
    required this.requiresSetup,
  });

  final bool hasUsers;
  final bool requiresSetup;

  factory AuthBootstrapStatus.fromJson(Map<String, dynamic> json) {
    return AuthBootstrapStatus(
      hasUsers:
          json['hasUsers'] as bool? ?? json['HasUsers'] as bool? ?? false,
      requiresSetup:
          json['requiresSetup'] as bool? ??
          json['RequiresSetup'] as bool? ??
          false,
    );
  }
}

DateTime? _parseNullableDate(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }

  return DateTime.tryParse(value);
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  return null;
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String _asString(Object? value) => value?.toString() ?? '';

DateTime _parseDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }

  return DateTime.now().toUtc();
}
