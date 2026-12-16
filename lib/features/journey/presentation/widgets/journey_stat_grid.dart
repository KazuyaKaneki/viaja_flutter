import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';

class JourneyStatGrid extends StatelessWidget {
  final JourneyState state;

  const JourneyStatGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? context.borderColor : AppColors.coastalSkyBorder,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.streakPrimaryBlue.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _MetricCell(
              key: const ValueKey('journey-stat-destinations'),
              icon: Icons.location_on_rounded,
              iconColor: AppColors.coastalTeal,
              tileColor: AppColors.coastalTealPastel,
              value: AppNumberFormatter.formatThousands(
                state.destinationsVisited,
              ),
              label: 'Destinasi',
            ),
          ),
          _divider(context),
          Expanded(
            child: _MetricCell(
              key: const ValueKey('journey-stat-provinces'),
              icon: Icons.map_rounded,
              iconColor: AppColors.streakPrimaryBlue,
              tileColor: AppColors.coastalSkyLight,
              value: '${state.provincesExplored}',
              label: 'Provinsi',
            ),
          ),
          _divider(context),
          Expanded(
            child: _MetricCell(
              key: const ValueKey('journey-stat-checkins'),
              icon: Icons.where_to_vote_rounded,
              iconColor: AppColors.coastalCoral,
              tileColor: AppColors.coastalCoralPastel,
              value: AppNumberFormatter.formatThousands(state.checkIns),
              label: 'Check-in',
            ),
          ),
          _divider(context),
          Expanded(
            child: _MetricCell(
              key: const ValueKey('journey-stat-missions'),
              icon: Icons.flag_rounded,
              iconColor: AppColors.rewardAmberDark,
              tileColor: AppColors.rewardAmberPastel,
              value: AppNumberFormatter.formatThousands(
                state.completedMissions,
              ),
              label: 'Misi',
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) {
    return Container(width: 1, height: 42, color: context.borderColor);
  }
}

class _MetricCell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color tileColor;
  final String value;
  final String label;

  const _MetricCell({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.tileColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? iconColor.withValues(alpha: 0.16)
                  : tileColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
