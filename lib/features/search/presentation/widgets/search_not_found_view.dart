import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class SearchNotFoundView extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onSeePopular;
  final List<String> popularKeywords;
  final ValueChanged<String> onSelectKeyword;

  const SearchNotFoundView({
    super.key,
    required this.onReset,
    required this.onSeePopular,
    required this.popularKeywords,
    required this.onSelectKeyword,
  });

  (Color, Color, Color) _chipColorsFor(String keyword) {
    final lower = keyword.toLowerCase();
    if (lower.contains('borobudur')) {
      return (
        AppColors.rewardAmberPastel,
        AppColors.rewardAmberText,
        AppColors.rewardAmberBorder,
      );
    }
    if (lower.contains('kuta') || lower.contains('pantai')) {
      return (
        AppColors.infoCyanPastel,
        AppColors.infoCyanDark,
        AppColors.infoCyan.withValues(alpha: 0.35),
      );
    }
    if (lower.contains('bromo')) {
      return (
        AppColors.streakOrangePastel,
        AppColors.streakOrangeText,
        AppColors.streakOrange.withValues(alpha: 0.35),
      );
    }
    return (
      AppColors.brandBluePastel,
      AppColors.brandBlueDark,
      AppColors.brandBlue.withValues(alpha: 0.35),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        SvgPicture.asset(
          'assets/svg/search_not_found.svg',
          width: 170,
          height: 170,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.infoCyanPastel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.infoCyan.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.travel_explore_rounded,
                color: AppColors.infoCyanDark,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                'HASIL TIDAK DITEMUKAN',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.infoCyanDark,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Destinasi tidak ditemukan',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Coba kata kunci lain atau ubah filter pencarianmu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: Material(
            color: AppColors.brandBluePastel,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onReset,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brandBlue,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.brandBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reset Filter',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: onSeePopular,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lihat Destinasi Populer',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.streakOrange,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.streakOrange,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.trending_up_rounded,
              color: AppColors.streakOrange,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              'Pencarian Populer',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.slateTextDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: popularKeywords.map((keyword) {
            final (bgColor, textColor, borderColor) = _chipColorsFor(keyword);
            return Material(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => onSelectKeyword(keyword),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Text(
                    keyword,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
