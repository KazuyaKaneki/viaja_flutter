import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_card.dart';

class JourneyMilestoneCard extends StatelessWidget {
  final JourneyState state;

  const JourneyMilestoneCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return JourneyCard(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyCardHeader(
                  icon: Icons.emoji_events_rounded,
                  iconColor: context.isDarkMode
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberDark,
                  title: 'Target Jarak',
                  trailing: state.milestoneProgressLabel,
                  trailingKey: const ValueKey('journey-milestone-progress'),
                ),
                const SizedBox(height: 12),
                _buildTrack(context),
                if (state.milestones.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildInlineChips(context),
                ],
                const SizedBox(height: 12),
                Text(
                  state.milestoneBannerLabel,
                  key: const ValueKey('journey-milestone-banner'),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? context.textPrimary
                        : AppColors.coastalNavy,
                  ),
                ),
              ],
            ),
          ),
          _buildComparisonStrip(context),
        ],
      ),
    );
  }

  Widget _buildTrack(BuildContext context) {
    final progress = state.milestoneTrackProgress.clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      height: 9,
      decoration: BoxDecoration(
        color: context.borderColor,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: progress,
        child: Container(
          height: 9,
          decoration: BoxDecoration(
            gradient: AppColors.coastalMilestoneGradient,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildInlineChips(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < state.milestones.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _buildChip(context, state.milestones[i])),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, JourneyMilestone milestone) {
    final isDark = context.isDarkMode;
    final status = state.milestoneStatus(milestone);
    final key = ValueKey('journey-milestone-${milestone.km}-${status.name}');
    final Color background;
    final Color border;
    final Color foreground;
    final IconData icon;

    switch (status) {
      case JourneyMilestoneStatus.reached:
        background = isDark
            ? AppColors.coastalTeal.withValues(alpha: 0.16)
            : AppColors.coastalTealPastel;
        border = isDark
            ? AppColors.coastalTeal.withValues(alpha: 0.45)
            : AppColors.coastalTeal;
        foreground = isDark
            ? const Color(0xFF2DD4BF)
            : AppColors.coastalTealText;
        icon = Icons.check_rounded;
      case JourneyMilestoneStatus.current:
        background = isDark
            ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
            : AppColors.rewardAmberPastel;
        border = isDark
            ? AppColors.rewardAmber.withValues(alpha: 0.5)
            : AppColors.rewardAmber;
        foreground = isDark
            ? AppColors.rewardAmber
            : AppColors.sunriseAmberDeep;
        icon = Icons.flag_rounded;
      case JourneyMilestoneStatus.locked:
        background = context.dividerColor;
        border = context.borderLight;
        foreground = context.textMuted;
        icon = Icons.lock_outline_rounded;
    }

    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${AppNumberFormatter.formatThousands(milestone.km)} km',
              maxLines: 1,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            milestone.reward,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: foreground,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonStrip(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.rewardAmberDark.withValues(alpha: 0.12)
            : AppColors.sunriseCream,
        border: Border(
          top: BorderSide(
            color: isDark ? context.borderColor : AppColors.rewardAmberBorder,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car_filled_rounded,
            size: 20,
            color: isDark ? AppColors.rewardAmber : AppColors.rewardAmberText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.comparisonLabel,
                  key: const ValueKey('journey-hero-comparison'),
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? context.textPrimary
                        : AppColors.sunriseAmberDeep,
                    height: 1.35,
                  ),
                ),
                Text(
                  state.comparison == null
                      ? 'Jarak dihitung dari satu check-in ke check-in berikutnya.'
                      : 'Setara jarak perjalanan darat yang sudah kamu tempuh.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? context.textSecondary
                        : AppColors.sunriseAmberDeep,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
