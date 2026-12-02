import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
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
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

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
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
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
        title: 'Berhasil',
        message: 'Akun anda telah terdaftar',
        buttonText: 'Lanjutkan',
        onContinue: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => showPermissions
                  ? const LocationPermissionView()
                  : const MainNavigationScaffold(),
            ),
            (route) => false,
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
      title: 'Berhasil',
      message: 'Kode telah dikirim ulang ke akun email anda!',
      buttonText: 'Lanjutkan',
      onContinue: () {},
    );
  }

  void _distributeOtp(int startIndex, String value) {
    final digits = value.split('');
    var target = startIndex;
    for (final digit in digits) {
      if (target > 5) break;
      _controllers[target].text = digit;
      target++;
    }
    final focusIndex = target > 5 ? 5 : target;
    _focusNodes[focusIndex].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final otpError = authState.errorFor(AuthField.verifyOtp);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.screenGradient),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 12.0,
                          ),
                          child: Row(
                            children: [
                              Material(
                                color: AppColors.white.withValues(alpha: 0.25),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => Navigator.of(context).maybePop(),
                                  child: const SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Center(
                                      child: Icon(
                                        Icons.arrow_back_ios_new,
                                        color: AppColors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      ClippedSheetSurface(
              color: AppColors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(61),
                topRight: Radius.circular(61),
              ),
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 48),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.skyBlueBadge,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: AppColors.iconCircleGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.brandBlue.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 13,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.mark_email_read_outlined,
                              color: AppColors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Verifikasi Email Anda',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kami telah mengirim 6 digit kode verifikasi ke\n${widget.email}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.normal,
                        color: AppColors.textMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Row(
                        children: List.generate(6, (index) {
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
                                boxShadow: [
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
                                        event.logicalKey ==
                                            LogicalKeyboardKey.backspace &&
                                        _controllers[index].text.isEmpty &&
                                        index > 0) {
                                      _controllers[index - 1].clear();
                                      _focusNodes[index - 1].requestFocus();
                                      return KeyEventResult.handled;
                                    }
                                    return KeyEventResult.ignored;
                                  },
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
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
                                      ref
                                          .read(authViewModelProvider.notifier)
                                          .clearFieldError(AuthField.verifyOtp);
                                      if (val.length > 1) {
                                        if (index == 5) {
                                          final last = val.substring(
                                            val.length - 1,
                                          );
                                          _controllers[index].text = last;
                                          _controllers[index].selection =
                                              const TextSelection.collapsed(
                                                offset: 1,
                                              );
                                          return;
                                        }
                                        _distributeOtp(index, val);
                                        return;
                                      }
                                      if (val.isNotEmpty && index < 5) {
                                        _focusNodes[index + 1].requestFocus();
                                      } else if (val.isEmpty && index > 0) {
                                        _focusNodes[index - 1].requestFocus();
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
                    const SizedBox(height: 32),
                    Container(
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
                        onPressed: authState.isLoading ? null : _handleVerify,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.transparent,
                          foregroundColor: AppColors.white,
                          shadowColor: AppColors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: authState.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'Verifikasi Email',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                      ),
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
                          onTap: authState.isLoading ? null : _handleResend,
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
},
),
),
);
}
}
