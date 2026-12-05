import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';

class VerifyEmailView extends ConsumerStatefulWidget {
  final String email;

  const VerifyEmailView({super.key, required this.email});

  @override
  ConsumerState<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends ConsumerState<VerifyEmailView> {
  final List<TextEditingController> _controllers = List.generate(
    AuthNotifier.verifyOtpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    AuthNotifier.verifyOtpLength,
    (_) => FocusNode(),
  );

  int _resendCountdown = 59;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _resendCountdown = 59;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _handleVerify() async {
    FocusScope.of(context).unfocus();
    final otp = _controllers.map((c) => c.text).join();
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final success = await authNotifier.verifyEmailOtp(otp, email: widget.email);

    if (success && mounted) {
      final showPermissions = authNotifier.shouldShowPermissionFlow;
      SuccessDialog.show(
        context: context,
        title: 'Paspor Aktif!',
        message:
            'Email kamu berhasil diverifikasi. Semua fitur ekspedisi dan misi Nusantara siap dijalankan.',
        buttonText: 'Lanjutkan',
        onContinue: () {
          AppNav.go(
            context,
            showPermissions ? AppRoutes.locationPermission : AppRoutes.home,
            fallback: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => showPermissions
                    ? const LocationPermissionView()
                    : const MainNavigationScaffold(),
              ),
              (route) => false,
            ),
          );
        },
      );
    }
  }

  void _handleResend() async {
    final sent = await ref
        .read(authViewModelProvider.notifier)
        .resendVerificationOtp(email: widget.email);
    if (!sent || !mounted) return;
    setState(_startTimer);
    SuccessDialog.show(
      context: context,
      title: 'Kode Terkirim!',
      sealLabel: 'KODE VERIFIKASI BARU',
      message: 'Kode telah dikirim ulang ke akun email anda!',
      buttonText: 'Lanjutkan',
      readinessText: null,
      onContinue: () {},
    );
  }

  void _distributeOtp(int startIndex, String value) {
    final digits = value.split('');
    var target = startIndex;
    for (final digit in digits) {
      if (target >= AuthNotifier.verifyOtpLength) break;
      _controllers[target].text = digit;
      target++;
    }
    final focusIndex = target >= AuthNotifier.verifyOtpLength
        ? AuthNotifier.verifyOtpLength - 1
        : target;
    _focusNodes[focusIndex].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final otpError = authState.errorFor(AuthField.verifyOtp);

    return AuthSkyScaffold(
      children: [
        const AuthHeaderWidget(
          title: 'Konfirmasi Akun',
          subtitle: 'Satu langkah lagi sebelum ekspedisi dimulai.',
        ),
        AuthFloatingCard(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          borderRadius: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slateTextDark.withValues(
                              alpha: 0.14,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const AppLogo(
                        variant: AppLogoVariant.noBackground,
                        size: 64,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.statMintPastel,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.journeyMintLight),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            size: 14,
                            color: AppColors.statMintText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'VERIFIKASI 6-DIGIT',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.statMintText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Verifikasi Email Anda',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Kami telah mengirim 6 digit kode verifikasi ke\n${widget.email}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.streakBodyText,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Material(
                  color: AppColors.coastalSkySoft,
                  borderRadius: BorderRadius.circular(99),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        'Ganti alamat email',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.coastalSkyDeep,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: AuthOtpRow(
                  controllers: _controllers,
                  focusNodes: _focusNodes,
                  hasError: otpError != null,
                  onOtpChanged: () => ref
                      .read(authViewModelProvider.notifier)
                      .clearFieldError(AuthField.verifyOtp),
                  onDistribute: _distributeOtp,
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
              const SizedBox(height: 16),
              AuthPrimaryButton(
                label: 'Verifikasi Email',
                trailingIcon: Icons.check_circle_outline_rounded,
                height: 52,
                borderRadius: 15,
                isLoading: authState.isLoading,
                onPressed: _handleVerify,
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  if (_resendCountdown > 0)
                    Text(
                      'Kirim ulang kode dalam 00:${_resendCountdown.toString().padLeft(2, '0')}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.streakBodyText,
                      ),
                    )
                  else
                    Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: authState.isLoading ? null : _handleResend,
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
                              color: AppColors.coastalSkyDeep,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  const AuthInfoCallout(
                    text:
                        'Periksa folder Spam atau Promosi bila email belum masuk.',
                    backgroundColor: AppColors.pageBackgroundAlt,
                    borderColor: AppColors.slateBorder,
                    textColor: AppColors.streakBodyText,
                    borderRadius: 12,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
