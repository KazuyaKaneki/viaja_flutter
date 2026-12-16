import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

class StreakTargetCard extends StatelessWidget {
  final StreakState state;

  const StreakTargetCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 10),
        if (state.milestones.isNotEmpty) ...[
          _buildQuestCards(context),
          const SizedBox(height: 10),
          _buildTrack(context),
          const SizedBox(height: 10),
        ],
        _buildHint(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = context.isDarkMode;
    return Row(
      children: [
        Icon(
          Icons.emoji_events_rounded,
          size: 17,
          color: isDark ? AppColors.rewardAmber : AppColors.rewardAmberDark,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Target Streak',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                : AppColors.streakFlameCream,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Hari ${state.currentStreak} dari ${state.targetDays}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.rewardAmber
                  : AppColors.sunriseAmberDeep,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestCards(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < state.milestones.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _buildQuestCard(context, state.milestones[i], i)),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestCard(
    BuildContext context,
    StreakMilestone milestone,
    int index,
  ) {
    final isDark = context.isDarkMode;
    final status = state.milestoneStatus(milestone);
    final Color background;
    final Color borderColor;
    final double borderWidth;
    final Color iconColor;
    final Color textColor;
    final IconData icon;
    final String statusLabel;

    switch (status) {
      case StreakMilestoneStatus.reached:
        background = isDark
            ? AppColors.successGreen.withValues(alpha: 0.16)
            : AppColors.statMintPastel;
        borderColor = AppColors.successGreen;
        borderWidth = 1.5;
        iconColor = isDark
            ? const Color(0xFF4ADE80)
            : AppColors.sunriseSafeGreen;
        textColor = isDark ? const Color(0xFF4ADE80) : AppColors.statMintText;
        icon = Icons.check_rounded;
        statusLabel = 'Tercapai';
      case StreakMilestoneStatus.current:
        background = isDark
            ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
            : AppColors.streakFlameCream;
        borderColor = AppColors.rewardAmber;
        borderWidth = 2;
        iconColor = isDark ? AppColors.rewardAmber : AppColors.rewardAmberDark;
        textColor = isDark ? AppColors.rewardAmber : AppColors.sunriseAmberDeep;
        icon = Icons.card_giftcard_rounded;
        statusLabel = 'Aktif';
      case StreakMilestoneStatus.locked:
        borderWidth = 1;
        icon = Icons.lock_outline_rounded;
        statusLabel = 'Terkunci';
        if (index == 1) {
          background = isDark
              ? AppColors.streakOrange.withValues(alpha: 0.14)
              : AppColors.sunrisePeachSoft;
          borderColor = isDark
              ? AppColors.streakOrange.withValues(alpha: 0.35)
              : AppColors.streakFlameLight;
          iconColor = isDark
              ? const Color(0xFFFDBA74)
              : AppColors.statPeachText;
          textColor = isDark
              ? const Color(0xFFFDBA74)
              : AppColors.statPeachText;
        } else if (index >= 2) {
          background = isDark
              ? context.brandColor.withValues(alpha: 0.14)
              : AppColors.coastalSkyLight;
          borderColor = isDark
              ? context.brandColor.withValues(alpha: 0.35)
              : AppColors.coastalSkyStrongBorder;
          iconColor = isDark ? context.brandColor : AppColors.durationText;
          textColor = isDark ? context.textPrimary : AppColors.coastalNavy;
        } else {
          background = context.dividerColor;
          borderColor = context.borderLight;
          iconColor = context.textMuted;
          textColor = context.textMuted;
        }
    }

    final innerPillBg = isDark ? context.cardBg : AppColors.white;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 122),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: innerPillBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 6),
            Column(
              children: [
                Text(
                  '${milestone.day} Hari',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  milestone.reward,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    height: 1.25,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: innerPillBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                statusLabel,
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrack(BuildContext context) {
    final progress = state.milestoneTrackProgress.clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      height: 8,
      decoration: BoxDecoration(
        color: context.borderColor,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: progress,
        child: Container(
          height: 8,
          decoration: BoxDecoration(
            gradient: AppColors.sunriseOrbGradient,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildHint(BuildContext context) {
    final next = state.nextMilestone;
    final message = next == null
        ? 'Belum ada target streak aktif.'
        : state.daysToTarget <= 0
        ? 'Semua target streak sudah tercapai!'
        : next.rewardType == StreakMilestoneRewardType.xp
        ? '${state.daysToTarget} hari lagi untuk hadiah ${next.reward}'
        : '${state.daysToTarget} hari lagi untuk ${next.reward}';
    return Text(
      message,
      style: GoogleFonts.poppins(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: context.isDarkMode
            ? AppColors.rewardAmber
            : AppColors.sunriseAmberDeep,
      ),
    );
  }
}
