import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class JourneyAppBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onShare;

  const JourneyAppBar({super.key, required this.onBack, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Container(
        color: context.isDarkMode
            ? const Color(0xFF0A2540)
            : AppColors.coastalSkyDeep,
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            maxWidth: 1080,
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              6,
              ResponsiveLayout.horizontalPadding(context),
              12,
            ),
            child: Row(
              children: [
                _JourneyAppBarButton(
                  key: const ValueKey('journey-back-button'),
                  icon: Icons.chevron_left_rounded,
                  iconSize: 24,
                  tooltip: 'Kembali',
                  onTap: onBack,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Jarak Tempuh',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Jejak perjalananmu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white.withValues(alpha: 0.92),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _JourneyAppBarButton(
                  key: const ValueKey('journey-share-button'),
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
    );
  }
}

class _JourneyAppBarButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  const _JourneyAppBarButton({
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
        color: context.isDarkMode ? context.elevatedBg : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              color: context.isDarkMode
                  ? context.brandColor
                  : AppColors.coastalSkyDeep,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}
