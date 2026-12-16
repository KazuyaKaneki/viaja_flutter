import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class StreakBottomBar extends StatelessWidget {
  final VoidCallback onCompleteMission;
  final VoidCallback onFindDestination;

  const StreakBottomBar({
    super.key,
    required this.onCompleteMission,
    required this.onFindDestination,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border(top: BorderSide(color: context.borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          maxWidth: 720,
          padding: EdgeInsets.fromLTRB(
            ResponsiveLayout.horizontalPadding(context),
            12,
            ResponsiveLayout.horizontalPadding(context),
            16,
          ),
          child: ResponsiveLayout.isTabletOrDesktop(context)
              ? Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          key: const ValueKey(
                            'streak-find-destination-button',
                          ),
                          onPressed: onFindDestination,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.brandColor,
                            side: BorderSide(
                              color: isDark
                                  ? context.borderColor
                                  : AppColors.coastalSkyBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Cari destinasi terdekat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          key: const ValueKey(
                            'streak-complete-mission-button',
                          ),
                          onPressed: onCompleteMission,
                          icon: const Icon(Icons.flag_outlined, size: 18),
                          label: Text(
                            'Selesaikan Misi Harian',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.brandBlue
                                : AppColors.coastalSkyDeep,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        key: const ValueKey('streak-complete-mission-button'),
                        onPressed: onCompleteMission,
                        icon: const Icon(Icons.flag_outlined, size: 18),
                        label: Text(
                          'Selesaikan Misi Harian',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? AppColors.brandBlue
                              : AppColors.coastalSkyDeep,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: InkWell(
                        key: const ValueKey('streak-find-destination-button'),
                        onTap: onFindDestination,
                        borderRadius: BorderRadius.circular(12),
                        child: Center(
                          child: Text(
                            'Cari destinasi terdekat',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.brandColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
