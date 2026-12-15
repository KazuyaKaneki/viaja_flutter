import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class EventClueSheet extends StatelessWidget {
  final EventLocation location;

  const EventClueSheet({super.key, required this.location});

  static Future<void> show(BuildContext context, EventLocation location) {
    return showViajaBottomSheet(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.transparent,
      isScrollControlled: true,
      builder: (context) => EventClueSheet(location: location),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    return ClippedSheetSurface(
      constraints: BoxConstraints(maxHeight: maxHeight),
      color: AppColors.eventSurfaceDark,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(24),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.center_focus_strong_rounded,
                  color: AppColors.infoCyan,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'PETUNJUK KODE RAHASIA',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.infoCyan.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${location.clues.length} Clue',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.infoCyan,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...location.clues.map((clue) {
              final isTime = clue.number == 3;
              final badgeColor = isTime
                  ? AppColors.rewardAmber
                  : AppColors.infoCyan;
              final badgeBg = isTime
                  ? AppColors.rewardAmber.withValues(alpha: 0.2)
                  : AppColors.infoCyan.withValues(alpha: 0.2);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.eventCardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.eventCardBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: badgeColor, width: 1.2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${clue.number}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clue.title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.cardWhite,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            clue.description,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.slateTextLight,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
