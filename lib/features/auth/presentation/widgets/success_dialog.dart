import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class SuccessDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final String sealLabel;
  final String? readinessText;
  final bool showArrow;
  final VoidCallback onContinue;

  const SuccessDialog({
    super.key,
    this.title = 'Login Berhasil!',
    required this.message,
    this.buttonText = 'Mulai Menjelajah',
    this.sealLabel = 'PASPOR TERVERIFIKASI',
    this.readinessText = 'GPS & Misi Nusantara Siap Digunakan',
    this.showArrow = true,
    required this.onContinue,
  });

  static Future<void> show({
    required BuildContext context,
    String title = 'Login Berhasil!',
    required String message,
    String buttonText = 'Mulai Menjelajah',
    String sealLabel = 'PASPOR TERVERIFIKASI',
    String? readinessText = 'GPS & Misi Nusantara Siap Digunakan',
    bool showArrow = true,
    required VoidCallback onContinue,
  }) {
    return showViajaDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.slateTextDark.withValues(alpha: 0.45),
      builder: (ctx) => SuccessDialog(
        title: title,
        message: message,
        buttonText: buttonText,
        sealLabel: sealLabel,
        readinessText: readinessText,
        showArrow: showArrow,
        onContinue: () {
          AppNav.pop(ctx);
          onContinue();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveLayout.isTabletOrDesktop(context) ? 440 : 342,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: context.isDarkMode
                  ? context.borderColor
                  : AppColors.coastalSkyBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.slateTextDark.withValues(
                  alpha: context.isDarkMode ? 0.45 : 0.22,
                ),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: context.isDarkMode
                            ? [
                                const Color(0xFF0E2942),
                                context.cardBg,
                              ]
                            : [AppColors.coastalSkyLight, AppColors.cardWhite],
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? context.subtleBg
                                : AppColors.cardWhite,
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
                          child: const ViajaLottie(
                            asset: ViajaLottieAssets.successCheck,
                            width: 72,
                            height: 72,
                            repeat: false,
                            fallback: FittedBox(
                              fit: BoxFit.contain,
                              child: StatusDialogLogo(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.statMintPastel,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: AppColors.journeyMintLight,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 15,
                                color: AppColors.statMintText,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  sealLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.statMintText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                    child: Column(
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: context.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        if (readinessText != null) ...[
                          const SizedBox(height: 14),
                          AuthInfoCallout(
                            text: readinessText!,
                            borderRadius: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                        const SizedBox(height: 18),
                        AuthPrimaryButton(
                          label: buttonText,
                          trailingIcon: showArrow
                              ? Icons.arrow_forward_rounded
                              : null,
                          height: 50,
                          borderRadius: 15,
                          onPressed: onContinue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
