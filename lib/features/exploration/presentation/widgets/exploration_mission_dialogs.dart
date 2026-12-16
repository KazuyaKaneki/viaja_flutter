import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

Future<void> showExplorationPauseMissionDialog(
  BuildContext context, {
  required VoidCallback onResume,
  required VoidCallback onSaveAndExit,
  required VoidCallback onCancelMission,
}) {
  return showViajaDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        key: const ValueKey('pause-mission-dialog'),
        backgroundColor: dialogContext.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            dialogContext,
            maxWidth: 440,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: dialogContext.isDarkMode
                        ? dialogContext.brandColor.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.pause_rounded,
                    color: dialogContext.brandColor,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Jeda Misi?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: dialogContext.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Waktu dan progres waypoint kamu akan tersimpan sementara.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: dialogContext.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                key: const ValueKey('resume-mission-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onResume();
                },
                icon: const Icon(
                  Icons.play_arrow_rounded,
                  size: 20,
                  color: AppColors.cardWhite,
                ),
                label: Text(
                  'Lanjutkan Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const ValueKey('save-exit-mission-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onSaveAndExit();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: dialogContext.textSecondary,
                  side: BorderSide(color: dialogContext.borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Simpan & Keluar Sementara',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                key: const ValueKey('cancel-mission-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onCancelMission();
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.badgeRed,
                ),
                label: Text(
                  'Batalkan Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.badgeRed,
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

Future<void> showExplorationCancelMissionDialog(
  BuildContext context, {
  required int completedCount,
  int totalCount = 5,
  required int earnedXp,
  required VoidCallback onConfirmCancel,
}) {
  return showViajaDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        key: const ValueKey('cancel-mission-dialog'),
        backgroundColor: dialogContext.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            dialogContext,
            maxWidth: 440,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: dialogContext.isDarkMode
                        ? AppColors.badgeRed.withValues(alpha: 0.16)
                        : AppColors.errorRedPastel,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.badgeRed,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Batalkan Misi?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: dialogContext.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Progres $completedCount/$totalCount waypoint akan direset. XP waypoint yang sudah kamu raih ($earnedXp XP) tetap aman.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: dialogContext.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dialogContext.isDarkMode
                      ? AppColors.badgeRed.withValues(alpha: 0.14)
                      : AppColors.errorRedPastel,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.badgeRed.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.badgeRed,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Bonus penyelesaian dan Mode Tantangan tidak bisa didapat jika misi dibatalkan.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.badgeRed,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                key: const ValueKey('confirm-cancel-mission-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onConfirmCancel();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.badgeRed,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Ya, Batalkan Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const ValueKey('back-to-mission-button'),
                onPressed: () => AppNav.pop(dialogContext),
                style: OutlinedButton.styleFrom(
                  foregroundColor: dialogContext.textSecondary,
                  side: BorderSide(color: dialogContext.borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Kembali ke Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

Future<void> showExplorationTimeUpDialog(
  BuildContext context, {
  required int waypointNumber,
  required VoidCallback onContinueWithoutTimer,
  required VoidCallback onExitMission,
}) {
  return showViajaDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        key: const ValueKey('time-up-dialog'),
        backgroundColor: dialogContext.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: ResponsiveLayout.dialogConstraints(
            dialogContext,
            maxWidth: 440,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: dialogContext.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.16)
                        : AppColors.rewardAmberPastel,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.alarm_off_rounded,
                    color: dialogContext.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberDark,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Waktu Habis',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: dialogContext.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Waktu mode tantangan telah berakhir saat kamu berada di Waypoint #$waypointNumber.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: dialogContext.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dialogContext.isDarkMode
                      ? dialogContext.brandColor.withValues(alpha: 0.14)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: dialogContext.brandColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: dialogContext.brandColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kamu masih bisa menyelesaikan waypoint tersisa dalam mode santai tanpa batas waktu.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: dialogContext.isDarkMode
                              ? dialogContext.brandColor
                              : AppColors.brandBlueDark,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                key: const ValueKey('continue-without-timer-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onContinueWithoutTimer();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Lanjutkan Tanpa Timer',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const ValueKey('exit-mission-button'),
                onPressed: () {
                  AppNav.pop(dialogContext);
                  onExitMission();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: dialogContext.textSecondary,
                  side: BorderSide(color: dialogContext.borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Keluar Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
