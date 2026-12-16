import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Bertanya dulu sebelum form yang sudah diubah ditinggalkan. Menutup lewat
/// [AppNav.pop] (setelah terkirim) tidak ditanya. Tombol kembali dan "Batal"
/// di form harus memakai `Navigator.of(context).maybePop()`.
class DiscardChangesGuard extends StatelessWidget {
  final bool Function() hasChanges;
  final String title;
  final String message;
  final String continueLabel;
  final String discardLabel;
  final Widget child;

  const DiscardChangesGuard({
    super.key,
    required this.hasChanges,
    required this.child,
    this.title = 'Buang isian?',
    this.message = 'Isian yang belum dikirim akan hilang.',
    this.continueLabel = 'Lanjut Mengisi',
    this.discardLabel = 'Buang',
  });

  Future<bool> _confirm(BuildContext context) async {
    final discard = await showViajaBottomSheet<bool>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          key: const ValueKey('discard-changes-sheet'),
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.borderColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: sheetContext.isDarkMode
                      ? AppColors.badgeRed.withValues(alpha: 0.18)
                      : AppColors.errorRedPastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 26,
                  color: AppColors.badgeRed,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: sheetContext.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: sheetContext.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        key: const ValueKey('discard-changes-continue'),
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: sheetContext.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          continueLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: sheetContext.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        key: const ValueKey('discard-changes-confirm'),
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.badgeRed,
                          foregroundColor: AppColors.cardWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          discardLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (hasChanges() && !await _confirm(context)) return;
        if (context.mounted) AppNav.pop(context);
      },
      child: child,
    );
  }
}
