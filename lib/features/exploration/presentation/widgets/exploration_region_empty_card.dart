import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ExplorationRegionEmptyCard extends StatelessWidget {
  final String regionName;
  final VoidCallback onBackToCoveredRegion;
  final VoidCallback onChangeRegion;

  /// Wording for a searched place instead of a region (all three go
  /// together); null keeps the region texts.
  final String? title;
  final String? message;
  final String? backLabel;

  const ExplorationRegionEmptyCard({
    super.key,
    required this.regionName,
    required this.onBackToCoveredRegion,
    required this.onChangeRegion,
    this.title,
    this.message,
    this.backLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('exploration-region-empty-card'),
      constraints: const BoxConstraints(maxWidth: 340),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.map_outlined,
                size: 32,
                color: context.brandColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title ?? 'Belum ada destinasi di $regionName',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message ??
                'Destinasi eksplorasi di wilayah ini sedang dikurasi. Pilih wilayah lain yang tersedia.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              key: const ValueKey('region-empty-back-button'),
              onPressed: onBackToCoveredRegion,
              icon: const Icon(
                Icons.location_on_rounded,
                size: 16,
                color: AppColors.cardWhite,
              ),
              label: Text(
                backLabel ?? 'Pilih Wilayah Lain',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              key: const ValueKey('region-empty-change-button'),
              onPressed: onChangeRegion,
              icon: Icon(
                Icons.swap_horiz_rounded,
                size: 16,
                color: context.brandColor,
              ),
              label: Text(
                'Pilih Wilayah Lain',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.brandColor,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
