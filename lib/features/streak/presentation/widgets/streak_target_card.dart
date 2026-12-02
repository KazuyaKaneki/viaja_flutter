import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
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
        _buildHeader(),
        const SizedBox(height: 10),
        if (state.milestones.isNotEmpty) ...[
          _buildQuestCards(),
          const SizedBox(height: 10),
          _buildTrack(),
          const SizedBox(height: 10),
        ],
        _buildHint(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(
          Icons.emoji_events_rounded,
          size: 17,
          color: AppColors.rewardAmberDark,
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
              color: AppColors.slateTextDark,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.streakFlameCream,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Hari ${state.currentStreak} dari ${state.targetDays}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.sunriseAmberDeep,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestCards() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < state.milestones.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _buildQuestCard(state.milestones[i], i)),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestCard(StreakMilestone milestone, int index) {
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
        background = AppColors.statMintPastel;
        borderColor = AppColors.successGreen;
        borderWidth = 1.5;
        iconColor = AppColors.sunriseSafeGreen;
        textColor = AppColors.statMintText;
        icon = Icons.check_rounded;
        statusLabel = 'Tercapai';
      case StreakMilestoneStatus.current:
        background = AppColors.streakFlameCream;
        borderColor = AppColors.rewardAmber;
        borderWidth = 2;
        iconColor = AppColors.rewardAmberDark;
        textColor = AppColors.sunriseAmberDeep;
        icon = Icons.card_giftcard_rounded;
        statusLabel = 'Aktif';
      case StreakMilestoneStatus.locked:
        borderWidth = 1;
        icon = Icons.lock_outline_rounded;
        statusLabel = 'Terkunci';
        if (index == 1) {
          background = AppColors.sunrisePeachSoft;
          borderColor = AppColors.streakFlameLight;
          iconColor = AppColors.statPeachText;
          textColor = AppColors.statPeachText;
        } else if (index >= 2) {
          background = AppColors.coastalSkyLight;
          borderColor = AppColors.coastalSkyStrongBorder;
          iconColor = AppColors.durationText;
          textColor = AppColors.coastalNavy;
        } else {
          background = AppColors.slateDivider;
          borderColor = AppColors.slateBorderLight;
          iconColor = AppColors.streakBodyText;
          textColor = AppColors.streakBodyText;
        }
    }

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
                color: AppColors.white,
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
                color: AppColors.white,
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

  Widget _buildTrack() {
    final progress = state.milestoneTrackProgress.clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.slateBorder,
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

  Widget _buildHint() {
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
        color: AppColors.sunriseAmberDeep,
      ),
    );
  }
}
