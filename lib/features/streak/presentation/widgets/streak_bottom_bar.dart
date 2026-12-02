import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        border: Border(top: BorderSide(color: AppColors.slateBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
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
                    backgroundColor: AppColors.coastalSkyDeep,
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
                        color: AppColors.coastalSkyDeep,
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
