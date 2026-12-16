import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/utils/event_navigation.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_join_dialog.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_event_pin_provider.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_other_region_results.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_event_pins.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_debug_overlay.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_empty_filter_card.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_disabled_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_controls.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_region_empty_card.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

class ExplorationMainView extends ConsumerStatefulWidget {
  final MapController? mapController;
  final DraggableScrollableController? sheetController;
  final DraggableScrollableController? detailSheetController;

  const ExplorationMainView({
    super.key,
    this.mapController,
    this.sheetController,
    this.detailSheetController,
  });

  @override
  ConsumerState<ExplorationMainView> createState() =>
      _ExplorationMainViewState();
}

class _ExplorationMainViewState extends ConsumerState<ExplorationMainView> {
  late final MapController _mapController;
  late final DraggableScrollableController _sheetController;
  late final bool _ownsSheetController;
  DraggableScrollableController? _ownedDetailController;
  String? _activeDetailDestinationId;
  double _lastListSheetSize = 0.20;
  final GlobalKey _headerKey = GlobalKey();
  final RegionDropdownController _regionDropdownController =
      RegionDropdownController();
  double? _measuredHeaderHeight;
  double? _lastScreenHeight;
  bool _isFocusConsumptionScheduled = false;
  ({ExplorationDestination destination, String checkInTime, int xpAwarded})?
  _pendingCheckInSuccess;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
    _ownsSheetController = widget.sheetController == null;
    _sheetController =
        widget.sheetController ?? DraggableScrollableController();
    _sheetController.addListener(_recordListSheetSize);
    _scheduleFocusConsumption();
    Future.microtask(() {
      if (mounted) ref.read(destinationDirectoryProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _sheetController.removeListener(_recordListSheetSize);
    if (_ownsSheetController) {
      _sheetController.dispose();
    }
    _ownedDetailController?.dispose();
    super.dispose();
  }

  void _recordListSheetSize() {
    if (_sheetController.isAttached && _sheetController.size >= 0.20) {
      _lastListSheetSize = _sheetController.size;
    }
  }

  DraggableScrollableController _resolveDetailController(String destinationId) {
    if (widget.detailSheetController != null) {
      return widget.detailSheetController!;
    }
    if (_ownedDetailController == null ||
        _activeDetailDestinationId != destinationId) {
      _releaseOwnedDetailController();
      _activeDetailDestinationId = destinationId;
      _ownedDetailController = DraggableScrollableController();
    }
    return _ownedDetailController!;
  }

  void _releaseOwnedDetailController() {
    final previousController = _ownedDetailController;
    _ownedDetailController = null;
    _activeDetailDestinationId = null;
    if (previousController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        previousController.dispose();
      });
    }
  }

  void _scheduleFocusConsumption() {
    if (_isFocusConsumptionScheduled) return;
    _isFocusConsumptionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isFocusConsumptionScheduled = false;
      if (!mounted) return;
      _consumeFocusRequest();
    });
  }

  void _consumeFocusRequest() {
    final destinationId = ref.read(explorationFocusDestinationProvider);
    if (destinationId == null) return;
    final focusNotifier = ref.read(
      explorationFocusDestinationProvider.notifier,
    );
    final eventLocationId = eventLocationIdFromFocus(destinationId);
    if (eventLocationId != null) {
      _focusEventStop(eventLocationId);
      focusNotifier.clear();
      return;
    }
    final repository = ref.read(explorationRepositoryProvider);
    final destination = repository.getDestinationById(destinationId);
    if (destination == null) {
      focusNotifier.clear();
      return;
    }
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final current = ref.read(explorationViewModelProvider);
    final resolved =
        current.destinations.where((d) => d.id == destinationId).firstOrNull ??
        destination;
    ref.read(explorationPickedRegionProvider.notifier).selectRegionOf(resolved);
    if (current.viewMode != ExplorationViewMode.map) {
      viewModel.setViewMode(ExplorationViewMode.map);
    }
    if (current.isListSheetOpen) {
      viewModel.setListSheetOpen(false);
    }
    final size = MediaQuery.maybeSizeOf(context);
    final screenHeight = _lastScreenHeight ?? size?.height ?? 0.0;
    final headerHeight =
        _measuredHeaderHeight ??
        (MediaQuery.maybePaddingOf(context)?.top ?? 0.0) + 178.0;
    _handleDestinationSelected(
      destination: resolved,
      viewModel: viewModel,
      screenHeight: screenHeight,
      headerHeight: headerHeight,
      openDetailSheet: true,
    );
    if (current.viewMode != ExplorationViewMode.map) {
      _centerWhenMapReady(
        destination: resolved,
        screenHeight: screenHeight,
        headerHeight: headerHeight,
      );
    }
    focusNotifier.clear();
  }

  void _centerWhenMapReady({
    required ExplorationDestination destination,
    required double screenHeight,
    required double headerHeight,
    int attemptsLeft = 20,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || attemptsLeft <= 0) return;
      try {
        _mapController.camera;
      } catch (_) {
        _centerWhenMapReady(
          destination: destination,
          screenHeight: screenHeight,
          headerHeight: headerHeight,
          attemptsLeft: attemptsLeft - 1,
        );
        WidgetsBinding.instance.scheduleFrame();
        return;
      }
      _centerPinInVisibleMapArea(
        destination: destination,
        screenHeight: screenHeight,
        headerHeight: headerHeight,
      );
    });
  }

  void _focusEventStop(String locationId) {
    final stop = eventStopById(
      ref.read(eventStopsProximityProvider),
      locationId,
    );
    if (stop == null || !stop.location.hasCoordinates) return;
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final current = ref.read(explorationViewModelProvider);
    if (current.viewMode != ExplorationViewMode.map) {
      viewModel.setViewMode(ExplorationViewMode.map);
    }
    if (current.isListSheetOpen) viewModel.setListSheetOpen(false);
    viewModel.clearSelectedDestination();
    ref.read(explorationSelectedEventPinProvider.notifier).select(locationId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _mapController.move(ExplorationEventPins.pointOf(stop), 15.5);
      } catch (_) {}
    });
  }

  Widget _buildEventPinCard(EventStopProximity stop) {
    final pinNotifier = ref.read(explorationSelectedEventPinProvider.notifier);
    return ExplorationEventPinCard(
      stop: stop,
      eventTitle: ref.read(eventViewModelProvider).activeBabak.title,
      onClose: pinNotifier.clear,
      onScan: () async {
        if (!await ensureEventJoined(context)) return;
        if (!mounted) return;
        final target = Uri(
          path: AppRoutes.eventScan,
          queryParameters: {'locationId': stop.location.id},
        ).toString();
        AppNav.push(
          context,
          target,
          builder: (_) => EventScanView(locationId: stop.location.id),
        );
      },
      onOpenEvent: () => openEventView(context),
    );
  }

  void _openRegionDropdown() => _regionDropdownController.open();

  void _handleRegionSelected(RegionItem region) {
    ref.read(explorationViewModelProvider.notifier).clearSelectedDestination();
    if (region.id == ExplorationRegions.allRegionId) {
      final points = [
        for (final d
            in ref.read(explorationRepositoryProvider).getAllDestinations())
          LatLng(d.latitude, d.longitude),
      ];
      try {
        if (points.length >= 2) {
          _mapController.fitCamera(
            CameraFit.coordinates(
              coordinates: points,
              padding: EdgeInsets.fromLTRB(
                48,
                (_measuredHeaderHeight ?? 170) + 32,
                48,
                120,
              ),
              maxZoom: 12.0,
            ),
          );
        } else {
          _mapController.move(
            points.firstOrNull ?? const LatLng(-2.5, 118.0),
            points.isEmpty ? 4.8 : ExplorationMapView.initialMapZoom,
          );
        }
      } catch (_) {}
      return;
    }
    // The user's own region centers on them, another region on its center.
    final LatLng? regionCenter = ref.read(explorationSearchCenterProvider);
    final LatLng user = ref.read(explorationUserLocationProvider);
    try {
      _mapController.move(
        regionCenter ?? user,
        ExplorationMapView.initialMapZoom,
      );
    } catch (_) {}
  }

  List<LocalSearchHit> _searchLocalDestinations(String query) {
    final repository = ref.read(explorationRepositoryProvider);
    final terms = query
        .toLowerCase()
        .split(RegExp(r'[\s,]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    return [
      for (final d in repository.getAllDestinations())
        if (terms.every(
          (t) => '${d.name} ${d.address}'.toLowerCase().contains(t),
        ))
          LocalSearchHit(
            id: d.id,
            title: d.name,
            subtitle: d.address,
            latLng: LatLng(d.latitude, d.longitude),
          ),
    ].take(4).toList();
  }

  void _handleLocalDestinationSelected(LocalSearchHit hit) {
    final destination = ref
        .read(explorationRepositoryProvider)
        .getDestinationById(hit.id);
    if (destination != null) {
      ref
          .read(explorationFocusDestinationProvider.notifier)
          .focus(destination.id);
    }
  }

  void _handlePlaceSelected(GeoPlace place) {
    ref.read(explorationSearchedPlaceProvider.notifier).select(place);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    viewModel.clearSelectedDestination();
    viewModel.setViewMode(ExplorationViewMode.map);
    try {
      _mapController.move(place.latLng, ExplorationMapView.initialMapZoom);
    } catch (_) {}
  }

  void _handleClearSearchedPlace() {
    ref.read(explorationSearchedPlaceProvider.notifier).clear();
    _handleRegionSelected(ref.read(explorationSelectedRegionProvider));
  }

  void _updateHeaderHeight() {
    final renderObject = _headerKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final newHeight = renderObject.size.height;
      final previousHeight = _measuredHeaderHeight;
      if ((previousHeight == null ||
              (newHeight - previousHeight).abs() > 0.5) &&
          mounted) {
        setState(() {
          _measuredHeaderHeight = newHeight;
        });
      }
    }
  }

  void _centerPinInVisibleMapArea({
    required ExplorationDestination destination,
    required double screenHeight,
    required double headerHeight,
  }) {
    final compactSnap = ExplorationDetailSheet.computeCompactSnap(
      screenHeight: screenHeight,
      hasMission: destination.mission != null,
    );
    final compactSheetHeight = screenHeight * compactSnap;
    // 6 px low so the label above the pin clears the header.
    final pixelOffsetY = (compactSheetHeight - headerHeight) / 2.0 - 6;
    try {
      final camera = _mapController.camera;
      final currentZoom = camera.zoom;
      final pinPoint = camera.crs.latLngToOffset(
        LatLng(destination.latitude, destination.longitude),
        currentZoom,
      );
      final targetCenter = camera.crs.offsetToLatLng(
        Offset(pinPoint.dx, pinPoint.dy + pixelOffsetY),
        currentZoom,
      );
      _mapController.move(targetCenter, currentZoom);
    } catch (_) {
      try {
        _mapController.move(
          LatLng(destination.latitude, destination.longitude),
          ExplorationMapView.initialMapZoom,
        );
      } catch (_) {}
    }
  }

  void _handleDestinationSelected({
    required ExplorationDestination destination,
    required ExplorationViewModel viewModel,
    required double screenHeight,
    required double headerHeight,
    bool openDetailSheet = false,
  }) {
    _recordListSheetSize();
    final currentState = ref.read(explorationViewModelProvider);
    final shouldOpenSheet =
        openDetailSheet ||
        currentState.isCompactSheetOpen ||
        currentState.selectedDestination?.id == destination.id;

    if (shouldOpenSheet) {
      viewModel.openDetailSheet(destination);
      if (currentState.viewMode == ExplorationViewMode.map) {
        _centerPinInVisibleMapArea(
          destination: destination,
          screenHeight: screenHeight,
          headerHeight: headerHeight,
        );
      }
    } else {
      viewModel.selectDestination(destination, openSheet: false);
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

  void _handleStartMissionFromCheckIn(ExplorationDestination dest) {
    setState(() => _pendingCheckInSuccess = null);
    final mission = ref.read(destinationMissionProvider(dest));
    if (mission == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Destinasi ini belum memiliki misi aktif.'),
          ),
        );
      return;
    }
    final lockedLevel = ref.read(missionLevelLockProvider(dest));
    if (lockedLevel != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Misi ini terbuka di Level $lockedLevel. Selesaikan misi lain untuk naik level.',
            ),
          ),
        );
      return;
    }
    final resolvedDest = dest.mission == null
        ? dest.copyWith(mission: mission)
        : dest;
    ref
        .read(explorationMissionLauncherProvider)
        .startMission(context, resolvedDest, mission);
  }

  void _openDestinationDetailPage(
    BuildContext context,
    ExplorationDestination destination,
  ) {
    AppNav.push(
      context,
      AppRoutes.destination(destination.id),
      builder: (_) => DestinationDetailView(destinationId: destination.id),
    );
  }

  void _openListSheet(ExplorationViewModel viewModel) {
    viewModel.setListSheetOpen(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_sheetController.isAttached && _sheetController.size < 0.20) {
        _sheetController.animateTo(
          0.45,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final isAtLocation = ref.watch(isAtLocationProvider);
    final userLocation = ref.watch(userLocationProvider);
    final isDemoPosition = userLocation.isDemo || isAtLocation;
    final selected = state.selectedDestination;
    final otherRegionCount = state.searchQuery.isEmpty
        ? 0
        : ref
              .watch(explorationOtherRegionResultsProvider(state.searchQuery))
              .length;

    if (selected == null && _pendingCheckInSuccess != null) {
      _pendingCheckInSuccess = null;
    }

    final isDetailOpen = state.isCompactSheetOpen && selected != null;
    final isRegionCovered = ref.watch(isExplorationRegionCoveredProvider);
    final selectedRegion = ref.watch(explorationSelectedRegionProvider);
    final searchedPlace = ref.watch(explorationSearchedPlaceProvider);
    final attributionLabel = ExplorationOsmAttribution.labelFor(
      ref.watch(explorationMapStyleProvider),
    );

    final selectedEventId = ref.watch(explorationSelectedEventPinProvider);
    final selectedEventStop = selectedEventId == null
        ? null
        : eventStopById(
            ref.watch(eventStopsProximityProvider),
            selectedEventId,
          );

    ref.listen<String?>(explorationFocusDestinationProvider, (previous, next) {
      if (next != null) _scheduleFocusConsumption();
    });

    if (!isDetailOpen &&
        widget.detailSheetController == null &&
        _ownedDetailController != null) {
      _releaseOwnedDetailController();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _updateHeaderHeight());

    return PopScope(
      canPop:
          !isDetailOpen &&
          selected == null &&
          !state.isListSheetOpen &&
          _pendingCheckInSuccess == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (_pendingCheckInSuccess != null) {
            setState(() => _pendingCheckInSuccess = null);
          } else if (isDetailOpen || selected != null) {
            viewModel.clearSelectedDestination();
          } else if (state.isListSheetOpen) {
            viewModel.setListSheetOpen(false);
          }
        }
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final mediaQuery = MediaQuery.of(context);
            final screenHeight = constraints.maxHeight > 0
                ? constraints.maxHeight
                : mediaQuery.size.height;
            final fallbackHeaderHeight =
                mediaQuery.padding.top +
                (state.filters.selectedCategoryNames.isNotEmpty
                    ? 214.0
                    : 178.0);
            final headerHeight = _measuredHeaderHeight ?? fallbackHeaderHeight;
            _lastScreenHeight = screenHeight;
            final maxChildSize = screenHeight > 0
                ? ((screenHeight - headerHeight) / screenHeight).clamp(
                    0.50,
                    0.95,
                  )
                : 0.80;

            final DraggableScrollableController activeSheetController;
            final double activeDefaultFraction;
            if (isDetailOpen) {
              activeSheetController = _resolveDetailController(selected.id);
              activeDefaultFraction = ExplorationDetailSheet.computeCompactSnap(
                screenHeight: screenHeight,
                hasMission: selected.mission != null,
              );
            } else {
              activeSheetController = _sheetController;
              activeDefaultFraction = state.isListSheetOpen
                  ? _lastListSheetSize.clamp(0.45, maxChildSize)
                  : 0.0;
            }

            final isListMode = state.viewMode == ExplorationViewMode.list;

            final hasEmptyFilterState =
                state.destinations.isEmpty &&
                (state.filters.activeFilterCount > 0 ||
                    state.searchQuery.isNotEmpty) &&
                state.subFilters.isEmpty;

            final isWide = ResponsiveLayout.isTwoPaneWidth(
              constraints.maxWidth,
            );
            final sidePanelWidth = ResponsiveLayout.sidePanelWidth(
              constraints.maxWidth,
            );
            final hasSidePanel =
                isWide &&
                !isListMode &&
                ((isDetailOpen && _pendingCheckInSuccess == null) ||
                    (isRegionCovered &&
                        state.isGpsEnabled &&
                        !hasEmptyFilterState &&
                        state.isListSheetOpen));

            return Stack(
              fit: StackFit.expand,
              children: [
                if (isListMode) ...[
                  Positioned.fill(
                    child: ExplorationListView(
                      headerHeight: headerHeight,
                      onDestinationSelected: (destination) =>
                          _openDestinationDetailPage(context, destination),
                    ),
                  ),
                  if (isDetailOpen && _pendingCheckInSuccess == null)
                    if (isWide)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: 16,
                        width: sidePanelWidth,
                        child: ExplorationDetailSheet(
                          key: ValueKey('detail-sheet-${selected.id}'),
                          destination: selected,
                          isAtLocation: isAtLocation,
                          sheetController: activeSheetController,
                          headerHeight: headerHeight,
                          initialExpanded: true,
                          onClose: () => viewModel.clearSelectedDestination(),
                          onCheckInSuccess: (dest, time, xp) => setState(() {
                            _pendingCheckInSuccess = (
                              destination: dest,
                              checkInTime: time,
                              xpAwarded: xp,
                            );
                          }),
                        ),
                      )
                    else
                      ExplorationDetailSheet(
                        key: ValueKey('detail-sheet-${selected.id}'),
                        destination: selected,
                        isAtLocation: isAtLocation,
                        sheetController: activeSheetController,
                        headerHeight: headerHeight,
                        initialExpanded: true,
                        onClose: () => viewModel.clearSelectedDestination(),
                        onCheckInSuccess: (dest, time, xp) => setState(() {
                          _pendingCheckInSuccess = (
                            destination: dest,
                            checkInTime: time,
                            xpAwarded: xp,
                          );
                        }),
                      ),
                ] else ...[
                  Positioned.fill(
                    child: ExplorationMapView(
                      mapController: _mapController,
                      showAttribution: false,
                      isAtLocation: isAtLocation,
                      onDestinationSelected: (destination) =>
                          _handleDestinationSelected(
                            destination: destination,
                            viewModel: viewModel,
                            screenHeight: screenHeight,
                            headerHeight: headerHeight,
                          ),
                    ),
                  ),
                  if (!state.isGpsEnabled ||
                      !isRegionCovered ||
                      (hasEmptyFilterState && !isDetailOpen))
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(color: AppColors.mapDimmedOverlay),
                      ),
                    ),
                  Positioned(
                    top: headerHeight + 8,
                    left: hasSidePanel ? sidePanelWidth + 28 : 16,
                    right: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The chip would cover the pin label above an
                        // open detail sheet.
                        Flexible(
                          child: isDetailOpen && !isWide
                              ? const SizedBox.shrink()
                              : ExplorationGpsStatusChip(
                            isGpsEnabled: state.isGpsEnabled,
                            isAtLocation: isAtLocation,
                            radiusKm: state.filters.maxRadiusKm,
                            accuracyMeters: isDemoPosition
                                ? UserLocationState.demoAccuracyMeters
                                : userLocation.effectiveFix.accuracyMeters,
                            isEstimatedPosition:
                                !isDemoPosition &&
                                !userLocation.effectiveFix.isLive,
                            isDemoPosition: userLocation.isDemo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ExplorationMapControls(
                          onMyLocationTap: () {
                            final userLoc = ref.read(
                              explorationUserLocationProvider,
                            );
                            _mapController.move(
                              userLoc,
                              _mapController.camera.zoom,
                            );
                          },
                          onLayersTap: () =>
                              ExplorationMapStyleSheet.show(context),
                        ),
                      ],
                    ),
                  ),
                  if (ExplorationDebugConfig.isAvailable)
                    Positioned(
                      top: headerHeight + 54,
                      left: hasSidePanel ? sidePanelWidth + 28 : 16,
                      child: ExplorationDebugOverlay(
                        mode: ExplorationDebugModeContext.mainMap,
                        onMoveMap: (point) {
                          try {
                            _mapController.move(
                              point,
                              _mapController.camera.zoom,
                            );
                          } catch (_) {}
                        },
                      ),
                    ),
                  if (isDetailOpen && _pendingCheckInSuccess == null)
                    if (isWide)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: 16,
                        width: sidePanelWidth,
                        child: ViajaSheetEntrance(
                          transitionKey: ValueKey('detail-sheet-${selected.id}'),
                          child: ExplorationDetailSheet(
                            key: ValueKey('detail-sheet-${selected.id}'),
                            destination: selected,
                            isAtLocation: isAtLocation,
                            sheetController: activeSheetController,
                            headerHeight: headerHeight,
                            onClose: () => viewModel.clearSelectedDestination(),
                            onExpandTap: () =>
                                _openDestinationDetailPage(context, selected),
                            onCheckInSuccess: (dest, time, xp) => setState(() {
                              _pendingCheckInSuccess = (
                                destination: dest,
                                checkInTime: time,
                                xpAwarded: xp,
                              );
                            }),
                          ),
                        ),
                      )
                    else
                      ViajaSheetEntrance(
                        transitionKey: ValueKey('detail-sheet-${selected.id}'),
                        child: ExplorationDetailSheet(
                          key: ValueKey('detail-sheet-${selected.id}'),
                          destination: selected,
                          isAtLocation: isAtLocation,
                          sheetController: activeSheetController,
                          headerHeight: headerHeight,
                          onClose: () => viewModel.clearSelectedDestination(),
                          onExpandTap: () =>
                              _openDestinationDetailPage(context, selected),
                          onCheckInSuccess: (dest, time, xp) => setState(() {
                            _pendingCheckInSuccess = (
                              destination: dest,
                              checkInTime: time,
                              xpAwarded: xp,
                            );
                          }),
                        ),
                      )
                  else if (isDetailOpen && _pendingCheckInSuccess != null)
                    const SizedBox.shrink()
                  else if (!isRegionCovered)
                    Positioned(
                      top: headerHeight + 50,
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ViajaFadeScaleEntrance(
                            child: ExplorationRegionEmptyCard(
                              regionName: selectedRegion.shortName,
                              title: searchedPlace == null
                                  ? null
                                  : 'Belum ada destinasi di sekitar sini',
                              message: searchedPlace == null
                                  ? null
                                  : 'Belum ada destinasi Viaja dalam '
                                        '${explorationSearchedPlaceRadiusKm.round()} km '
                                        'dari ${searchedPlace.name}. Coba cari tempat lain.',
                              backLabel: searchedPlace == null
                                  ? null
                                  : 'Kembali ke wilayah semula',
                              onBackToCoveredRegion: searchedPlace == null
                                  ? () => ref
                                        .read(
                                          explorationPickedRegionProvider
                                              .notifier,
                                        )
                                        .reset()
                                  : _handleClearSearchedPlace,
                              onChangeRegion: _openRegionDropdown,
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (!state.isGpsEnabled)
                    Positioned(
                      top: headerHeight + 50,
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ViajaFadeScaleEntrance(
                            child: ExplorationGpsDisabledCard(
                              totalDestinationsCount: state.destinations.length,
                              regionName: selectedRegion.shortName,
                              recommendationName: state.destinations.isEmpty
                                  ? (viewModel.recommendedDestination()?.name ??
                                        'destinasi terdekat')
                                  : state.destinations.first.name,
                              onEnableGpsTap: viewModel.enableGps,
                              onSettingsTap: () {
                                final access = ref
                                    .read(userLocationProvider)
                                    .access;
                                ref
                                    .read(locationServiceProvider)
                                    .openSettings(access);
                              },
                              onRecommendationTap: () {
                                // Another region: open its first destination.
                                if (state.destinations.isNotEmpty &&
                                    selectedRegion.id !=
                                        explorationCoveredRegionId) {
                                  _handleDestinationSelected(
                                    destination: state.destinations.first,
                                    viewModel: viewModel,
                                    screenHeight: screenHeight,
                                    headerHeight: headerHeight,
                                    openDetailSheet: true,
                                  );
                                  return;
                                }
                                viewModel.selectRecommendation();
                                final recommended = viewModel
                                    .recommendedDestination();
                                if (recommended != null) {
                                  _handleDestinationSelected(
                                    destination: recommended,
                                    viewModel: viewModel,
                                    screenHeight: screenHeight,
                                    headerHeight: headerHeight,
                                    openDetailSheet: true,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (hasEmptyFilterState)
                    Positioned(
                      top: headerHeight + 50,
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ViajaFadeScaleEntrance(
                            child: ExplorationEmptyFilterCard(
                              currentRadiusKm: state.filters.maxRadiusKm,
                              onResetTap: viewModel.resetFilters,
                              searchQuery: state.searchQuery,
                              otherRegionCount: otherRegionCount,
                              onShowOtherRegionTap: () => viewModel.setViewMode(
                                ExplorationViewMode.list,
                              ),
                              onClearSearchTap: () =>
                                  viewModel.setSearchQuery(''),
                              onExpandRadiusTap: viewModel.expandRadius,
                              recommendationName: viewModel
                                  .recommendedDestination()
                                  ?.name,
                              onRecommendationTap: () {
                                viewModel.selectRecommendation();
                                final recommended = viewModel
                                    .recommendedDestination();
                                if (recommended != null) {
                                  _handleDestinationSelected(
                                    destination: recommended,
                                    viewModel: viewModel,
                                    screenHeight: screenHeight,
                                    headerHeight: headerHeight,
                                    openDetailSheet: true,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (state.isListSheetOpen) ...[
                    if (isWide)
                      Positioned(
                        top: headerHeight + 12,
                        bottom: 16,
                        left: 16,
                        width: sidePanelWidth,
                        child: ViajaSheetEntrance(
                          child: ExplorationBottomSheet(
                            docked: true,
                            controller: _sheetController,
                            destinations: state.destinations,
                            initialChildSize: _lastListSheetSize.clamp(
                              0.45,
                              maxChildSize,
                            ),
                            minChildSize: 0.0,
                            maxChildSize: maxChildSize,
                            onClose: () => viewModel.setListSheetOpen(false),
                            onDestinationSelected: (destination) =>
                                _handleDestinationSelected(
                                  destination: destination,
                                  viewModel: viewModel,
                                  screenHeight: screenHeight,
                                  headerHeight: headerHeight,
                                  openDetailSheet: true,
                                ),
                          ),
                        ),
                      )
                    else if (ResponsiveLayout.isTabletOrDesktop(context))
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: 16,
                        width: 460,
                        child: ViajaSheetEntrance(
                          child: ExplorationBottomSheet(
                            controller: _sheetController,
                            destinations: state.destinations,
                            initialChildSize: _lastListSheetSize.clamp(
                              0.45,
                              maxChildSize,
                            ),
                            minChildSize: 0.0,
                            maxChildSize: maxChildSize,
                            onClose: () => viewModel.setListSheetOpen(false),
                            onDestinationSelected: (destination) =>
                                _handleDestinationSelected(
                                  destination: destination,
                                  viewModel: viewModel,
                                  screenHeight: screenHeight,
                                  headerHeight: headerHeight,
                                  openDetailSheet: true,
                                ),
                          ),
                        ),
                      )
                    else
                      ViajaSheetEntrance(
                        child: ExplorationBottomSheet(
                          controller: _sheetController,
                          destinations: state.destinations,
                          initialChildSize: _lastListSheetSize.clamp(
                            0.45,
                            maxChildSize,
                          ),
                          minChildSize: 0.0,
                          maxChildSize: maxChildSize,
                          onClose: () => viewModel.setListSheetOpen(false),
                          onDestinationSelected: (destination) =>
                              _handleDestinationSelected(
                                destination: destination,
                                viewModel: viewModel,
                                screenHeight: screenHeight,
                                headerHeight: headerHeight,
                                openDetailSheet: true,
                              ),
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 8,
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: activeSheetController,
                          builder: (context, child) {
                            final attributionBottom = isWide
                                ? 16.0
                                : ExplorationOsmAttribution.computeBottomOffset(
                                    controller: activeSheetController,
                                    screenHeight: screenHeight,
                                    headerHeight: headerHeight,
                                    defaultFraction: activeDefaultFraction,
                                  );
                            // A sheet up to the header hides the map, so the
                            // map credit goes with it.
                            final covered =
                                !isWide &&
                                activeSheetController.isAttached &&
                                screenHeight * activeSheetController.size + 8 >
                                    screenHeight - headerHeight - 24;
                            return Visibility(
                              visible: !covered,
                              child: Padding(
                                padding: EdgeInsets.only(
                                  bottom: attributionBottom,
                                ),
                                child: child,
                              ),
                            );
                          },
                          child: ExplorationOsmAttribution(
                            label: attributionLabel,
                          ),
                        ),
                      ),
                    ),
                  ] else if (selectedEventStop != null) ...[
                    Positioned(
                      bottom: 104,
                      left: 16,
                      right: 16,
                      child: Align(
                        alignment: isWide
                            ? Alignment.bottomLeft
                            : Alignment.bottomCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWide ? 420 : double.infinity,
                          ),
                          child: ViajaSheetEntrance(
                            beginOffsetY: 0.18,
                            child: _buildEventPinCard(selectedEventStop),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Positioned(
                      bottom: 114,
                      left: 16,
                      right: 16,
                      child: Center(
                        child: ExplorationNearDestinationsPill(
                          count: state.destinations.length,
                          onTap: () => _openListSheet(viewModel),
                        ),
                      ),
                    ),
                    Positioned(
                      // Above the "Lihat Destinasi terdekat" pill.
                      bottom: 166,
                      right: 8,
                      child: IgnorePointer(
                        child: ExplorationOsmAttribution(
                          label: attributionLabel,
                        ),
                      ),
                    ),
                  ],
                ],
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ExplorationHeaderWidget(
                    key: _headerKey,
                    onFilterTap: () => showExplorationFilter(context),
                    regionDropdownController: _regionDropdownController,
                    onRegionSelected: _handleRegionSelected,
                    onPlaceSelected: _handlePlaceSelected,
                    searchNear: ref.watch(explorationUserLocationProvider),
                    localSearch: _searchLocalDestinations,
                    onLocalSelected: _handleLocalDestinationSelected,
                    onClearSearchedPlace: _handleClearSearchedPlace,
                  ),
                ),
                if (_pendingCheckInSuccess != null) ...[
                  Positioned.fill(
                    child: ViajaFadeScaleEntrance(
                      fadeOnly: true,
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _pendingCheckInSuccess = null),
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 520 : double.infinity,
                          maxHeight: screenHeight > 0
                              ? screenHeight * 0.88
                              : 560,
                        ),
                        child: ViajaSheetEntrance(
                          child: ExplorationCheckInSuccessSheet(
                            destination: _pendingCheckInSuccess!.destination,
                            checkInTime: _pendingCheckInSuccess!.checkInTime,
                            xpAwarded: _pendingCheckInSuccess!.xpAwarded,
                            onStartMission: () => _handleStartMissionFromCheckIn(
                              _pendingCheckInSuccess!.destination,
                            ),
                            onLater: () =>
                                setState(() => _pendingCheckInSuccess = null),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
