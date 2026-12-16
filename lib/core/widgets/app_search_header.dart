import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';

class AppSearchHeader extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget searchBar;
  final bool lightEditorialStyle;

  const AppSearchHeader({
    super.key,
    this.title = 'Pencarian Wisata',
    this.showBack = false,
    this.onBack,
    required this.searchBar,
    this.lightEditorialStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    if (lightEditorialStyle) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: context.cardBg,
          statusBarIconBrightness:
              context.isDarkMode ? Brightness.light : Brightness.dark,
          statusBarBrightness:
              context.isDarkMode ? Brightness.dark : Brightness.light,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(bottom: BorderSide(color: context.dividerColor)),
          ),
          child: SafeArea(
            bottom: false,
            child: ResponsiveCenter(
              maxWidth: 1040,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (showBack) ...[
                        SearchBackButton(
                          padding: EdgeInsets.zero,
                          onPressed: onBack,
                          backgroundColor: context.pageBg,
                          iconColor: context.textPrimary,
                          isCircle: true,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: context.isDarkMode
                                ? context.textPrimary
                                : AppColors.navyDarkText,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  searchBar,
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.brandBlue,
      ),
      child: Container(
        color: AppColors.brandBlue,
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            maxWidth: 1040,
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.searchHorizontalPadding,
              10,
              AppDimensions.searchHorizontalPadding,
              16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Align(
                          alignment: Alignment.center,
                          child: showBack
                              ? SearchBackButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: onBack,
                                )
                              : const SizedBox(width: 40, height: 40),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            title,
                            style: GoogleFonts.poppins(
                              color: AppColors.cardWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 40, height: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                searchBar,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
