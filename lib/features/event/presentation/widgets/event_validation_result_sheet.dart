import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_clue_sheet.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class EventValidationResultSheet extends StatelessWidget {
  final EventValidationResult result;
  final EventLeaderboardEntry currentUserEntry;
  final EventLocation? location;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onContinue;

  const EventValidationResultSheet({
    super.key,
    required this.result,
    required this.currentUserEntry,
    this.location,
    this.onOpenLeaderboard,
    this.onContinue,
  });

  static Future<void> show(
    BuildContext context, {
    required EventValidationResult result,
    required EventLeaderboardEntry currentUserEntry,
    EventLocation? location,
    VoidCallback? onOpenLeaderboard,
    VoidCallback? onContinue,
  }) {
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.transparent,
      isScrollControlled: true,
      builder: (ctx) => EventValidationResultSheet(
        result: result,
        currentUserEntry: currentUserEntry,
        location: location,
        onOpenLeaderboard: onOpenLeaderboard,
        onContinue: onContinue,
      ),
    );
  }

  static String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return ClippedSheetSurface(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      color: AppColors.eventSurfaceDark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      border: Border.all(color: AppColors.eventCardBorder, width: 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          _buildContent(context),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (result.status) {
      case EventValidationStatus.success:
        return _buildSuccessContent(context);
      case EventValidationStatus.alreadyClaimed:
        return _buildAlreadyClaimedContent(context);
      case EventValidationStatus.invalidCode:
        return _buildInvalidCodeContent(context);
      case EventValidationStatus.outOfRange:
        return _buildOutOfRangeContent(context);
      case EventValidationStatus.eventEnded:
        return _buildEventEndedContent(context);
    }
  }

  Widget _buildSuccessContent(BuildContext context) {
    final isAllCollected = currentUserEntry.keysCount == 3;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: AppColors.rewardAmberPastel,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.rewardAmber.withValues(alpha: 0.25),
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.vpn_key_rounded,
            color: AppColors.rewardAmber,
            size: 34,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Kunci Berhasil Diperoleh!',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          textAlign: TextAlign.center,
        ),
        if (result.locationName != null) ...[
          const SizedBox(height: 4),
          Text(
            result.locationName!,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.infoCyan,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.rewardAmber.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            'Kunci ${currentUserEntry.keysCount} dari ${currentUserEntry.totalLocations} diperoleh',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.goldPillText,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            if (result.xpAwarded > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.rewardAmber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.rewardAmberText,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${result.xpAwarded} XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmberText,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cardWhite.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.cardWhite.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                'Peringkat #${currentUserEntry.rank}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
            if (isAllCollected)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.infoCyan.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.rewardAmber,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Semua kunci terkumpul',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.infoCyan,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (isAllCollected && currentUserEntry.completionDuration != null) ...[
          const SizedBox(height: 8),
          Text(
            'Durasi penyelesaian: ${_formatDuration(currentUserEntry.completionDuration!)}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.slateTextLight,
            ),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              AppNav.pop(context);
              if (onOpenLeaderboard != null) {
                onOpenLeaderboard!();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: AppColors.cardWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: Text(
              'Lihat Klasemen',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              AppNav.pop(context);
              if (onContinue != null) {
                onContinue!();
              }
            },
            child: Text(
              'Kembali ke Daftar Pos',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.cardWhite.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlreadyClaimedContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.rewardAmberPastel,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.3),
            ),
          ),
          child: const Icon(
            Icons.lock_rounded,
            color: AppColors.rewardAmber,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Pos Sudah Diklaim',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          result.message,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.slateTextLight,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton(
            onPressed: () {
              AppNav.pop(context);
              if (onContinue != null) {
                onContinue!();
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.cardWhite,
              side: BorderSide(
                color: AppColors.cardWhite.withValues(alpha: 0.25),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Kembali ke Daftar Pos',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvalidCodeContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.rewardAmber.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.3),
            ),
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            color: AppColors.rewardAmber,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Kode Tidak Cocok',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          result.message,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.slateTextLight,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => AppNav.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.eventCardDark,
                    foregroundColor: AppColors.cardWhite,
                    side: const BorderSide(color: AppColors.eventCardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Coba Lagi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: location != null
                      ? () => EventClueSheet.show(context, location!)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.infoCyanDark.withValues(
                      alpha: 0.35,
                    ),
                    foregroundColor: AppColors.cyanVibrant,
                    disabledForegroundColor: AppColors.slateTextMuted,
                    disabledBackgroundColor: AppColors.eventCardDark,
                    side: BorderSide(
                      color: AppColors.cyanVibrant.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    'Lihat 3 Petunjuk Pos',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOutOfRangeContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.infoCyanDark.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.infoCyan.withValues(alpha: 0.4),
            ),
          ),
          child: const Icon(
            Icons.location_off_rounded,
            color: AppColors.infoCyan,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Di Luar Radius Pos',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          result.message,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.slateTextLight,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => AppNav.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.eventCardDark,
                    foregroundColor: AppColors.cardWhite,
                    side: const BorderSide(color: AppColors.eventCardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Coba Lagi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: location != null
                      ? () => EventClueSheet.show(context, location!)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.infoCyanDark.withValues(
                      alpha: 0.35,
                    ),
                    foregroundColor: AppColors.cyanVibrant,
                    disabledForegroundColor: AppColors.slateTextMuted,
                    disabledBackgroundColor: AppColors.eventCardDark,
                    side: BorderSide(
                      color: AppColors.cyanVibrant.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    'Lihat 3 Petunjuk Pos',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEventEndedContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.rewardAmber.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.rewardAmber.withValues(alpha: 0.3),
            ),
          ),
          child: const Icon(
            Icons.event_busy_rounded,
            color: AppColors.rewardAmber,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Event Sudah Berakhir',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          result.message,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.slateTextLight,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton(
            onPressed: () {
              AppNav.pop(context);
              if (onContinue != null) {
                onContinue!();
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.cardWhite,
              side: BorderSide(
                color: AppColors.cardWhite.withValues(alpha: 0.25),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Kembali ke Daftar Pos',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
