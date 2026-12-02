import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';

enum AuthField {
  loginEmail,
  loginPassword,
  registerName,
  registerEmail,
  registerPassword,
  registerConfirmPassword,
  registerTerms,
  verifyOtp,
  resetEmail,
  resetOtp,
  resetPassword,
  resetConfirmPassword,
}

/// Result of login or register. [needsVerification]: the server sent an
/// email OTP to [AuthState.pendingEmail] and gave no token yet. Register
/// gives [signedIn] when the server has email verification switched off.
enum AuthOutcome { signedIn, needsVerification, failed }

class AuthState {
  final bool isLoading;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final bool isAgreeTerms;
  final int forgotPasswordStep;
  final String passwordStrength;
  final String? errorMessage;
  final Map<AuthField, String> fieldErrors;
  final String? pendingFullName;
  final String? pendingEmail;
  final String? resetEmail;
  final String? resetOtp;

  const AuthState({
    this.isLoading = false,
    this.isPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
    this.isAgreeTerms = false,
    this.forgotPasswordStep = 0,
    this.passwordStrength = 'Lemah',
    this.errorMessage,
    this.fieldErrors = const {},
    this.pendingFullName,
    this.pendingEmail,
    this.resetEmail,
    this.resetOtp,
  });

  String? errorFor(AuthField field) => fieldErrors[field];

  AuthState copyWith({
    bool? isLoading,
    bool? isPasswordVisible,
    bool? isConfirmPasswordVisible,
    bool? isAgreeTerms,
    int? forgotPasswordStep,
    String? passwordStrength,
    String? errorMessage,
    Map<AuthField, String>? fieldErrors,
    String? pendingFullName,
    String? pendingEmail,
    String? resetEmail,
    String? resetOtp,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isConfirmPasswordVisible:
          isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
      isAgreeTerms: isAgreeTerms ?? this.isAgreeTerms,
      forgotPasswordStep: forgotPasswordStep ?? this.forgotPasswordStep,
      passwordStrength: passwordStrength ?? this.passwordStrength,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      pendingFullName: pendingFullName ?? this.pendingFullName,
      pendingEmail: pendingEmail ?? this.pendingEmail,
      resetEmail: resetEmail ?? this.resetEmail,
      resetOtp: resetOtp ?? this.resetOtp,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  static const int minPasswordLength = 8;
  static const int verifyOtpLength = 6;
  static const int resetOtpLength = 6;
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  AuthState build() => const AuthState();

  bool get shouldShowPermissionFlow =>
      !ref.read(sessionProvider.notifier).current.hasCompletedPermissions;

  void resetForm() {
    state = AuthState(
      pendingFullName: state.pendingFullName,
      pendingEmail: state.pendingEmail,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(
      isConfirmPasswordVisible: !state.isConfirmPasswordVisible,
    );
  }

  void toggleAgreeTerms() {
    final errors = Map<AuthField, String>.from(state.fieldErrors)
      ..remove(AuthField.registerTerms);
    state = state.copyWith(
      isAgreeTerms: !state.isAgreeTerms,
      fieldErrors: errors,
    );
  }

  void clearFieldError(AuthField field) {
    if (!state.fieldErrors.containsKey(field)) return;
    final errors = Map<AuthField, String>.from(state.fieldErrors)
      ..remove(field);
    state = state.copyWith(fieldErrors: errors);
  }

  void setForgotPasswordStep(int step) {
    state = state.copyWith(forgotPasswordStep: step, fieldErrors: const {});
  }

  void previousForgotPasswordStep() {
    if (state.forgotPasswordStep > 0) {
      setForgotPasswordStep(state.forgotPasswordStep - 1);
    }
  }

  void updatePasswordStrength(String password) {
    String strength = 'Lemah';
    if (password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password)) {
      strength = 'Kuat';
    } else if (password.length >= 6) {
      strength = 'Sedang';
    }
    state = state.copyWith(passwordStrength: strength);
  }

  String? validateEmail(String email) {
    final value = email.trim();
    if (value.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(value)) return 'Format email tidak valid';
    return null;
  }

  String? validateNewPassword(String password) {
    if (password.isEmpty) return 'Kata sandi wajib diisi';
    if (password.length < minPasswordLength) {
      return 'Kata sandi minimal $minPasswordLength karakter';
    }
    return null;
  }

  String? validateConfirmPassword(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
    if (password != confirmPassword) return 'Konfirmasi kata sandi tidak cocok';
    return null;
  }

  String? validateOtp(String otp, int length) {
    if (otp.length != length || !RegExp(r'^[0-9]+$').hasMatch(otp)) {
      return 'Masukkan $length digit kode verifikasi';
    }
    return null;
  }

  bool _applyErrors(Map<AuthField, String?> candidates) {
    final errors = <AuthField, String>{};
    candidates.forEach((field, message) {
      if (message != null) errors[field] = message;
    });
    state = state.copyWith(fieldErrors: errors);
    return errors.isEmpty;
  }

  Future<AuthOutcome> login(String email, String password) async {
    final isValid = _applyErrors({
      AuthField.loginEmail: validateEmail(email),
      AuthField.loginPassword: password.isEmpty
          ? 'Kata sandi wajib diisi'
          : null,
    });
    if (!isValid) return AuthOutcome.failed;

    state = state.copyWith(isLoading: true);
    try {
      final auth = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      if (auth.role.trim().toLowerCase() == 'admin') {
        throw const AuthFailure(
          AuthFailureKind.adminPortalOnly,
          'Akun admin hanya dapat masuk melalui portal web.',
        );
      }
      if (auth.requiresVerification) {
        state = state.copyWith(
          isLoading: false,
          pendingEmail: email.trim(),
          pendingFullName: auth.name,
        );
        return AuthOutcome.needsVerification;
      }
      await ref.read(sessionProvider.notifier).signIn(auth);
      state = state.copyWith(isLoading: false);
      return AuthOutcome.signedIn;
    } on AuthFailure catch (failure) {
      if (failure.kind == AuthFailureKind.network ||
          failure.kind == AuthFailureKind.server) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          fieldErrors: const {},
        );
      } else {
        final field =
            failure.kind == AuthFailureKind.invalidCredentials ||
                failure.kind == AuthFailureKind.banned
            ? AuthField.loginPassword
            : AuthField.loginEmail;
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          fieldErrors: {field: failure.message},
        );
      }
      return AuthOutcome.failed;
    }
  }

  Future<AuthOutcome> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final isValid = _applyErrors({
      AuthField.registerName: fullName.trim().isEmpty
          ? 'Nama lengkap wajib diisi'
          : null,
      AuthField.registerEmail: validateEmail(email),
      AuthField.registerPassword: validateNewPassword(password),
      AuthField.registerConfirmPassword: validateConfirmPassword(
        password,
        confirmPassword,
      ),
      AuthField.registerTerms: state.isAgreeTerms
          ? null
          : 'Anda harus menyetujui Syarat Layanan dan Kebijakan Privasi',
    });
    if (!isValid) return AuthOutcome.failed;

    state = state.copyWith(isLoading: true);
    try {
      final auth = await ref
          .read(authRepositoryProvider)
          .register(
            name: fullName,
            email: email,
            password: password,
            passwordConfirmation: confirmPassword,
          );
      if (!auth.requiresVerification) {
        await ref
            .read(sessionProvider.notifier)
            .signIn(auth, name: fullName.trim());
        state = const AuthState();
        return AuthOutcome.signedIn;
      }
      state = state.copyWith(
        isLoading: false,
        pendingFullName: fullName.trim(),
        pendingEmail: email.trim(),
      );
      return AuthOutcome.needsVerification;
    } on AuthFailure catch (failure) {
      if (failure.kind == AuthFailureKind.network ||
          failure.kind == AuthFailureKind.server) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          fieldErrors: const {},
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          fieldErrors: {AuthField.registerEmail: failure.message},
        );
      }
      return AuthOutcome.failed;
    }
  }

  Future<bool> verifyEmailOtp(String otp, {required String email}) async {
    final isValid = _applyErrors({
      AuthField.verifyOtp: validateOtp(otp, verifyOtpLength),
    });
    if (!isValid) return false;

    state = state.copyWith(isLoading: true);
    final AuthResult auth;
    try {
      auth = await ref
          .read(authRepositoryProvider)
          .verifyOtp(email: _verificationEmail(email), otp: otp);
      if (auth.role.trim().toLowerCase() == 'admin') {
        throw const AuthFailure(
          AuthFailureKind.adminPortalOnly,
          'Akun admin hanya dapat masuk melalui portal web.',
        );
      }
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        fieldErrors: {AuthField.verifyOtp: failure.message},
      );
      return false;
    }
    await ref
        .read(sessionProvider.notifier)
        .signIn(auth, name: state.pendingFullName);
    state = const AuthState();
    return true;
  }

  Future<bool> resendVerificationOtp({required String email}) {
    return _resendOtp(
      email: _verificationEmail(email),
      purpose: AuthRepository.otpPurposeRegister,
      errorField: AuthField.verifyOtp,
    );
  }

  String _verificationEmail(String fallback) {
    final pendingEmail = state.pendingEmail;
    return (pendingEmail != null && pendingEmail.isNotEmpty)
        ? pendingEmail
        : fallback;
  }

  Future<bool> requestPasswordReset(String email) async {
    final isValid = _applyErrors({AuthField.resetEmail: validateEmail(email)});
    if (!isValid) return false;

    state = state.copyWith(isLoading: true);
    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(email: email);
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        fieldErrors: {AuthField.resetEmail: failure.message},
      );
      return false;
    }
    state = state.copyWith(isLoading: false, resetEmail: email.trim());
    setForgotPasswordStep(1);
    return true;
  }

  Future<bool> verifyResetOtp(String otp) async {
    final isValid = _applyErrors({
      AuthField.resetOtp: validateOtp(otp, resetOtpLength),
    });
    if (!isValid) return false;

    state = state.copyWith(isLoading: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyResetOtp(email: state.resetEmail ?? '', otp: otp);
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        fieldErrors: {AuthField.resetOtp: failure.message},
      );
      return false;
    }
    state = state.copyWith(isLoading: false, resetOtp: otp);
    setForgotPasswordStep(2);
    return true;
  }

  Future<bool> resendResetOtp() {
    return _resendOtp(
      email: state.resetEmail ?? '',
      purpose: AuthRepository.otpPurposeReset,
      errorField: AuthField.resetOtp,
    );
  }

  Future<bool> resetPassword(String newPassword, String confirmPassword) async {
    final isValid = _applyErrors({
      AuthField.resetPassword: validateNewPassword(newPassword),
      AuthField.resetConfirmPassword: validateConfirmPassword(
        newPassword,
        confirmPassword,
      ),
    });
    if (!isValid) return false;

    state = state.copyWith(isLoading: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(
            email: state.resetEmail ?? '',
            otp: state.resetOtp ?? '',
            password: newPassword,
            passwordConfirmation: confirmPassword,
          );
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        fieldErrors: {AuthField.resetPassword: failure.message},
      );
      return false;
    }
    state = const AuthState();
    return true;
  }

  Future<bool> _resendOtp({
    required String email,
    required String purpose,
    required AuthField errorField,
  }) async {
    if (state.isLoading) return false;
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      fieldErrors: const {},
    );
    try {
      await ref
          .read(authRepositoryProvider)
          .resendOtp(email: email, purpose: purpose);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        fieldErrors: {errorField: failure.message},
      );
      return false;
    }
  }
}

final authViewModelProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
