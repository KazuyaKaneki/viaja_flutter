import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';

class EventLeaderboardRowWidget extends StatelessWidget {
  final EventLeaderboardEntry entry;

  const EventLeaderboardRowWidget({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (entry.keysCount / 3.0).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              entry.rank.toString(),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.eventCardDark,
            child: Text(
              entry.initials,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.infoCyan,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.name,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    height: 3,
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.eventCardBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        entry.keysCount > 0
                            ? AppColors.rewardAmber
                            : AppColors.slateTextMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${entry.keysCount} Kunci',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: entry.keysCount > 0
                      ? AppColors.rewardAmber
                      : AppColors.cardWhite.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                entry.timingSubtitle != null
                    ? '${entry.keysCount}/3 · ${entry.timingSubtitle}'
                    : '${entry.keysCount}/3',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: entry.keysCount == 3
                      ? AppColors.infoCyan
                      : AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
