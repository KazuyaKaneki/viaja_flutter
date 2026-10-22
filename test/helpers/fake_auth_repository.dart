import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';

class FakeAuthRepository extends AuthRepository {
  final AuthFailure? loginFailure;
  final AuthFailure? registerFailure;
  int logoutCalls = 0;

  FakeAuthRepository({this.loginFailure, this.registerFailure})
    : super(ApiClient(baseUrl: 'http://fake.local'));

  static AuthResult resultFor(String email, {String name = ''}) {
    return AuthResult(
      accessToken: 'token-$email',
      userId: '42',
      name: name,
      email: email,
      role: 'user',
    );
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final failure = loginFailure;
    if (failure != null) throw failure;
    return resultFor(email.trim());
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
    return resultFor(email.trim(), name: name.trim());
  }

  @override
  Future<void> verifyOtp({required String email, required String otp}) async {}

  @override
  Future<void> logout() async {
    logoutCalls++;
  }
}
