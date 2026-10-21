import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class StreakAppBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onShare;

  const StreakAppBar({super.key, required this.onBack, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.streakPrimaryBlue,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.streakPrimaryBlue.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 62,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _StreakAppBarButton(
                    key: const ValueKey('streak-back-button'),
                    icon: Icons.chevron_left_rounded,
                    iconSize: 26,
                    tooltip: 'Kembali',
                    onTap: onBack,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Streak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                            height: 1.3,
                          ),
                        ),
                        Text(
                          'Jaga apimu tetap menyala',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.white.withValues(alpha: 0.8),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StreakAppBarButton(
                    key: const ValueKey('streak-share-button'),
                    icon: Icons.share_rounded,
                    iconSize: 20,
                    tooltip: 'Bagikan',
                    onTap: onShare,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakAppBarButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  const _StreakAppBarButton({
    super.key,
    required this.icon,
    required this.iconSize,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              color: AppColors.streakPrimaryBlue,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}
