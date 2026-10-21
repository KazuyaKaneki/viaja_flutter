import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';

const String missionFocusPrefix = 'mission:';

String missionFocusId(String destinationId) =>
    '$missionFocusPrefix$destinationId';

String? missionDestinationIdFromFocus(String? focusId) {
  if (focusId == null || !focusId.startsWith(missionFocusPrefix)) return null;
  return focusId.substring(missionFocusPrefix.length);
}

final explorationMissionPinDestinationsProvider =
    Provider<List<CatalogDestination>>((ref) {
      final repository = ref.watch(explorationRepositoryProvider);
      return List.unmodifiable(
        DestinationCatalog.all.where(
          (d) =>
              d.mission != null && repository.getDestinationById(d.id) == null,
        ),
      );
    });

class ExplorationMissionPinNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String destinationId) => state = destinationId;

  void clear() => state = null;
}

final explorationSelectedMissionPinProvider =
    NotifierProvider<ExplorationMissionPinNotifier, String?>(
      ExplorationMissionPinNotifier.new,
    );

MissionBadgeReward missionPinBadge(CatalogDestination destination) {
  final mission = destination.mission!;
  return MissionBadgeCatalog.forMission(
    missionId: mission.id,
    title: mission.title,
    xpReward: mission.xpReward,
  );
}

class ExplorationMissionPins {
  const ExplorationMissionPins._();

  static LatLng pointOf(CatalogDestination destination) =>
      LatLng(destination.latitude, destination.longitude);

  static List<Marker> markers({
    required List<CatalogDestination> destinations,
    required String? selectedId,
    required ValueChanged<CatalogDestination> onTap,
  }) {
    return [
      for (final destination in destinations)
        Marker(
          key: ValueKey('mission-pin-${destination.id}'),
          point: pointOf(destination),
          width: 120,
          height: 70,
          alignment: Alignment.bottomCenter,
          child: ExplorationMissionPinMarker(
            destination: destination,
            isSelected: destination.id == selectedId,
            onTap: () => onTap(destination),
          ),
        ),
    ];
  }
}

class ExplorationMissionPinMarker extends StatelessWidget {
  final CatalogDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  const ExplorationMissionPinMarker({
    super.key,
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final showLabel = ExplorationPinZoom.showsLabel(context);
    return Semantics(
      button: true,
      label: 'Misi ${destination.mission!.title} di ${destination.name}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.translucent,
        child: ExplorationZoomScaledPin(
          anchor: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.15 : 1,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.mapPinMission,
                      width: 2.5,
                    ),
                  ),
                  child: MissionBadgeMedallion(
                    badge: missionPinBadge(destination),
                    size: 36,
                  ),
                ),
              ),
              if (showLabel) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mapPinMission,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Misi ${destination.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ExplorationMissionPinCard extends StatelessWidget {
  final CatalogDestination destination;
  final VoidCallback onClose;
  final VoidCallback onOpenDetail;

  const ExplorationMissionPinCard({
    super.key,
    required this.destination,
    required this.onClose,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final mission = destination.mission!;
    return Container(
      key: const ValueKey('exploration-mission-pin-card'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AppColors.destinationMissionGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  destination.imagePath,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => Container(
                    width: 56,
                    height: 56,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${destination.name} · ${destination.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: AppColors.cardWhite.withValues(alpha: 0.85),
                      ),
                    ),
                    Text(
                      mission.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      '${mission.waypointCount} waypoint · +${AppNumberFormatter.formatThousands(mission.xpReward)} XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('exploration-mission-pin-close'),
                onPressed: onClose,
                tooltip: 'Tutup',
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.cardWhite,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MissionBadgeStrip(
            badge: missionPinBadge(destination),
            isEarned: false,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              key: const ValueKey('exploration-mission-pin-detail'),
              onPressed: onOpenDetail,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.cardWhite,
                foregroundColor: AppColors.brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.info_outline_rounded, size: 18),
              label: Text(
                'Lihat Detail Destinasi',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
