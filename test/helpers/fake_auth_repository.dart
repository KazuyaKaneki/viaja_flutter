import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';

class FakeAuthRepository extends AuthRepository {
  /// The only code the fake server accepts.
  static const String validOtp = '123456';

  final AuthFailure? loginFailure;
  final AuthFailure? registerFailure;

  /// Emails whose login answers "verify your email first".
  final Set<String> unverifiedEmails;

  /// Register returns a token at once, like a server with
  /// AUTH_REQUIRE_EMAIL_VERIFICATION=false.
  final bool verificationOff;
  int logoutCalls = 0;
  final List<String> resentOtps = [];
  String? resetPasswordTo;

  FakeAuthRepository({
    this.loginFailure,
    this.registerFailure,
    this.unverifiedEmails = const {},
    this.verificationOff = false,
  }) : super(ApiClient(baseUrl: 'http://fake.local'));

  static AuthResult resultFor(String email, {String name = ''}) {
    return AuthResult(
      accessToken: 'token-$email',
      userId: '42',
      name: name,
      email: email,
      role: 'user',
    );
  }

  static AuthResult pendingFor(String email, {String name = ''}) {
    return AuthResult(
      accessToken: '',
      userId: '42',
      name: name,
      email: email,
      role: 'user',
      requiresVerification: true,
    );
  }

  static const AuthFailure _invalidOtp = AuthFailure(
    AuthFailureKind.validation,
    'Kode OTP salah atau sudah kedaluwarsa.',
  );

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final failure = loginFailure;
    if (failure != null) throw failure;
    final trimmed = email.trim();
    if (unverifiedEmails.contains(trimmed)) return pendingFor(trimmed);
    return resultFor(trimmed);
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final failure = registerFailure;
    if (failure != null) throw failure;
    if (verificationOff) return resultFor(email.trim(), name: name.trim());
    return pendingFor(email.trim(), name: name.trim());
  }

  @override
  Future<AuthResult> verifyOtp({
    required String email,
    required String otp,
  }) async {
    if (otp != validOtp) throw _invalidOtp;
    return resultFor(email.trim());
  }

  @override
  Future<void> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    if (otp != validOtp) throw _invalidOtp;
  }

  @override
  Future<void> resendOtp({
    required String email,
    required String purpose,
  }) async {
    resentOtps.add('$purpose:$email');
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (otp != validOtp) throw _invalidOtp;
    resetPasswordTo = password;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
  }
}
