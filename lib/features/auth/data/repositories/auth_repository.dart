import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';

class AuthRepository {
  static const String deviceName = 'viaja-mobile';
  static const String otpPurposeRegister = 'register';
  static const String otpPurposeReset = 'reset';

  final ApiClient _client;

  AuthRepository(this._client);

  Future<AuthResult> login({required String email, required String password}) {
    return _authRequest(ApiConstants.authLogin, {
      'email': email.trim(),
      'password': password,
      'device_name': deviceName,
    });
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authRequest(ApiConstants.authRegister, {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': deviceName,
    });
  }

  /// Confirms the account email; the server answers with the login token.
  Future<AuthResult> verifyOtp({required String email, required String otp}) {
    return _authRequest(ApiConstants.authVerifyOtp, {
      'email': email.trim(),
      'otp': otp,
      'purpose': otpPurposeRegister,
      'device_name': deviceName,
    });
  }

  /// Checks a password reset code without using it up.
  Future<void> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    await _guard(
      () => _client.post(
        ApiConstants.authVerifyOtp,
        body: {'email': email.trim(), 'otp': otp, 'purpose': otpPurposeReset},
      ),
    );
  }

  /// [purpose] is [otpPurposeRegister] or [otpPurposeReset].
  Future<void> resendOtp({
    required String email,
    required String purpose,
  }) async {
    await _guard(
      () => _client.post(
        ApiConstants.authResendOtp,
        body: {'email': email.trim(), 'purpose': purpose},
      ),
    );
  }

  Future<void> requestPasswordReset({required String email}) async {
    await _guard(
      () => _client.post(
        ApiConstants.authForgotPassword,
        body: {'email': email.trim()},
      ),
    );
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _guard(
      () => _client.post(
        ApiConstants.authResetPassword,
        body: {
          'email': email.trim(),
          'otp': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      ),
    );
  }

  Future<void> logout() async {
    try {
      await _client.post(ApiConstants.authLogout);
    } catch (_) {
      return;
    }
  }

  Future<AuthResult> _authRequest(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _guard(() => _client.post(path, body: body));
    if (response is! Map<String, dynamic>) {
      throw const AuthFailure(
        AuthFailureKind.server,
        'Respons server tidak dikenali',
      );
    }
    final result = AuthResult.fromJson(response);
    if (result.accessToken.isEmpty && !result.requiresVerification) {
      throw const AuthFailure(
        AuthFailureKind.server,
        'Server tidak mengirim token login',
      );
    }
    return result;
  }

  Future<dynamic> _guard(Future<dynamic> Function() request) async {
    try {
      return await request();
    } on ApiException catch (e) {
      throw _mapApiException(e);
    } on SocketException {
      throw const AuthFailure(
        AuthFailureKind.network,
        'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException {
      throw const AuthFailure(
        AuthFailureKind.network,
        'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  static AuthFailure _mapApiException(ApiException e) {
    final message = e.message.toLowerCase();
    if (e.statusCode == 401) {
      return const AuthFailure(
        AuthFailureKind.invalidCredentials,
        'Email atau kata sandi salah',
      );
    }
    if (e.statusCode == 403) {
      if (message.contains('admin') || message.contains('portal web')) {
        return const AuthFailure(
          AuthFailureKind.adminPortalOnly,
          'Akun admin hanya dapat masuk melalui portal web.',
        );
      }
      return const AuthFailure(
        AuthFailureKind.banned,
        'Akun ini sedang diblokir',
      );
    }
    if (e.statusCode == 422 &&
        message.contains('email has already been taken')) {
      return const AuthFailure(
        AuthFailureKind.emailTaken,
        'Email sudah terdaftar. Silakan masuk.',
      );
    }
    if (e.statusCode == 422) {
      return AuthFailure(AuthFailureKind.validation, e.message);
    }
    if (e.statusCode == 408) {
      return AuthFailure(AuthFailureKind.network, e.message);
    }
    if (e.statusCode == 429) {
      return const AuthFailure(
        AuthFailureKind.server,
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      );
    }
    if (e.statusCode == 503) {
      return const AuthFailure(
        AuthFailureKind.server,
        'Email kode OTP gagal dikirim. Coba lagi nanti.',
      );
    }
    return const AuthFailure(
      AuthFailureKind.server,
      'Server sedang bermasalah. Coba lagi nanti.',
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});
