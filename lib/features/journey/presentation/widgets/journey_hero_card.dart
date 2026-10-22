import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_route_illustration.dart';

class JourneyHeroCard extends StatelessWidget {
  final JourneyState state;

  const JourneyHeroCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: AppColors.journeyHeroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.successGreen.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [_buildLabelPill(), _buildWeeklyPill()],
          ),
          const SizedBox(height: 10),
          _buildTotal(),
          const SizedBox(height: 4),
          const JourneyRouteIllustration(height: 92),
          const SizedBox(height: 12),
          _buildComparisonBox(),
        ],
      ),
    );
  }

  Widget _buildLabelPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.route_rounded,
            size: 14,
            color: AppColors.journeyForestText,
          ),
          const SizedBox(width: 4),
          Text(
            'Total jarak tempuh',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.journeyForestText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyPill() {
    return Container(
      key: const ValueKey('journey-hero-weekly'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.journeyForestText.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.trending_up_rounded,
            size: 14,
            color: AppColors.white,
          ),
          const SizedBox(width: 4),
          Text(
            state.weeklyGainLabel,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotal() {
    final numberStyle = GoogleFonts.poppins(
      fontSize: 56,
      fontWeight: FontWeight.w800,
      height: 1.05,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Stack(
            children: [
              Text(
                state.totalKmValue,
                style: numberStyle.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 6
                    ..strokeJoin = StrokeJoin.round
                    ..color = AppColors.successGreenDark,
                  shadows: [
                    Shadow(
                      color: AppColors.journeyForestText.withValues(
                        alpha: 0.35,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              Text(
                state.totalKmValue,
                key: const ValueKey('journey-hero-total'),
                style: numberStyle.copyWith(color: AppColors.white),
              ),
            ],
          ),
          const SizedBox(width: 6),
          Text(
            'km',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.journeyForestText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.journeyForestText.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.statMintPastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_car_filled_rounded,
              size: 20,
              color: AppColors.statMintIcon,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.comparisonLabel,
                  key: const ValueKey('journey-hero-comparison'),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.statMintText,
                    height: 1.3,
                  ),
                ),
                Text(
                  'Setara jarak perjalanan darat yang sudah kamu tempuh.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.streakBodyText,
                    height: 1.4,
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
