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
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';

const LatLng simulatedUserLocation = LatLng(-7.609500, 110.206500);

class ExplorationMapView extends ConsumerStatefulWidget {
  static const double initialMapZoom = 15.0;

  final MapController? mapController;
  final ValueChanged<ExplorationDestination>? onDestinationSelected;
  final bool showAttribution;

  const ExplorationMapView({
    super.key,
    this.mapController,
    this.onDestinationSelected,
    this.showAttribution = true,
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);

    final selected = state.selectedDestination;
    final destinations = state.destinations;

    final markers = <Marker>[];

    for (final destination in destinations) {
      if (destination.mission != null) {
        for (final waypoint in destination.mission!.waypoints) {
          markers.add(
            Marker(
              point: LatLng(waypoint.latitude, waypoint.longitude),
              width: 26,
              height: 26,
              alignment: Alignment.center,
              child: const ExplorationMissionWaypointMarker(),
            ),
          );
        }
      }
    }

    markers.add(
      const Marker(
        point: simulatedUserLocation,
        width: 40,
        height: 40,
        alignment: Alignment.center,
        child: ExplorationUserMarker(),
      ),
    );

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
            child: ExplorationTrendingMarker(
              destination: destination,
              rank: i + 1,
              isSelected: isSelected,
              onTap: () => _handlePinTap(viewModel, destination),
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
            child: ExplorationCategoryMarker(
              destination: destination,
              isSelected: isSelected,
              onTap: () => _handlePinTap(viewModel, destination),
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
              MarkerLayer(markers: markers),
              if (popupMarker != null) MarkerLayer(markers: [popupMarker]),
            ],
          ),
          if (widget.showAttribution)
            Positioned(
              bottom: (screenHeight * 0.20) + 8,
              right: 8,
              child: const ExplorationOsmAttribution(),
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

  const ExplorationOsmAttribution({
    super.key,
    this.controller,
    this.screenHeight,
    this.headerHeight,
    this.defaultFraction = 0.20,
  });

  static double computeBottomOffset({
    required DraggableScrollableController? controller,
    required double screenHeight,
    required double headerHeight,
    double defaultFraction = 0.20,
  }) {
    final sheetFraction = (controller != null && controller.isAttached)
        ? controller.size
        : defaultFraction;
    final maxAttributionBottom =
        math.max(8.0, screenHeight - headerHeight - 24.0);
    return math.min(
      (screenHeight * sheetFraction) + 8.0,
      maxAttributionBottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '© OpenStreetMap contributors',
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
