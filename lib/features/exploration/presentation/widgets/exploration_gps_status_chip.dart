import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ExplorationGpsStatusChip extends StatelessWidget {
  const ExplorationGpsStatusChip({
    super.key,
    this.isGpsEnabled = true,
    this.isAtLocation = false,
    this.radiusKm,
    this.accuracyMeters = 5,
    this.isEstimatedPosition = false,
    this.isDemoPosition = false,
  });

  final bool isGpsEnabled;
  final bool isAtLocation;
  final double? radiusKm;
  final double? accuracyMeters;

  /// True while no live GPS fix is available and distances use the last
  /// known or simulated position.
  final bool isEstimatedPosition;

  /// True while the debug demo position replaces the real GPS fix.
  final bool isDemoPosition;

  static const String estimatedLabel = 'Posisi perkiraan · mencari GPS';

  @override
  Widget build(BuildContext context) {
    if (!isGpsEnabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const ValueKey('exploration-gps-disabled-chip'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.textMuted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'GPS mati · Menggunakan area default',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.location_off_outlined,
                  size: 14,
                  color: context.textMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('exploration-radius-chip'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.radar_rounded,
                  size: 14,
                  color: context.brandColor,
                ),
                const SizedBox(width: 6),
                Text(
                  radiusKm == null ? 'Jarak: Bebas' : 'Radius: ${radiusKm!.round()} km',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final backgroundColor = isAtLocation
        ? (context.isDarkMode
            ? AppColors.successGreen.withValues(alpha: 0.20)
            : AppColors.successGreenPastel)
        : context.cardBg;
    final textColor = isAtLocation
        ? (context.isDarkMode
            ? const Color(0xFF4ADE80)
            : AppColors.successGreenDark)
        : context.textPrimary;
    final accuracy = accuracyMeters;
    final accuracyText = accuracy == null
        ? 'akurasi -'
        : 'akurasi ${accuracy.round()} m';
    final textLabel = isEstimatedPosition
        ? estimatedLabel
        : isAtLocation
        ? 'Di lokasi · $accuracyText'
        : isDemoPosition
        ? 'Posisi demo · $accuracyText'
        : 'GPS aktif · $accuracyText';

    return Container(
      key: const ValueKey('exploration-gps-active-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isEstimatedPosition
                  ? AppColors.rewardAmber
                  : AppColors.successGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              textLabel,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
