import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class LeagueSheetHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onInfo;

  const LeagueSheetHeader({
    super.key,
    required this.onBack,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 28,
          color: AppColors.brandBlue,
          alignment: Alignment.center,
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.brandBlue,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandBlue.withValues(alpha: 0.2),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _HeaderButton(
                key: const ValueKey('league-sheet-back'),
                icon: Icons.chevron_left_rounded,
                tooltip: 'Kembali',
                onTap: onBack,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Liga',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      'Minggu ini',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.cardWhite.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderButton(
                key: const ValueKey('league-sheet-info'),
                icon: Icons.info_outline_rounded,
                tooltip: 'Aturan Liga',
                onTap: onInfo,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: context.isDarkMode ? context.elevatedBg : AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: context.brandColor, size: 24),
          ),
        ),
      ),
    );
  }
}
