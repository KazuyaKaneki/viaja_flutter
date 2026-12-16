import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';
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

  void _distributeResetOtp(int startIndex, String value) {
    final digits = value.split('');
    var target = startIndex;
    for (final digit in digits) {
      if (target >= AuthNotifier.resetOtpLength) break;
      _otpControllers[target].text = digit;
      target++;
    }
    final focusIndex = target >= AuthNotifier.resetOtpLength
        ? AuthNotifier.resetOtpLength - 1
        : target;
    _otpFocusNodes[focusIndex].requestFocus();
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
      title: 'Kode Terkirim!',
      sealLabel: 'KODE PEMULIHAN BARU',
      message: 'Kode baru telah dikirim ke email anda!',
      buttonText: 'Lanjutkan',
      readinessText: null,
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
        title: 'Kata Sandi Diperbarui!',
        sealLabel: 'KEAMANAN TERJAGA',
        message: 'Password berhasil di ubah!\nSilahkan login kembali',
        buttonText: 'Kembali Masuk',
        readinessText: null,
        onContinue: () {
          AppNav.pop(context);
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
      AppNav.maybePop(context);
    }
  }

  void _backToLogin() {
    ref.read(authViewModelProvider.notifier).resetForm();
    AppNav.pop(context);
  }

  Widget _buildStep1(AuthState authState, AuthNotifier authNotifier) {
    return Column(
      key: const ValueKey('forgot-step-1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.coastalSkyLight,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.35)
                      : AppColors.coastalSkyBorder,
                ),
              ),
              child: Icon(
                Icons.key_rounded,
                size: 24,
                color: context.brandColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reset Kata Sandi',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Masukkan email akun terdaftarmu',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Email Terdaftar',
          hintText: 'nama@email.com',
          height: 46,
          borderRadius: 13,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          errorText: authState.errorFor(AuthField.resetEmail),
          onChanged: (_) => authNotifier.clearFieldError(AuthField.resetEmail),
          prefixIcon: const Icon(Icons.mail_outline_rounded),
        ),
        const SizedBox(height: 16),
        const AuthInfoCallout(
          text:
              'Kami akan mengirim 6 digit kode pemulihan yang berlaku selama 10 menit.',
        ),
        const SizedBox(height: 16),
        AuthPrimaryButton(
          label: 'Kirim Instruksi',
          trailingIcon: Icons.arrow_forward_rounded,
          height: 52,
          borderRadius: 15,
          isLoading: authState.isLoading,
          onPressed: _handleStep1Submit,
        ),
        _buildBackToLoginFooter(),
      ],
    );
  }

  Widget _buildStep2(AuthState authState, AuthNotifier authNotifier) {
    final otpError = authState.errorFor(AuthField.resetOtp);
    final emailLabel = (authState.resetEmail ?? _emailController.text).trim();
    return Column(
      key: const ValueKey('forgot-step-2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Verifikasi Kode OTP',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan ${AuthNotifier.resetOtpLength} digit kode pemulihan yang kami kirimkan ke $emailLabel.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: context.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: AuthOtpRow(
            controllers: _otpControllers,
            focusNodes: _otpFocusNodes,
            hasError: otpError != null,
            onOtpChanged: () =>
                authNotifier.clearFieldError(AuthField.resetOtp),
            onDistribute: _distributeResetOtp,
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
        const SizedBox(height: 20),
        AuthPrimaryButton(
          label: 'Verifikasi',
          trailingIcon: Icons.check_circle_outline_rounded,
          height: 52,
          borderRadius: 15,
          isLoading: authState.isLoading,
          onPressed: _handleStep2Submit,
        ),
        const SizedBox(height: 14),
        Center(
          child: _resendCountdown > 0
              ? Text(
                  'Kirim ulang kode dalam 00:${_resendCountdown.toString().padLeft(2, '0')}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                )
              : Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: authState.isLoading ? null : _handleResendResetOtp,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'Kirim Ulang Kode',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.brandColor,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        _buildBackToLoginFooter(),
      ],
    );
  }

  Widget _buildStep3(AuthState authState, AuthNotifier authNotifier) {
    return Column(
      key: const ValueKey('forgot-step-3'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Buat Kata Sandi Baru',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Gunakan kombinasi yang kuat untuk menjaga akun petualanganmu.',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: context.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Kata Sandi Baru',
          hintText: 'Minimal 8 karakter',
          height: 46,
          borderRadius: 13,
          controller: _newPasswordController,
          obscureText: !authState.isPasswordVisible,
          errorText: authState.errorFor(AuthField.resetPassword),
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            onPressed: authNotifier.togglePasswordVisibility,
            icon: Icon(
              authState.isPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 18,
              color: AppColors.streakBodyText,
            ),
          ),
          onChanged: (val) {
            authNotifier.clearFieldError(AuthField.resetPassword);
            authNotifier.updatePasswordStrength(val);
            setState(() {});
          },
        ),
        const SizedBox(height: 14),
        AuthPasswordStrengthCard(
          password: _newPasswordController.text,
          strengthLabel: authState.passwordStrength,
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Konfirmasi Kata Sandi Baru',
          hintText: 'Ulangi kata sandi baru',
          height: 46,
          borderRadius: 13,
          controller: _confirmPasswordController,
          obscureText: !authState.isConfirmPasswordVisible,
          errorText: authState.errorFor(AuthField.resetConfirmPassword),
          onChanged: (_) =>
              authNotifier.clearFieldError(AuthField.resetConfirmPassword),
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            onPressed: authNotifier.toggleConfirmPasswordVisibility,
            icon: Icon(
              authState.isConfirmPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 18,
              color: AppColors.streakBodyText,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AuthPrimaryButton(
          label: 'Simpan Kata Sandi',
          trailingIcon: Icons.check_circle_outline_rounded,
          height: 52,
          borderRadius: 15,
          isLoading: authState.isLoading,
          onPressed: _handleStep3Submit,
        ),
        _buildBackToLoginFooter(),
      ],
    );
  }

  Widget _buildBackToLoginFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(
              'Ingat kata sandi?',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: context.textSecondary,
              ),
            ),
            Material(
              color: AppColors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _backToLogin,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Text(
                    'Masuk',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final step = authState.forgotPasswordStep;

    final String headerTitle;
    final String headerSubtitle;
    if (step == 0) {
      headerTitle = 'Pulihkan Akun';
      headerSubtitle = 'Kami bantu kembalikan akses petualanganmu.';
    } else if (step == 1) {
      headerTitle = 'Verifikasi Kode';
      headerSubtitle =
          'Masukkan 6 digit kode pemulihan yang dikirim ke emailmu.';
    } else {
      headerTitle = 'Amankan Akunmu';
      headerSubtitle = 'Langkah terakhir untuk kembali menjelajah.';
    }

    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) authNotifier.previousForgotPasswordStep();
      },
      child: AuthSkyScaffold(
        children: [
          AuthHeaderWidget(
            title: headerTitle,
            subtitle: headerSubtitle,
            subtitleFontSize: 12.5,
            onBack: _handleBack,
            bottom: _ResetStepper(currentStep: step),
          ),
          AuthFloatingCard(
            margin: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            borderRadius: 26,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: step == 0
                  ? _buildStep1(authState, authNotifier)
                  : (step == 1
                        ? _buildStep2(authState, authNotifier)
                        : _buildStep3(authState, authNotifier)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetStepper extends StatelessWidget {
  final int currentStep;

  const _ResetStepper({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        final dividerMargin = compact ? 2.5 : 5.0;
        return Row(
          children: [
            _StepPill(
              number: 1,
              label: 'Email',
              currentStep: currentStep,
              compact: compact,
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: dividerMargin),
                height: 2,
                decoration: BoxDecoration(
                  color: currentStep > 0
                      ? AppColors.journeyMintLight
                      : AppColors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            _StepPill(
              number: 2,
              label: 'Kode OTP',
              currentStep: currentStep,
              compact: compact,
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: dividerMargin),
                height: 2,
                decoration: BoxDecoration(
                  color: currentStep > 1
                      ? AppColors.journeyMintLight
                      : AppColors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            _StepPill(
              number: 3,
              label: 'Sandi Baru',
              currentStep: currentStep,
              compact: compact,
            ),
          ],
        );
      },
    );
  }
}

class _StepPill extends StatelessWidget {
  final int number;
  final String label;
  final int currentStep;
  final bool compact;

  const _StepPill({
    required this.number,
    required this.label,
    required this.currentStep,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final stepIndex = number - 1;
    final isDone = currentStep > stepIndex;
    final isActive = currentStep == stepIndex;

    final Color pillBg;
    final Color badgeBg;
    final Color labelColor;
    final FontWeight weight;

    if (isDone) {
      pillBg = AppColors.statMintPastel;
      badgeBg = AppColors.successGreen;
      labelColor = AppColors.statMintText;
      weight = FontWeight.w700;
    } else if (isActive) {
      pillBg = AppColors.cardWhite;
      badgeBg = AppColors.coastalSkyDeep;
      labelColor = AppColors.coastalSkyDeep;
      weight = FontWeight.w700;
    } else {
      pillBg = AppColors.authStepInactiveBg;
      badgeBg = AppColors.white.withValues(alpha: 0.2);
      labelColor = AppColors.coastalSkyLight;
      weight = FontWeight.w500;
    }

    final badgeSize = compact ? 14.0 : 16.0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7, vertical: 4),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: isDone
                ? Icon(
                    Icons.check_rounded,
                    size: compact ? 10 : 11,
                    color: AppColors.white,
                  )
                : Text(
                    '$number',
                    style: GoogleFonts.poppins(
                      fontSize: compact ? 9 : 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
          ),
          SizedBox(width: compact ? 3.5 : 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: weight,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}
