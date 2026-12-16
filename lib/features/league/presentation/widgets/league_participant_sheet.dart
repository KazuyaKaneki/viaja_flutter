import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_avatar.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class LeagueParticipantSheet extends StatelessWidget {
  final LeagueStanding standing;
  final String leagueName;
  final int promotionCutoff;

  const LeagueParticipantSheet({
    super.key,
    required this.standing,
    required this.leagueName,
    required this.promotionCutoff,
  });

  static Future<void> show(
    BuildContext context, {
    required LeagueStanding standing,
    required String leagueName,
    required int promotionCutoff,
  }) {
    return showViajaBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      barrierColor: AppColors.leagueSheetBarrier,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LeagueParticipantSheet(
        standing: standing,
        leagueName: leagueName,
        promotionCutoff: promotionCutoff,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final participant = standing.participant;
    final isPromoting =
        standing.rank <= promotionCutoff && standing.participant.weeklyXp > 0;
    final name = participant.isCurrentUser
        ? 'Kamu · ${participant.name}'
        : participant.name;

    return SafeArea(
      top: false,
      child: Padding(
        key: const ValueKey('league-participant-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.borderColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 20),
            LeagueAvatar(
              participant: participant,
              size: 76,
              borderColor: context.brandColor,
              borderWidth: 3,
              badgeSize: 24,
            ),
            const SizedBox(height: 10),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            Text(
              '${participant.levelLabel} · $leagueName',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                ViajaChip(
                  label: 'Peringkat #${standing.rank}',
                  icon: Icons.leaderboard_rounded,
                  backgroundColor: isDark
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  textColor: isDark
                      ? context.brandColor
                      : AppColors.leagueRankText,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                ),
                ViajaChip(
                  label:
                      '${AppNumberFormatter.formatThousands(participant.weeklyXp)} XP minggu ini',
                  icon: Icons.bolt_rounded,
                  iconColor: isDark
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberDark,
                  backgroundColor: isDark
                      ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                      : AppColors.rewardAmberPastel,
                  textColor: isDark
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberText,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                ),
                ViajaChip(
                  label: isPromoting ? 'Zona naik liga' : 'Di luar zona naik',
                  icon: isPromoting
                      ? Icons.trending_up_rounded
                      : Icons.trending_flat_rounded,
                  backgroundColor: isPromoting
                      ? (isDark
                            ? AppColors.successGreen.withValues(alpha: 0.16)
                            : AppColors.leaguePromotionPillBackground)
                      : context.dividerColor,
                  textColor: isPromoting
                      ? (isDark
                            ? const Color(0xFF4ADE80)
                            : AppColors.leaguePromotionPillText)
                      : context.textSecondary,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () => AppNav.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.brandColor,
                  side: BorderSide(color: context.brandColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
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
