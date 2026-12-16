import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ScanQrDialogs {
  const ScanQrDialogs._();

  static Future<void> showSuccess({
    required BuildContext context,
    required String posName,
    required int xpAwarded,
    required VoidCallback onBack,
  }) {
    return showViajaDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final isDark = dialogContext.isDarkMode;
        return Dialog(
          backgroundColor: dialogContext.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: ResponsiveLayout.dialogConstraints(
              dialogContext,
              maxWidth: 420,
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ViajaLottie(
                  asset: ViajaLottieAssets.successCheck,
                  width: 76,
                  height: 76,
                  repeat: false,
                  fallback: Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.successGreen,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Check-in Pos Berhasil!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: dialogContext.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  posName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: dialogContext.brandColor,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.rewardAmberDark.withValues(alpha: 0.4)
                          : AppColors.rewardAmberBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.stars_rounded,
                        color: isDark
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberDark,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        xpAwarded > 0
                            ? '+$xpAwarded XP'
                            : 'XP hari ini sudah diterima',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      AppNav.pop(dialogContext);
                      onBack();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandBlue,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Kembali',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }

  static Future<String?> showManualCode({
    required BuildContext context,
    required String? Function(String code) validate,
    String title = 'Masukkan Kode Manual',
    String? description,
    String hint = 'Masukkan kode plakat',
    String submitLabel = 'Validasi & Check-in',
    int maxLength = scanManualCodeMaxLength,
  }) {
    return showViajaBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _ManualCodeSheet(
        validate: validate,
        title: title,
        description:
            description ??
            'Ketik $scanManualCodeMinLength - $scanManualCodeMaxLength karakter kode yang tertera di plakat atau tugu prasasti wisata.',
        hint: hint,
        submitLabel: submitLabel,
        maxLength: maxLength,
      ),
    );
  }
}

class _ManualCodeSheet extends StatefulWidget {
  final String? Function(String code) validate;
  final String title;
  final String description;
  final String hint;
  final String submitLabel;
  final int maxLength;

  const _ManualCodeSheet({
    required this.validate,
    required this.title,
    required this.description,
    required this.hint,
    required this.submitLabel,
    required this.maxLength,
  });

  @override
  State<_ManualCodeSheet> createState() => _ManualCodeSheetState();
}

class _ManualCodeSheetState extends State<_ManualCodeSheet> {
  final TextEditingController _controller = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    final error = widget.validate(code);
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }
    AppNav.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slateTextLight.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.title,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.description,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              maxLength: widget.maxLength,
              onSubmitted: (_) => _submit(),
              style: GoogleFonts.poppins(
                fontSize: 14,
                letterSpacing: 2,
                color: AppColors.cardWhite,
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  letterSpacing: 0,
                  color: AppColors.slateTextLight,
                ),
                errorText: _errorMessage,
                filled: true,
                fillColor: AppColors.eventCardDark,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.eventCardBorder,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.brandBlue),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.badgeRed),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.badgeRed),
                ),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.submitLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
