import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class JourneyBottomBar extends StatelessWidget {
  final VoidCallback onExplore;

  const JourneyBottomBar({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        border: Border(top: BorderSide(color: AppColors.slateBorder)),
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          maxWidth: 560,
          padding: EdgeInsets.fromLTRB(
            ResponsiveLayout.horizontalPadding(context),
            12,
            ResponsiveLayout.horizontalPadding(context),
            16,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              key: const ValueKey('journey-explore-button'),
              onPressed: onExplore,
              icon: const Icon(Icons.explore_rounded, size: 20),
              label: Text(
                'Jelajahi Destinasi Baru',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coastalSkyDeep,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
