import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_tier_badge.dart';

class LeagueHeroSection extends StatelessWidget {
  final LeagueState state;

  const LeagueHeroSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final badges = <Widget>[];
    for (var i = 0; i < state.tiers.length; i++) {
      final tier = state.tiers[i];
      if (i > 0) badges.add(const SizedBox(width: 10));
      badges.add(
        LeagueTierBadge.fromTier(tier, size: tier.isCurrent ? 96 : 46),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: badges,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.currentTier.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      state.rankSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.promotionGapLabel,
                      key: const ValueKey('league-promotion-gap'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: state.isInPromotionZone
                            ? (context.isDarkMode
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successGreenText)
                            : context.brandColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: const ValueKey('league-time-left-pill'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.35)
                        : AppColors.leagueTimePillBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: context.isDarkMode
                          ? context.brandColor
                          : AppColors.leagueAccentTextDeep,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.formattedTimeLeft,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.leagueAccentTextDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
