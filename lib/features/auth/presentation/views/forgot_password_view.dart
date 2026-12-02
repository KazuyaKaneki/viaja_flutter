import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:viaja_app/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';

class ForgotPasswordView extends ConsumerStatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  final TextEditingController _emailController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(
    AuthNotifier.resetOtpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    AuthNotifier.resetOtpLength,
    (_) => FocusNode(),
  );
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  int _resendCountdown = 0;
  Timer? _resendTimer;

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendCountdown = 59);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
      } else if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleStep1Submit() async {
    FocusScope.of(context).unfocus();
    for (final c in _otpControllers) {
      c.clear();
    }
    final sent = await ref
        .read(authViewModelProvider.notifier)
        .requestPasswordReset(_emailController.text);
    if (sent && mounted) {
      _startResendTimer();
    }
  }

  void _handleStep2Submit() {
    FocusScope.of(context).unfocus();
    final otp = _otpControllers.map((c) => c.text).join();
    ref.read(authViewModelProvider.notifier).verifyResetOtp(otp);
  }

  void _handleResendResetOtp() async {
    final sent = await ref
        .read(authViewModelProvider.notifier)
        .resendResetOtp();
    if (!sent || !mounted) return;
    _startResendTimer();
    for (final c in _otpControllers) {
      c.clear();
    }
    SuccessDialog.show(
      context: context,
      title: 'Berhasil',
      message: 'Kode baru telah dikirim ke email anda!',
      buttonText: 'Lanjutkan',
      onContinue: () {},
    );
  }

  void _handleStep3Submit() async {
    FocusScope.of(context).unfocus();
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final success = await authNotifier.resetPassword(
      _newPasswordController.text,
      _confirmPasswordController.text,
    );

    if (success && mounted) {
      SuccessDialog.show(
        context: context,
        title: 'Berhasil',
        message: 'Password berhasil di ubah!\nSilahkan login kembali',
        buttonText: 'Lanjutkan',
        onContinue: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  void _handleBack() {
    final authNotifier = ref.read(authViewModelProvider.notifier);
    if (ref.read(authViewModelProvider).forgotPasswordStep > 0) {
      authNotifier.previousForgotPasswordStep();
    } else {
      authNotifier.resetForm();
      Navigator.of(context).maybePop();
    }
  }

  void _backToLogin() {
    ref.read(authViewModelProvider.notifier).resetForm();
    Navigator.of(context).pop();
  }

  Widget _buildStep1(AuthState authState, AuthNotifier authNotifier) {
    return Column(
      key: const ValueKey('forgot-step-1'),
      children: [
        Text(
          'Reset Sandi',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukan email anda untuk intruksi pemulihan akun.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 24),
        CustomTextField(
          label: 'Email',
          hintText: 'nama@email.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          errorText: authState.errorFor(AuthField.resetEmail),
          onChanged: (_) => authNotifier.clearFieldError(AuthField.resetEmail),
          prefixIcon: const Icon(
            Icons.mail_outline,
            size: 20,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButton(
          label: 'Kirim Instruksi',
          onPressed: _handleStep1Submit,
          isLoading: authState.isLoading,
        ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildStep2(AuthState authState, AuthNotifier authNotifier) {
    final otpError = authState.errorFor(AuthField.resetOtp);
    final otpLength = AuthNotifier.resetOtpLength;
    return Column(
      key: const ValueKey('forgot-step-2'),
      children: [
        Text(
          'Verifikasi',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan $otpLength digit kode yang kami kirimkan ke email anda.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 28),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Row(
            children: List.generate(otpLength, (index) {
              return Expanded(
                child: Container(
                  height: 56,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: otpError != null
                          ? AppColors.badgeRed
                          : AppColors.inputBorder,
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowLight,
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Focus(
                      skipTraversal: true,
                      onKeyEvent: (_, event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.backspace &&
                            _otpControllers[index].text.isEmpty &&
                            index > 0) {
                          _otpControllers[index - 1].clear();
                          _otpFocusNodes[index - 1].requestFocus();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                      child: TextField(
                        controller: _otpControllers[index],
                        focusNode: _otpFocusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          authNotifier.clearFieldError(AuthField.resetOtp);
                          if (val.length > 1) {
                            if (index == otpLength - 1) {
                              _otpControllers[index].text = val.substring(
                                val.length - 1,
                              );
                              _otpControllers[index].selection =
                                  const TextSelection.collapsed(offset: 1);
                              return;
                            }
                            var target = index;
                            for (final digit in val.split('')) {
                              if (target >= otpLength) break;
                              _otpControllers[target].text = digit;
                              target++;
                            }
                            _otpFocusNodes[target >= otpLength
                                    ? otpLength - 1
                                    : target]
                                .requestFocus();
                            return;
                          }
                          if (val.isNotEmpty && index < otpLength - 1) {
                            _otpFocusNodes[index + 1].requestFocus();
                          } else if (val.isEmpty && index > 0) {
                            _otpFocusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (otpError != null) ...[
          const SizedBox(height: 10),
          Text(
            otpError,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.badgeRed,
            ),
          ),
        ],
        const SizedBox(height: 28),
        _buildActionButton(
          label: 'Verifikasi',
          onPressed: _handleStep2Submit,
          isLoading: authState.isLoading,
        ),
        const SizedBox(height: 20),
        if (_resendCountdown > 0)
          Text(
            'Kirim ulang kode dalam 00:${_resendCountdown.toString().padLeft(2, '0')}',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: AppColors.textMuted,
            ),
          )
        else
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: authState.isLoading ? null : _handleResendResetOtp,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'Kirim Ulang Kode',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ),
          ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildStep3(AuthState authState, AuthNotifier authNotifier) {
    return Column(
      key: const ValueKey('forgot-step-3'),
      children: [
        Text(
          'Password Baru',
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: AppColors.titleBlue,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan password baru\nuntuk akun anda',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Kata Sandi Baru',
          hintText: 'Minimal 8 karakter',
          controller: _newPasswordController,
          obscureText: !authState.isPasswordVisible,
          errorText: authState.errorFor(AuthField.resetPassword),
          prefixIcon: const Icon(
            Icons.lock_outline,
            size: 20,
            color: AppColors.textMuted,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              authState.isPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: authNotifier.togglePasswordVisibility,
          ),
          onChanged: (val) {
            authNotifier.clearFieldError(AuthField.resetPassword);
            authNotifier.updatePasswordStrength(val);
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kekuatan Sandi',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.black.withValues(alpha: 0.55),
              ),
            ),
            Text(
              authState.passwordStrength,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: authState.passwordStrength == 'Kuat'
                    ? AppColors.successGreen
                    : (authState.passwordStrength == 'Sedang'
                          ? AppColors.streakOrange
                          : AppColors.badgeRed),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Konfirmasi Kata Sandi Baru',
          hintText: 'Ulangi kata sandi baru',
          controller: _confirmPasswordController,
          obscureText: !authState.isConfirmPasswordVisible,
          errorText: authState.errorFor(AuthField.resetConfirmPassword),
          onChanged: (_) =>
              authNotifier.clearFieldError(AuthField.resetConfirmPassword),
          prefixIcon: const Icon(
            Icons.lock_outline,
            size: 20,
            color: AppColors.textMuted,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              authState.isConfirmPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: authNotifier.toggleConfirmPasswordVisibility,
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButton(
          label: 'Simpan Kata Sandi',
          onPressed: _handleStep3Submit,
          isLoading: authState.isLoading,
        ),
        _buildDividerAndBackToLogin(),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowBrand,
            blurRadius: 13,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.transparent,
          foregroundColor: AppColors.white,
          shadowColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
      ),
    );
  }

  Widget _buildDividerAndBackToLogin() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Ingat kata sandi? ',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: AppColors.black.withValues(alpha: 0.55),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: _backToLogin,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    'Masuk',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final step = authState.forgotPasswordStep;

    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) authNotifier.previousForgotPasswordStep();
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.screenGradient),
          child: Column(
            children: [
              AuthHeaderWidget(
                title: 'Lupa Kata Sandi?',
                subtitle: 'Jangan khawatir! Kami siap bantu kembalikan akun petualangan Anda.',
                onBack: _handleBack,
              ),
              Expanded(
                child: ClippedSheetSurface(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(61),
                    topRight: Radius.circular(61),
                  ),
                  padding: const EdgeInsets.only(top: 24),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(26, 2, 26, 40),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: step == 0
                          ? _buildStep1(authState, authNotifier)
                          : (step == 1
                                ? _buildStep2(authState, authNotifier)
                                : _buildStep3(authState, authNotifier)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
