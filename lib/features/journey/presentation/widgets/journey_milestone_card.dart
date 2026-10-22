import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_card.dart';

class JourneyMilestoneCard extends StatelessWidget {
  final JourneyState state;

  const JourneyMilestoneCard({super.key, required this.state});

  static const double _nodeSize = 36;
  static const double _trackHeight = 8;

  @override
  Widget build(BuildContext context) {
    return JourneyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyCardHeader(
            icon: Icons.emoji_events_rounded,
            title: 'Target Jarak',
            trailing: state.milestoneProgressLabel,
            trailingKey: const ValueKey('journey-milestone-progress'),
          ),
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
                gradient: AppColors.journeyProgressGradient,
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

  Widget _buildNode(JourneyMilestone milestone) {
    final status = state.milestoneStatus(milestone);
    final key = ValueKey('journey-milestone-${milestone.km}-${status.name}');
    switch (status) {
      case JourneyMilestoneStatus.reached:
        return Container(
          key: key,
          width: _nodeSize,
          height: _nodeSize,
          decoration: BoxDecoration(
            color: AppColors.successGreenDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 20,
            color: AppColors.white,
          ),
        );
      case JourneyMilestoneStatus.current:
        return Container(
          key: key,
          width: _nodeSize,
          height: _nodeSize,
          decoration: BoxDecoration(
            color: AppColors.statMintPastel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.successGreen, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.successGreen.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.flag_rounded,
            size: 18,
            color: AppColors.successGreenDark,
          ),
        );
      case JourneyMilestoneStatus.locked:
        return Container(
          key: key,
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
            state.milestoneStatus(m) == JourneyMilestoneStatus.locked;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                Text(
                  '${AppNumberFormatter.formatThousands(m.km)} km',
                  textAlign: TextAlign.center,
                  maxLines: 1,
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
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: isLocked ? FontWeight.w500 : FontWeight.w600,
                    color: isLocked
                        ? AppColors.slateTextLight
                        : AppColors.successGreenDark,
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.statMintPastel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.journeyMintLight),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.directions_walk_rounded,
            size: 18,
            color: AppColors.successGreenDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              state.milestoneBannerLabel,
              key: const ValueKey('journey-milestone-banner'),
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.statMintText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
