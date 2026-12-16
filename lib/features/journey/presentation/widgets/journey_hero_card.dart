import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';

class JourneyHeroCard extends StatelessWidget {
  final JourneyState state;

  const JourneyHeroCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? context.cardBg : AppColors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? context.borderColor : AppColors.coastalSkyBorder,
          width: 1.5,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.streakPrimaryBlue.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [_buildLabelPill(context), _buildWeeklyPill(context)],
          ),
          const SizedBox(height: 12),
          _buildTotal(context),
          const SizedBox(height: 12),
          _buildCoastalRouteTrack(context),
        ],
      ),
    );
  }

  Widget _buildLabelPill(BuildContext context) {
    final isDark = context.isDarkMode;
    final fg = isDark ? context.brandColor : AppColors.coastalNavy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? context.brandColor.withValues(alpha: 0.16)
            : AppColors.coastalSkyLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.route_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            'Total jarak tempuh',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyPill(BuildContext context) {
    final isDark = context.isDarkMode;
    final fg = isDark ? AppColors.rewardAmber : AppColors.sunriseAmberDeep;
    return Container(
      key: const ValueKey('journey-hero-weekly'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
            : AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_up_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            state.weeklyGainLabel,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotal(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            state.totalKmValue,
            key: const ValueKey('journey-hero-total'),
            style: GoogleFonts.poppins(
              fontSize: 46,
              fontWeight: FontWeight.w800,
              height: 1.05,
              color: context.isDarkMode
                  ? context.textPrimary
                  : AppColors.coastalNavy,
            ),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              'km',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.brandColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoastalRouteTrack(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      key: const ValueKey('journey-route-illustration'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? context.subtleBg : AppColors.coastalSkySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? context.borderColor : AppColors.coastalSkyBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _trackDot(
                context,
                size: 12,
                color: AppColors.coastalTeal,
                borderWidth: 2,
              ),
              const SizedBox(width: 6),
              _trackSegment(AppColors.coastalTeal),
              const SizedBox(width: 6),
              _trackDot(
                context,
                size: 10,
                color: AppColors.rewardAmber,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 6),
              _trackSegment(AppColors.coastalSkyMid),
              const SizedBox(width: 6),
              _trackDot(
                context,
                size: 10,
                color: AppColors.rewardAmber,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 6),
              _trackSegment(AppColors.streakPrimaryBlue),
              const SizedBox(width: 6),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.coastalCoral,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? context.cardBg : AppColors.white,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '0 km',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFF2DD4BF)
                      : AppColors.coastalTealText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ekspedisi Nusantara',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? context.textSecondary
                        : AppColors.coastalNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                state.totalKmLabel,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _trackDot(
    BuildContext context, {
    required double size,
    required Color color,
    required double borderWidth,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: context.isDarkMode ? context.cardBg : AppColors.white,
          width: borderWidth,
        ),
      ),
    );
  }

  Widget _trackSegment(Color color) {
    return Expanded(
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
