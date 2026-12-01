class AuthResult {
  final String accessToken;
  final String userId;
  final String name;
  final String email;
  final String role;

  /// True when the server sent an email OTP instead of a token (new or
  /// unverified account); the token comes from verify-otp.
  final bool requiresVerification;

  const AuthResult({
    required this.accessToken,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    this.requiresVerification = false,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final user = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return AuthResult(
      accessToken: (data['access_token'] ?? '').toString(),
      userId: (user['id'] ?? '').toString(),
      name: (user['name'] ?? '').toString(),
      email: (user['email'] ?? data['email'] ?? '').toString(),
      role: (user['role'] ?? 'user').toString(),
      requiresVerification: data['requires_verification'] == true,
    );
  }
}

enum AuthFailureKind {
  invalidCredentials,
  banned,
  adminPortalOnly,
  emailTaken,
  validation,
  network,
  server,
}

class AuthFailure implements Exception {
  final AuthFailureKind kind;
  final String message;

  const AuthFailure(this.kind, this.message);

  @override
  String toString() => 'AuthFailure($kind): $message';
}
