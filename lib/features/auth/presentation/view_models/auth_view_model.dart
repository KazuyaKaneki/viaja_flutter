import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isLoading;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final bool isAgreeTerms;
  final int forgotPasswordStep;
  final String passwordStrength;
  final String? errorMessage;

  const AuthState({
    this.isLoading = false,
    this.isPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
    this.isAgreeTerms = false,
    this.forgotPasswordStep = 0,
    this.passwordStrength = 'Lemah',
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isPasswordVisible,
    bool? isConfirmPasswordVisible,
    bool? isAgreeTerms,
    int? forgotPasswordStep,
    String? passwordStrength,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isConfirmPasswordVisible: isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
      isAgreeTerms: isAgreeTerms ?? this.isAgreeTerms,
      forgotPasswordStep: forgotPasswordStep ?? this.forgotPasswordStep,
      passwordStrength: passwordStrength ?? this.passwordStrength,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(isConfirmPasswordVisible: !state.isConfirmPasswordVisible);
  }

  void toggleAgreeTerms() {
    state = state.copyWith(isAgreeTerms: !state.isAgreeTerms);
  }

  void setForgotPasswordStep(int step) {
    state = state.copyWith(forgotPasswordStep: step);
  }

  void updatePasswordStrength(String password) {
    String strength = 'Lemah';
    if (password.length >= 8 && RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[0-9]').hasMatch(password)) {
      strength = 'Kuat';
    } else if (password.length >= 6) {
      strength = 'Sedang';
    }
    state = state.copyWith(passwordStrength: strength);
  }

  Future<bool> simulateLogin(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(isLoading: false);
    return true;
  }

  Future<bool> simulateRegister({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(isLoading: false);
    return true;
  }

  Future<bool> simulateVerifyOtp(String otp) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(isLoading: false);
    return true;
  }

  Future<bool> simulateResetPassword(String newPassword) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(isLoading: false);
    return true;
  }
}

final authViewModelProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
