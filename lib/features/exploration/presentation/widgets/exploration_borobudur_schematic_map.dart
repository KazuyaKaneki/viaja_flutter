import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';

class ExplorationBorobudurSchematicMap extends ConsumerStatefulWidget {
  final List<ExplorationWaypointTask> waypoints;
  final int currentWaypointIndex;
  final Set<String> completedWaypointIds;
  final VoidCallback onArriveWaypoint;
  final VoidCallback onOpenWaypointList;
  final VoidCallback? onMyLocationTap;
  final VoidCallback? onLayersTap;
  final void Function(TapPosition, LatLng)? onMapTap;

  const ExplorationBorobudurSchematicMap({
    super.key,
    required this.waypoints,
    required this.currentWaypointIndex,
    required this.completedWaypointIds,
    required this.onArriveWaypoint,
    required this.onOpenWaypointList,
    this.onMyLocationTap,
    this.onLayersTap,
    this.onMapTap,
  });

  @override
  ConsumerState<ExplorationBorobudurSchematicMap> createState() =>
      _ExplorationBorobudurSchematicMapState();
}

class _ExplorationBorobudurSchematicMapState
    extends ConsumerState<ExplorationBorobudurSchematicMap> {
  late final MapController _mapController;

  static const LatLng _borobudurCenter = LatLng(-7.607874, 110.203751);

  LatLng? _currentUserLocation(UserLocationState location) {
    final demoFix = location.demoFix;
    if (demoFix != null) return demoFix.latLng;

    final fix = location.fix;
    if (fix == null || !fix.isLive || fix.isMocked) return null;
    if (DateTime.now().difference(fix.timestamp) >
        UserLocationState.maxFixAge) {
      return null;
    }
    return fix.latLng;
  }

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  void _handleMyLocation() {
    if (widget.onMyLocationTap != null) {
      widget.onMyLocationTap!();
      return;
    }
    final location = _currentUserLocation(ref.read(userLocationProvider));
    if (location != null) _mapController.move(location, 16.8);
  }

  @override
  Widget build(BuildContext context) {
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    final userLocation = _currentUserLocation(ref.watch(userLocationProvider));

    final polylines = <Polyline>[];
    for (int i = 0; i < widget.waypoints.length - 1; i++) {
      final p1 = LatLng(
        widget.waypoints[i].latitude,
        widget.waypoints[i].longitude,
      );
      final p2 = LatLng(
        widget.waypoints[i + 1].latitude,
        widget.waypoints[i + 1].longitude,
      );
      final bool isP1Done = widget.completedWaypointIds.contains(
        widget.waypoints[i].id,
      );
      final bool isP2Done = widget.completedWaypointIds.contains(
        widget.waypoints[i + 1].id,
      );
      final bool isCurrentLeading =
          (isP1Done && (widget.currentWaypointIndex == i + 1)) ||
          (i == 0 && widget.currentWaypointIndex == 0);

      if (isP1Done && isP2Done) {
        polylines.add(
          Polyline(
            points: [p1, p2],
            color: AppColors.successGreen,
            strokeWidth: 4.0,
          ),
        );
      } else if (isCurrentLeading) {
        polylines.add(
          Polyline(
            points: [p1, p2],
            color: AppColors.brandBlue,
            strokeWidth: 4.0,
          ),
        );
      } else {
        polylines.add(
          Polyline(
            points: [p1, p2],
            color: AppColors.slateBorder,
            strokeWidth: 3.0,
          ),
        );
      }
    }

    final markers = <Marker>[];
    for (final wp in widget.waypoints) {
      final isCompleted = widget.completedWaypointIds.contains(wp.id);
      final isActive =
          widget.currentWaypointIndex == (wp.number - 1) && !isCompleted;

      markers.add(
        Marker(
          point: LatLng(wp.latitude, wp.longitude),
          width: 90,
          height: 100,
          alignment: Alignment.center,
          child: Column(
            key: ValueKey('mission-schematic-waypoint-marker-${wp.number}'),
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isActive)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    key: const ValueKey('active-waypoint-distance-pill'),
                  onTap: widget.onArriveWaypoint,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.slateTextDark,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowMedium,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      wp.distanceText,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                  ),
                ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  key: isActive
                    ? ValueKey('active-waypoint-marker-${wp.number}')
                    : null,
                onTap: isActive ? widget.onArriveWaypoint : null,
                child: isCompleted
                    ? Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.successGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite,
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowLight,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.cardWhite,
                          size: 18,
                        ),
                      )
                    : isActive
                    ? Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.missionPurple,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite,
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowMedium,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.flag_rounded,
                          color: AppColors.cardWhite,
                          size: 18,
                        ),
                      )
                    : Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.slateDivider,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.slateTextMuted,
                          size: 14,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.slateBorderLight),
                ),
                child: Text(
                  'WP #${wp.number}',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isActive
                        ? AppColors.missionPurpleText
                        : isCompleted
                        ? AppColors.successGreenText
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (userLocation != null) {
      markers.add(
        Marker(
          key: const ValueKey('mission-user-location-marker'),
          point: userLocation,
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: ExplorationUserMarker(onTap: _handleMyLocation),
        ),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _borobudurCenter,
              initialZoom: 16.8,
              minZoom: 13.0,
              maxZoom: 19.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (tapPosition, point) {
                widget.onMapTap?.call(tapPosition, point);
              },
            ),
            children: [
              tileLayerBuilder(context),
              PolylineLayer(polylines: polylines),
              MarkerLayer(markers: markers),
            ],
          ),
        ),
        Positioned(
          left: 16,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slateBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '● GPS ±3 m',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.slateBorderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 3,
                      color: AppColors.slateTextDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '50 m',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          top: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMapControlButton(
                key: const ValueKey('schematic-my-location-button'),
                icon: Icons.my_location_rounded,
                onTap: _handleMyLocation,
              ),
              const SizedBox(height: 8),
              _buildMapControlButton(
                key: const ValueKey('schematic-layers-button'),
                icon: Icons.layers_rounded,
                onTap: widget.onLayersTap ?? () {},
              ),
              const SizedBox(height: 8),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildMapControlButton(
                    key: const ValueKey('active-mission-waypoint-list-button'),
                    icon: Icons.format_list_bulleted_rounded,
                    onTap: widget.onOpenWaypointList,
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.missionPurple,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${widget.currentWaypointIndex + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapControlButton({
    Key? key,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      key: key,
      color: AppColors.cardWhite,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.shadowLight,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppColors.slateTextDark),
        ),
      ),
    );
  }
}
