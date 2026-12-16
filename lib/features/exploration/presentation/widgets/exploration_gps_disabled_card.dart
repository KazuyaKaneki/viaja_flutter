import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ExplorationGpsDisabledCard extends StatelessWidget {
  const ExplorationGpsDisabledCard({
    super.key,
    required this.onEnableGpsTap,
    required this.onSettingsTap,
    required this.onRecommendationTap,
    this.totalDestinationsCount = 0,
    this.showBottomPill = true,
    this.regionName = 'Indonesia',
    this.recommendationName = 'Destinasi',
  });

  final VoidCallback onEnableGpsTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onRecommendationTap;
  final int totalDestinationsCount;
  final bool showBottomPill;

  /// Short name of the shown region, e.g. "Banyuwangi".
  final String regionName;

  /// Destination the recommendation button opens.
  final String recommendationName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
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
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.badgeRed.withValues(alpha: 0.16)
                            : AppColors.errorRedPastel,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.location_off_rounded,
                          size: 32,
                          color: AppColors.badgeRed,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: AppColors.rewardAmberDark,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Lokasi Dinonaktifkan',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Aktifkan sensor GPS untuk membuka rute rahasia, klaim ',
                    ),
                    TextSpan(
                      text: '+150 XP',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText,
                      ),
                    ),
                    const TextSpan(
                      text: ' waypoint terdekat, dan radar jelajah secara otomatis.',
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  key: const ValueKey('gps-disabled-enable-button'),
                  onPressed: onEnableGpsTap,
                  icon: const Icon(
                    Icons.navigation_rounded,
                    size: 16,
                    color: AppColors.cardWhite,
                  ),
                  label: Text(
                    'Aktifkan Lokasi Sekarang',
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
              const SizedBox(height: 8),
              InkWell(
                key: const ValueKey('gps-disabled-settings-button'),
                onTap: onSettingsTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        size: 15,
                        color: context.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Atur manual di Pengaturan',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            key: const ValueKey('recommendation-destination-pill'),
          onTap: onRecommendationTap,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: context.borderColor),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.near_me_rounded,
                  size: 14,
                  color: context.brandColor,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Lihat Rekomendasi di $recommendationName',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: context.textPrimary,
                ),
              ],
            ),
          ),
          ),
        ),
        if (showBottomPill) ...[
          const SizedBox(height: 16),
          Container(
            key: const ValueKey('gps-disabled-bottom-pill'),
            constraints: const BoxConstraints(maxWidth: 340),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: context.borderColor),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.travel_explore_rounded,
                  size: 20,
                  color: context.brandColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$totalDestinationsCount destinasi tersimpan di $regionName',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: 18,
                      color: context.isDarkMode
                          ? context.brandColor
                          : AppColors.brandBlueDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
