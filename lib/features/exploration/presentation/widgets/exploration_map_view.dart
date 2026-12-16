import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/map/viaja_map_limits.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_event_pin_provider.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_event_pins.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';

const LatLng simulatedUserLocation = LatLng(
  DestinationCatalog.simulatedUserLatitude,
  DestinationCatalog.simulatedUserLongitude,
);

class ExplorationMapView extends ConsumerStatefulWidget {
  static const double initialMapZoom = 15.0;

  final MapController? mapController;
  final ValueChanged<ExplorationDestination>? onDestinationSelected;
  final bool showAttribution;
  final bool? isAtLocation;

  const ExplorationMapView({
    super.key,
    this.mapController,
    this.onDestinationSelected,
    this.showAttribution = true,
    this.isAtLocation,
  });

  @override
  ConsumerState<ExplorationMapView> createState() => _ExplorationMapViewState();
}

class _ExplorationMapViewState extends ConsumerState<ExplorationMapView> {
  late final MapController _mapController;
  bool _userMovedMap = false;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
  }

  void _handlePinTap(
    ExplorationViewModel viewModel,
    ExplorationDestination destination,
  ) {
    if (widget.onDestinationSelected != null) {
      widget.onDestinationSelected!.call(destination);
    } else {
      final current = ref.read(explorationViewModelProvider);
      if (current.isCompactSheetOpen ||
          current.selectedDestination?.id == destination.id) {
        viewModel.openDetailSheet(destination);
      } else {
        viewModel.selectDestination(destination, openSheet: false);
      }
      try {
        final currentZoom = _mapController.camera.zoom;
        _mapController.move(
          LatLng(destination.latitude, destination.longitude),
          currentZoom,
        );
      } catch (_) {
        _mapController.move(
          LatLng(destination.latitude, destination.longitude),
          ExplorationMapView.initialMapZoom,
        );
      }
    }
  }

  void _centerOnUser(LatLng userLocation) {
    try {
      _mapController.move(userLocation, _mapController.camera.zoom);
    } catch (_) {
      _mapController.move(userLocation, ExplorationMapView.initialMapZoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    final debugState = ref.watch(explorationDebugProvider);

    // Follow the first live GPS fix once, unless the user already panned.
    ref.listen<bool>(
      userLocationProvider.select((s) => s.fix?.isLive ?? false),
      (previous, next) {
        if (next && previous != true && !_userMovedMap) {
          _centerOnUser(ref.read(explorationUserLocationProvider));
        }
      },
    );

    final selected = state.selectedDestination;
    final destinations = state.destinations;
    final searchedPlace = ref.watch(explorationSearchedPlaceProvider);

    final markers = <Marker>[];
    final eventStops = ref.watch(eventStopsProximityProvider);
    final selectedEventId = ref.watch(explorationSelectedEventPinProvider);
    final eventMarkers = ExplorationEventPins.markers(
      stops: eventStops,
      selectedId: selectedEventId,
      onTap: (stop) {
        if (state.selectedDestination != null || state.isCompactSheetOpen) {
          viewModel.clearSelectedDestination();
        }
        if (state.isListSheetOpen) viewModel.setListSheetOpen(false);
        ref
            .read(explorationSelectedEventPinProvider.notifier)
            .select(stop.location.id);
        _mapController.move(
          ExplorationEventPins.pointOf(stop),
          _mapController.camera.zoom < 15 ? 15 : _mapController.camera.zoom,
        );
      },
    );

    // A selected destination outside the current filters (for example a
    // far destination opened from its detail page) still gets a pin.
    final visibleIds = {for (final d in destinations) d.id};
    final selectedOffList =
        selected != null && !visibleIds.contains(selected.id) ? selected : null;

    final missionMarkers = ExplorationMissionPins.markers(
      destinations: [
        if (selectedOffList != null && selectedOffList.mission != null)
          selectedOffList,
      ],
      selectedId: selected?.id,
      onTap: (destination) {
        ref.read(explorationSelectedEventPinProvider.notifier).clear();
        _handlePinTap(viewModel, destination);
      },
    );

    for (final destination in destinations) {
      if (destination.mission != null) {
        for (final waypoint in destination.mission!.waypoints) {
          markers.add(
            Marker(
              point: LatLng(waypoint.latitude, waypoint.longitude),
              width: 26,
              height: 26,
              alignment: Alignment.center,
              child: ExplorationZoomScaledPin(
                child: ExplorationMissionWaypointMarker(
                  onTap: () => _handlePinTap(viewModel, destination),
                ),
              ),
            ),
          );
        }
      }
    }

    final bool isAtLocation =
        widget.isAtLocation ?? ref.watch(isAtLocationProvider);
    final effectiveUserLocation = ref.watch(explorationUserLocationProvider);

    markers.add(
      Marker(
        point: effectiveUserLocation,
        width: 40,
        height: 40,
        alignment: Alignment.center,
        child: ExplorationUserMarker(
          onTap: () => _centerOnUser(effectiveUserLocation),
        ),
      ),
    );

    final List<Polygon> polygons = [];
    LatLng? checkInCenter;
    if (isAtLocation) {
      // The radius circle belongs to the destination the user arrived at.
      final arrivedId = ref.watch(
        homeArrivalViewModelProvider.select(
          (a) => a.isAtDestination ? a.destinationId : null,
        ),
      );
      final arrived = destinations
          .where((d) => d.id == (arrivedId ?? selected?.id))
          .firstOrNull;
      if (arrived != null) {
        checkInCenter = LatLng(arrived.latitude, arrived.longitude);
      }
    }

    for (int i = 0; i < destinations.length; i++) {
      final destination = destinations[i];
      final isSelected = selected?.id == destination.id;

      final trendingRank = destination.trendingRank;
      if (state.tab == ExplorationTab.popular &&
          trendingRank != null &&
          trendingRank <= 3) {
        markers.add(
          Marker(
            point: LatLng(destination.latitude, destination.longitude),
            width: 52,
            height: 52,
            alignment: Alignment.center,
            child: ExplorationZoomScaledPin(
              child: ExplorationTrendingMarker(
                destination: destination,
                rank: trendingRank,
                isSelected: isSelected,
                onTap: () => _handlePinTap(viewModel, destination),
              ),
            ),
          ),
        );
      } else {
        markers.add(
          Marker(
            point: LatLng(destination.latitude, destination.longitude),
            width: 50,
            height: 50,
            alignment: Alignment.center,
            child: ExplorationZoomScaledPin(
              child: ExplorationCategoryMarker(
                destination: destination,
                isSelected: isSelected,
                onTap: () => _handlePinTap(viewModel, destination),
              ),
            ),
          ),
        );
      }
    }

    if (selectedOffList != null && selectedOffList.mission == null) {
      markers.add(
        Marker(
          point: LatLng(selectedOffList.latitude, selectedOffList.longitude),
          width: 50,
          height: 50,
          alignment: Alignment.center,
          child: ExplorationZoomScaledPin(
            child: ExplorationCategoryMarker(
              destination: selectedOffList,
              isSelected: true,
              onTap: () => _handlePinTap(viewModel, selectedOffList),
            ),
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final popupWidth = screenWidth > 0
        ? (screenWidth - 110.0).clamp(230.0, 280.0)
        : 280.0;

    final Marker? popupMarker = selected != null
        ? Marker(
            point: LatLng(selected.latitude, selected.longitude),
            width: popupWidth,
            height: 85,
            alignment: Alignment.topCenter,
            child: ExplorationPinPopup(
              destination: selected,
              bottomGap: 28.0,
              onTap: () {
                widget.onDestinationSelected?.call(selected);
              },
            ),
          )
        : null;

    final screenHeight = MediaQuery.of(context).size.height;
    final debugCheckInTarget =
        (ExplorationDebugConfig.isAvailable &&
            debugState.isEnabled &&
            selected != null)
        ? CheckInTarget.of(selected, ref.watch(destinationDirectoryProvider))
        : null;

    return Container(
      color: context.pageBg,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              backgroundColor: context.pageBg,
              initialCenter: ViajaMapLimits.startCenter(
                ref.read(explorationUserLocationProvider),
              ),
              initialZoom: ExplorationMapView.initialMapZoom,
              minZoom: ViajaMapLimits.minZoom,
              maxZoom: 18.0,
              cameraConstraint: ViajaMapLimits.cameraConstraint,
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) _userMovedMap = true;
              },
              onTap: (tapPosition, point) {
                if (ExplorationDebugConfig.isAvailable &&
                    debugState.isEnabled &&
                    debugState.tapToMoveEnabled) {
                  ref
                      .read(explorationDebugProvider.notifier)
                      .teleportTo(point.latitude, point.longitude);
                  return;
                }
                if (selectedEventId != null) {
                  ref
                      .read(explorationSelectedEventPinProvider.notifier)
                      .clear();
                  return;
                }
                if (state.selectedDestination != null ||
                    state.isCompactSheetOpen) {
                  viewModel.clearSelectedDestination();
                } else if (state.isListSheetOpen) {
                  viewModel.setListSheetOpen(false);
                }
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              tileLayerBuilder(context),
              if (polygons.isNotEmpty) PolygonLayer(polygons: polygons),
              if (debugCheckInTarget != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(
                        debugCheckInTarget.latitude,
                        debugCheckInTarget.longitude,
                      ),
                      radius: debugCheckInTarget.radiusMeters.toDouble(),
                      useRadiusInMeter: true,
                      color: AppColors.brandBlue.withValues(alpha: 0.14),
                      borderColor: AppColors.brandBlue,
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
              if (checkInCenter != null)
                ExplorationCheckInRadius.circleLayer(checkInCenter),
              if (checkInCenter != null)
                ExplorationCheckInRadiusLabelLayer(center: checkInCenter),
              if (eventStops.isNotEmpty)
                ExplorationEventPins.radiusLayer(eventStops),
              if (missionMarkers.isNotEmpty)
                MarkerLayer(markers: missionMarkers),
              if (eventMarkers.isNotEmpty) MarkerLayer(markers: eventMarkers),
              MarkerLayer(markers: markers),
              if (searchedPlace != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      key: const ValueKey('exploration-searched-place-pin'),
                      point: searchedPlace.latLng,
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 44,
                        color: AppColors.badgeRed,
                      ),
                    ),
                  ],
                ),
              if (popupMarker != null) MarkerLayer(markers: [popupMarker]),
            ],
          ),
          if (widget.showAttribution)
            Positioned(
              bottom: (screenHeight * 0.20) + 8,
              right: 8,
              child: ExplorationOsmAttribution(
                label: ExplorationOsmAttribution.labelFor(
                  ref.watch(explorationMapStyleProvider),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ExplorationOsmAttribution extends StatelessWidget {
  final DraggableScrollableController? controller;
  final double? screenHeight;
  final double? headerHeight;
  final double defaultFraction;
  final String label;

  static const String osmLabel = '© OpenStreetMap contributors';
  static const String satelliteLabel = '© Esri World Imagery';

  const ExplorationOsmAttribution({
    super.key,
    this.controller,
    this.screenHeight,
    this.headerHeight,
    this.defaultFraction = 0.20,
    this.label = osmLabel,
  });

  static String labelFor(ExplorationMapStyle style) {
    return style == ExplorationMapStyle.satellite ? satelliteLabel : osmLabel;
  }

  static double computeBottomOffset({
    required DraggableScrollableController? controller,
    required double screenHeight,
    required double headerHeight,
    double defaultFraction = 0.20,
  }) {
    final sheetFraction = (controller != null && controller.isAttached)
        ? controller.size
        : defaultFraction;
    final maxAttributionBottom = math.max(
      8.0,
      screenHeight - headerHeight - 24.0,
    );
    return math.min((screenHeight * sheetFraction) + 8.0, maxAttributionBottom);
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: context.cardBg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: context.textMuted,
        ),
      ),
    );

    final activeController = controller;
    if (activeController == null) {
      return IgnorePointer(child: badge);
    }

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: activeController,
        builder: (context, child) {
          final effectiveScreenHeight =
              screenHeight ?? MediaQuery.of(context).size.height;
          final effectiveHeaderHeight = headerHeight ?? 178.0;
          final attributionBottom = computeBottomOffset(
            controller: activeController,
            screenHeight: effectiveScreenHeight,
            headerHeight: effectiveHeaderHeight,
            defaultFraction: defaultFraction,
          );
          return Padding(
            padding: EdgeInsets.only(bottom: attributionBottom),
            child: child,
          );
        },
        child: badge,
      ),
    );
  }
}
