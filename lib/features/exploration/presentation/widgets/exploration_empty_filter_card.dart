import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ExplorationEmptyFilterCard extends StatelessWidget {
  const ExplorationEmptyFilterCard({
    super.key,
    required this.onResetTap,
    this.onExpandRadiusTap,
    this.currentRadiusKm,
    required this.onRecommendationTap,
    this.recommendationName,
    this.searchQuery = '',
    this.onClearSearchTap,
    this.otherRegionCount = 0,
    this.onShowOtherRegionTap,
  });

  /// Matches of [searchQuery] outside the current region.
  final int otherRegionCount;
  final VoidCallback? onShowOtherRegionTap;

  /// Kata yang sedang dicari; bila terisi, pesannya soal pencarian.
  final String searchQuery;
  final VoidCallback? onClearSearchTap;

  final VoidCallback onResetTap;
  final VoidCallback? onExpandRadiusTap;
  final double? currentRadiusKm;
  final VoidCallback onRecommendationTap;

  /// The destination the recommendation opens; null hides the shortcut.
  final String? recommendationName;

  @override
  Widget build(BuildContext context) {
    final radiusDiff = currentRadiusKm == null
        ? 0
        : (20.0 - currentRadiusKm!).round();
    final canExpand = radiusDiff > 0 && onExpandRadiusTap != null;
    final query = searchQuery.trim();
    final isSearch = query.isNotEmpty && onClearSearchTap != null;
    final isElsewhere =
        isSearch && otherRegionCount > 0 && onShowOtherRegionTap != null;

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
                            ? context.brandColor.withValues(alpha: 0.16)
                            : AppColors.brandBluePastel,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.travel_explore_rounded,
                          size: 34,
                          color: context.brandColor,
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
                            Icons.search_rounded,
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
                isElsewhere
                    ? 'Tidak ada "$query" di sekitar sini'
                    : isSearch
                    ? 'Tidak ada hasil untuk "$query"'
                    : 'Tidak ada destinasi untuk filter ini',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isElsewhere
                    ? '$otherRegionCount tempat yang cocok ada di wilayah lain.'
                    : isSearch
                    ? 'Periksa ejaan atau coba kata kunci lain. Filter yang aktif juga bisa menyembunyikan hasil.'
                    : 'Coba ubah filter kategori, perluas radius pencarian, atau reset filter untuk menjelajahi keajaiban budaya di sekitarmu.',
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
                  key: const ValueKey('empty-filter-reset-button'),
                  onPressed: isElsewhere
                      ? onShowOtherRegionTap
                      : isSearch
                      ? onClearSearchTap
                      : onResetTap,
                  icon: Icon(
                    isElsewhere
                        ? Icons.list_rounded
                        : isSearch
                        ? Icons.close_rounded
                        : Icons.restart_alt_rounded,
                    size: 16,
                    color: AppColors.cardWhite,
                  ),
                  label: Text(
                    isElsewhere
                        ? 'Lihat di Wilayah Lain'
                        : isSearch
                        ? 'Hapus Pencarian'
                        : 'Reset Semua Filter',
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
              if (canExpand) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    key: const ValueKey('empty-filter-expand-radius-button'),
                    onPressed: onExpandRadiusTap,
                    icon: Icon(
                      Icons.radar_rounded,
                      size: 16,
                      color: context.brandColor,
                    ),
                    label: Text(
                      'Perluas Radius (+$radiusDiff km)',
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
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.military_tech_outlined,
                    size: 16,
                    color: AppColors.rewardAmberDark,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: context.textSecondary,
                        ),
                        children: [
                          const TextSpan(text: 'Dapatkan '),
                          TextSpan(
                            text: '+150 XP',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber
                                  : AppColors.rewardAmberText,
                            ),
                          ),
                          const TextSpan(text: ' saat temukan spot baru!'),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (recommendationName != null) ...[
          const SizedBox(height: 16),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              key: const ValueKey('empty-filter-recommendation-pill'),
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
        ],
      ],
    );
  }
}
