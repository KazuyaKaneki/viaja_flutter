import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/data/category_visuals.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

class ExplorationUserMarker extends StatelessWidget {
  final VoidCallback? onTap;

  const ExplorationUserMarker({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
             color: Colors.transparent,
             child: InkWell(
               customBorder: const CircleBorder(),
               onTap: onTap ?? () {},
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
                  border: Border.all(color: AppColors.cardWhite, width: 2.5),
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
             ),
           );
  }
}

/// Category pin visual style (ring color + icon) delegating to [resolveCategoryVisual]
/// so map pins and filter pickers always stay aligned across all 15 categories.
class ExplorationCategoryPinStyle {
  final Color color;
  final IconData icon;

  const ExplorationCategoryPinStyle({
    required this.color,
    required this.icon,
  });

  static ExplorationCategoryPinStyle resolve(
    ExplorationDestination destination,
  ) {
    final visual = resolveCategoryVisual(destination.displayCategory);
    return ExplorationCategoryPinStyle(
      color: visual.color,
      icon: visual.icon,
    );
  }
}

class ExplorationCategoryMarker extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    var iconName = destination.categoryIcon;
    var hexColor = destination.categoryHexColor;
    if ((iconName == null || iconName.isEmpty) ||
        (hexColor == null || hexColor.isEmpty)) {
      final categories =
          ref.watch(publicCategoriesProvider).asData?.value ??
          const <DestinationCategory>[];
      final targetName = destination.displayCategory.trim().toLowerCase();
      if (targetName.isNotEmpty) {
        for (final cat in categories) {
          if (cat.name.trim().toLowerCase() == targetName) {
            iconName ??= cat.icon;
            hexColor ??= cat.hexColor;
            break;
          }
        }
      }
    }
    final fallbackStyle = ExplorationCategoryPinStyle.resolve(destination);
    final borderColor = CategoryVisuals.colorFromHex(
      hexColor,
      fallback: fallbackStyle.color,
    );
    final iconData = CategoryVisuals.iconFor(
      iconName,
      fallback: fallbackStyle.icon,
    );

    final size = isSelected ? 46.0 : 38.0;

    return Material(
             color: Colors.transparent,
             child: InkWell(
               customBorder: const CircleBorder(),
               onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: context.cardBg,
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

    return Material(
             color: Colors.transparent,
             child: InkWell(
               customBorder: const CircleBorder(),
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
                    ? Image(
                        image: destinationImageProvider(destination.assetPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: context.cardBg,
                          child: Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 18,
                              color: context.textMuted,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        color: context.cardBg,
                        child: Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 18,
                            color: context.textMuted,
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
                  border: Border.all(color: AppColors.cardWhite, width: 1.5),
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
             ),
           );
  }
}

class ExplorationMissionWaypointMarker extends StatelessWidget {
  final VoidCallback? onTap;

  const ExplorationMissionWaypointMarker({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
             color: Colors.transparent,
             child: InkWell(
               customBorder: const CircleBorder(),
               onTap: onTap ?? () {},
      child: Center(
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: AppColors.mapPinMission,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardWhite, width: 2.0),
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
             ),
           );
  }
}

class ExplorationCheckInRadius {
  const ExplorationCheckInRadius._();

  static const double radiusMeters = 100;
  static const double minLabelDiameter = 40;

  static LatLng topEdge(LatLng center) {
    return const Distance(roundResult: false).offset(center, radiusMeters, 0);
  }

  static double screenDiameter(MapCamera camera, LatLng center) {
    final centerOffset = camera.getOffsetFromOrigin(center);
    final edgeOffset = camera.getOffsetFromOrigin(topEdge(center));
    return (centerOffset - edgeOffset).distance * 2;
  }

  static CircleMarker circle(LatLng center) {
    return CircleMarker(
      key: const ValueKey('check-in-radius-circle'),
      point: center,
      radius: radiusMeters,
      useRadiusInMeter: true,
      color: AppColors.successGreen.withValues(alpha: 0.12),
      borderColor: AppColors.successGreen,
      borderStrokeWidth: 2,
    );
  }

  static Widget circleLayer(LatLng center, {Key? key}) {
    return CircleLayer(
      key: key ?? const ValueKey('check-in-radius-layer'),
      circles: [circle(center)],
    );
  }
}

class ExplorationCheckInRadiusLabelLayer extends StatelessWidget {
  final LatLng center;
  final Key? labelKey;

  const ExplorationCheckInRadiusLabelLayer({
    super.key,
    required this.center,
    this.labelKey,
  });

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final diameter = ExplorationCheckInRadius.screenDiameter(camera, center);
    if (diameter < ExplorationCheckInRadius.minLabelDiameter) {
      return const SizedBox.shrink();
    }
    return MarkerLayer(
      markers: [
        Marker(
          point: ExplorationCheckInRadius.topEdge(center),
          width: 280,
          height: 22,
          alignment: Alignment.center,
          child: IgnorePointer(
            child: Center(child: ExplorationCheckInRadiusLabel(key: labelKey)),
          ),
        ),
      ],
    );
  }
}

class ExplorationCheckInRadiusLabel extends StatelessWidget {
  const ExplorationCheckInRadiusLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.successGreen, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.successGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              'Radius check-in 100 m',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: context.isDarkMode
                    ? const Color(0xFF4ADE80)
                    : AppColors.successGreenDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
