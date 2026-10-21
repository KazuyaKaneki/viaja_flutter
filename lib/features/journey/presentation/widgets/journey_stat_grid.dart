import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';

class JourneyStatGrid extends StatelessWidget {
  final JourneyState state;

  const JourneyStatGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _JourneyStatCard(
                  key: const ValueKey('journey-stat-destinations'),
                  icon: Icons.place_rounded,
                  value: AppNumberFormatter.formatThousands(
                    state.destinationsVisited,
                  ),
                  label: 'Destinasi dikunjungi',
                  highlighted: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _JourneyStatCard(
                  key: const ValueKey('journey-stat-provinces'),
                  icon: Icons.map_rounded,
                  value: '${state.provincesExplored}',
                  label: 'Provinsi dijelajahi',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _JourneyStatCard(
                  key: const ValueKey('journey-stat-checkins'),
                  icon: Icons.where_to_vote_rounded,
                  value: AppNumberFormatter.formatThousands(state.checkIns),
                  label: 'Check-in tercatat',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _JourneyStatCard(
                  key: const ValueKey('journey-stat-missions'),
                  icon: Icons.flag_rounded,
                  value: AppNumberFormatter.formatThousands(
                    state.completedMissions,
                  ),
                  label: 'Misi diselesaikan',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JourneyStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool highlighted;

  const _JourneyStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.statMintPastel : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted
              ? AppColors.journeyMintLight
              : AppColors.slateBorder,
        ),
        boxShadow: highlighted
            ? null
            : [
                BoxShadow(
                  color: AppColors.streakPrimaryBlue.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: highlighted
                      ? AppColors.cardWhite
                      : AppColors.statMintPastel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: AppColors.statMintIcon),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? AppColors.statMintText
                        : AppColors.slateTextDark,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
              color: highlighted
                  ? AppColors.statMintText
                  : AppColors.slateTextMuted,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
