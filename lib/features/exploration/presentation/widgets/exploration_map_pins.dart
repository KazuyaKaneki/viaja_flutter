import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

class ExplorationUserMarker extends StatelessWidget {
  const ExplorationUserMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.brandBlue.withValues(alpha: 0.20),
            ),
            child: Center(
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandBlue,
                  border: Border.all(
                    color: AppColors.cardWhite,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExplorationCategoryMarker extends StatelessWidget {
  final ExplorationDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  const ExplorationCategoryMarker({
    super.key,
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (borderColor, iconData) = switch (destination.category) {
      ExplorationCategory.gunungAlam => (
          AppColors.successGreen,
          Icons.terrain_rounded,
        ),
      ExplorationCategory.wisataBudaya => (
          AppColors.rewardAmber,
          Icons.account_balance_rounded,
        ),
      ExplorationCategory.kuliner => (
          AppColors.streakOrange,
          Icons.restaurant_rounded,
        ),
      ExplorationCategory.bahari => (
          AppColors.infoCyan,
          Icons.water_rounded,
        ),
    };

    final size = isSelected ? 46.0 : 38.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor,
              width: isSelected ? 3.0 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? borderColor.withValues(alpha: 0.40)
                    : AppColors.shadowMedium,
                blurRadius: isSelected ? 10 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              iconData,
              size: isSelected ? 22 : 18,
              color: borderColor,
            ),
          ),
        ),
      ),
    );
  }
}

class ExplorationTrendingMarker extends StatelessWidget {
  final ExplorationDestination destination;
  final int rank;
  final bool isSelected;
  final VoidCallback onTap;

  const ExplorationTrendingMarker({
    super.key,
    required this.destination,
    required this.rank,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (LinearGradient gradient, Color badgeColor) = switch (rank) {
      1 => (AppColors.trendingFirstGradient, AppColors.trendingFirstStart),
      2 => (AppColors.trendingSecondGradient, AppColors.trendingSecondStart),
      _ => (AppColors.trendingThirdGradient, AppColors.trendingThirdStart),
    };

    final size = isSelected ? 48.0 : 42.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: gradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowMedium,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: destination.assetPath != null
                    ? Image.asset(
                        destination.assetPath!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.cardWhite,
                          child: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 18,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.cardWhite,
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 18,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.cardWhite,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '#$rank',
                  style: GoogleFonts.poppins(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExplorationMissionWaypointMarker extends StatelessWidget {
  const ExplorationMissionWaypointMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Center(
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: AppColors.mapPinMission,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.cardWhite,
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.flag_rounded,
              size: 14,
              color: AppColors.cardWhite,
            ),
          ),
        ),
      ),
    );
  }
}
