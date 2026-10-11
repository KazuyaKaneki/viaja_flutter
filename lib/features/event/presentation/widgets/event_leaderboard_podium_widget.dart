import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';

class EventLeaderboardPodiumWidget extends StatelessWidget {
  final List<EventLeaderboardEntry> topThree;

  const EventLeaderboardPodiumWidget({
    super.key,
    required this.topThree,
  });

  @override
  Widget build(BuildContext context) {
    if (topThree.isEmpty) return const SizedBox.shrink();

    final first = topThree.isNotEmpty ? topThree[0] : null;
    final second = topThree.length > 1 ? topThree[1] : null;
    final third = topThree.length > 2 ? topThree[2] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null)
            Expanded(
              child: _buildPodiumItem(
                entry: second,
                rankNumber: 2,
                avatarRadius: 28,
                borderColor: AppColors.tierSilverBorder,
                badgeBgColor: AppColors.slateTextMuted,
                badgeTextColor: AppColors.cardWhite,
                isCenter: false,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
          if (first != null)
            Expanded(
              child: _buildPodiumItem(
                entry: first,
                rankNumber: 1,
                avatarRadius: 36,
                borderColor: AppColors.tierGoldBorder,
                badgeBgColor: AppColors.rewardAmber,
                badgeTextColor: AppColors.eventBackgroundDark,
                isCenter: true,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
          if (third != null)
            Expanded(
              child: _buildPodiumItem(
                entry: third,
                rankNumber: 3,
                avatarRadius: 28,
                borderColor: AppColors.tierBronzeBorder,
                badgeBgColor: AppColors.tierBronzeBorder,
                badgeTextColor: AppColors.cardWhite,
                isCenter: false,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildPodiumItem({
    required EventLeaderboardEntry entry,
    required int rankNumber,
    required double avatarRadius,
    required Color borderColor,
    required Color badgeBgColor,
    required Color badgeTextColor,
    required bool isCenter,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: isCenter ? 2.5 : 2.0,
                ),
                boxShadow: isCenter
                    ? [
                        BoxShadow(
                          color: AppColors.rewardAmber.withValues(alpha: 0.25),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: CircleAvatar(
                radius: avatarRadius,
                backgroundColor: AppColors.eventSurfaceDark,
                child: Text(
                  entry.initials,
                  style: GoogleFonts.poppins(
                    fontSize: isCenter ? 18 : 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.eventSurfaceDark,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  rankNumber.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          entry.name,
          style: GoogleFonts.poppins(
            fontSize: isCenter ? 13 : 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          '${entry.keysCount} Kunci',
          style: GoogleFonts.poppins(
            fontSize: isCenter ? 11.5 : 10.5,
            fontWeight: FontWeight.w600,
            color: isCenter ? AppColors.rewardAmber : AppColors.slateTextLight,
          ),
          textAlign: TextAlign.center,
        ),
        if (entry.timingSubtitle != null) ...[
          const SizedBox(height: 1),
          Text(
            entry.timingSubtitle!,
            style: GoogleFonts.poppins(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: isCenter ? AppColors.infoCyan : AppColors.slateTextMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
