import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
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
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';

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

    final selected = state.selectedDestination;
    final destinations = state.destinations;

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
        ref.read(explorationSelectedMissionPinProvider.notifier).clear();
        ref
            .read(explorationSelectedEventPinProvider.notifier)
            .select(stop.location.id);
        _mapController.move(
          ExplorationEventPins.pointOf(stop),
          _mapController.camera.zoom < 15 ? 15 : _mapController.camera.zoom,
        );
      },
    );

    final selectedMissionId = ref.watch(explorationSelectedMissionPinProvider);
    final missionMarkers = ExplorationMissionPins.markers(
      destinations: ref.watch(explorationMissionPinDestinationsProvider),
      selectedId: selectedMissionId,
      onTap: (destination) {
        if (state.selectedDestination != null || state.isCompactSheetOpen) {
          viewModel.clearSelectedDestination();
        }
        if (state.isListSheetOpen) viewModel.setListSheetOpen(false);
        ref.read(explorationSelectedEventPinProvider.notifier).clear();
        ref
            .read(explorationSelectedMissionPinProvider.notifier)
            .select(destination.id);
        _mapController.move(
          ExplorationMissionPins.pointOf(destination),
          _mapController.camera.zoom < 13 ? 13 : _mapController.camera.zoom,
        );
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
      final borobudur = destinations
          .where((d) => d.id == 'candi-borobudur')
          .firstOrNull;
      final borobudurLat = borobudur?.latitude ?? -7.607874;
      final borobudurLon = borobudur?.longitude ?? 110.203751;

      checkInCenter = LatLng(borobudurLat, borobudurLon);
    }

    for (int i = 0; i < destinations.length; i++) {
      final destination = destinations[i];
      final isSelected = selected?.id == destination.id;

      if (state.tab == ExplorationTab.popular && i < 3) {
        markers.add(
          Marker(
            point: LatLng(destination.latitude, destination.longitude),
            width: 52,
            height: 52,
            alignment: Alignment.center,
            child: ExplorationZoomScaledPin(
              child: ExplorationTrendingMarker(
                destination: destination,
                rank: i + 1,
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

    return Container(
      color: AppColors.pageBackground,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              backgroundColor: AppColors.pageBackground,
              initialCenter: simulatedUserLocation,
              initialZoom: ExplorationMapView.initialMapZoom,
              maxZoom: 18.0,
              onTap: (tapPosition, point) {
                if (selectedMissionId != null) {
                  ref
                      .read(explorationSelectedMissionPinProvider.notifier)
                      .clear();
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
        color: AppColors.cardWhite.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: AppColors.slateTextMuted,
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
