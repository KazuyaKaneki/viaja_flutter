import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';

class StreakTargetCard extends StatelessWidget {
  final StreakState state;

  const StreakTargetCard({super.key, required this.state});

  static const double _nodeSize = 36;
  static const double _trackHeight = 8;

  @override
  Widget build(BuildContext context) {
    return StreakCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildTrack(),
          const SizedBox(height: 8),
          _buildLabels(),
          const SizedBox(height: 14),
          _buildBanner(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.streakFlameCream,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            size: 18,
            color: AppColors.rewardAmberDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Target Streak',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
        Text(
          'Hari ${state.currentStreak} dari ${state.targetDays}',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.slateTextMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildTrack() {
    return SizedBox(
      height: _nodeSize,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: _trackHeight,
            decoration: BoxDecoration(
              color: AppColors.slateBorder,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          FractionallySizedBox(
            widthFactor: state.milestoneTrackProgress.clamp(0.0, 1.0),
            child: Container(
              height: _trackHeight,
              decoration: BoxDecoration(
                gradient: AppColors.streakProgressGradient,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Row(
            children: state.milestones
                .map((m) => Expanded(child: Center(child: _buildNode(m))))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNode(StreakMilestone milestone) {
    final status = state.milestoneStatus(milestone);
    switch (status) {
      case StreakMilestoneStatus.reached:
        return Container(
          width: _nodeSize,
          height: _nodeSize,
          decoration: BoxDecoration(
            color: AppColors.streakOrangeDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 20,
            color: AppColors.white,
          ),
        );
      case StreakMilestoneStatus.current:
        return Container(
          width: _nodeSize,
          height: _nodeSize,
          decoration: BoxDecoration(
            color: AppColors.streakFlameCream,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.rewardAmber, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.rewardAmber.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.card_giftcard_rounded,
            size: 18,
            color: AppColors.rewardAmberDark,
          ),
        );
      case StreakMilestoneStatus.locked:
        return Container(
          width: _nodeSize,
          height: _nodeSize,
          decoration: BoxDecoration(
            color: AppColors.slateDivider,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: const Icon(
            Icons.lock_rounded,
            size: 16,
            color: AppColors.slateTextLight,
          ),
        );
    }
  }

  Widget _buildLabels() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: state.milestones.map((m) {
        final isLocked =
            state.milestoneStatus(m) == StreakMilestoneStatus.locked;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                Text(
                  '${m.day} Hari',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isLocked
                        ? AppColors.slateTextMuted
                        : AppColors.slateTextDark,
                  ),
                ),
                Text(
                  m.reward,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isLocked ? FontWeight.w500 : FontWeight.w600,
                    color: isLocked
                        ? AppColors.slateTextLight
                        : AppColors.streakOrangeDark,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBanner() {
    final next = state.nextMilestone;
    final message = next == null
        ? 'Belum ada target streak aktif.'
        : state.daysToTarget <= 0
        ? 'Semua target streak sudah tercapai!'
        : next.rewardType == StreakMilestoneRewardType.xp
        ? '${state.daysToTarget} hari lagi untuk hadiah ${next.reward}'
        : '${state.daysToTarget} hari lagi untuk ${next.reward}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.streakFlameCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.streakSparkle),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 18,
            color: AppColors.rewardAmber,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.streakAmberText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
