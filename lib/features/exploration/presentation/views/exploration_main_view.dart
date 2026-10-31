import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/location_search_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/utils/event_navigation.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_join_dialog.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_event_pin_provider.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_event_pins.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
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

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
    _ownsSheetController = widget.sheetController == null;
    _sheetController =
        widget.sheetController ?? DraggableScrollableController();
    _sheetController.addListener(_recordListSheetSize);
    _scheduleFocusConsumption();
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
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventScanView(locationId: stop.location.id),
          ),
        );
      },
      onOpenEvent: () => openEventView(context),
    );
  }

  void _openRegionDropdown() => _regionDropdownController.open();

  void _handleRegionSelected(RegionItem region) {
    ref.read(explorationViewModelProvider.notifier).clearSelectedDestination();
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

  /// Opens the free place search; a chosen place becomes the active
  /// "region": the map moves there, a pin marks it and the nearby list
  /// counts from it.
  Future<void> _openPlaceSearch() async {
    final repository = ref.read(explorationRepositoryProvider);
    final user = ref.read(explorationUserLocationProvider);
    List<LocalSearchHit> localMatches(String query) {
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

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: LocationSearchBox(
          autofocus: true,
          near: user,
          maxResultsHeight: 360,
          localSearch: localMatches,
          onPlaceSelected: (place) {
            Navigator.of(sheetContext).pop();
            _handlePlaceSelected(place);
          },
          onLocalSelected: (hit) {
            Navigator.of(sheetContext).pop();
            final destination = repository.getDestinationById(hit.id);
            if (destination != null) {
              ref
                  .read(explorationFocusDestinationProvider.notifier)
                  .focus(destination.id);
            }
          },
        ),
      ),
    );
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

  void _showSnackBarMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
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
    final pixelOffsetY = (compactSheetHeight - headerHeight) / 2.0;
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
      canPop: !isDetailOpen && selected == null && !state.isListSheetOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (isDetailOpen || selected != null) {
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
                (state.filters.selectedCategories.isNotEmpty ? 214.0 : 178.0);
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

            return Stack(
              children: [
                if (isListMode) ...[
                  Positioned.fill(
                    child: ExplorationListView(
                      headerHeight: headerHeight,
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
                  if (isDetailOpen)
                    ExplorationDetailSheet(
                      key: ValueKey('detail-sheet-${selected.id}'),
                      destination: selected,
                      isAtLocation: isAtLocation,
                      sheetController: activeSheetController,
                      headerHeight: headerHeight,
                      initialExpanded: true,
                      onClose: () => viewModel.clearSelectedDestination(),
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
                    left: 16,
                    right: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: ExplorationGpsStatusChip(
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
                  if (isDetailOpen)
                    ExplorationDetailSheet(
                      key: ValueKey('detail-sheet-${selected.id}'),
                      destination: selected,
                      isAtLocation: isAtLocation,
                      sheetController: activeSheetController,
                      headerHeight: headerHeight,
                      onClose: () => viewModel.clearSelectedDestination(),
                    )
                  else if (!isRegionCovered)
                    Positioned(
                      top: headerHeight + 50,
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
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
                          child: ExplorationGpsDisabledCard(
                            totalDestinationsCount: state.destinations.length,
                            regionName: selectedRegion.shortName,
                            recommendationName: state.destinations.isEmpty
                                ? (viewModel.recommendedDestination()?.name ??
                                      'destinasi terdekat')
                                : state.destinations.first.name,
                            onEnableGpsTap: viewModel.enableGps,
                            onSettingsTap: () => _showSnackBarMessage(
                              context,
                              'Buka pengaturan perangkat untuk mengaktifkan izin lokasi.',
                            ),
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
                          child: ExplorationEmptyFilterCard(
                            currentRadiusKm: state.filters.maxRadiusKm,
                            onResetTap: viewModel.resetFilters,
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
                    )
                  else if (state.isListSheetOpen) ...[
                    ExplorationBottomSheet(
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
                    Positioned(
                      bottom: 0,
                      right: 8,
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: activeSheetController,
                          builder: (context, child) {
                            final attributionBottom =
                                ExplorationOsmAttribution.computeBottomOffset(
                                  controller: activeSheetController,
                                  screenHeight: screenHeight,
                                  headerHeight: headerHeight,
                                  defaultFraction: activeDefaultFraction,
                                );
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: attributionBottom,
                              ),
                              child: child,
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
                      child: _buildEventPinCard(selectedEventStop),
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
                      bottom: 114,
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
                    onSearchPlaceTap: _openPlaceSearch,
                    onClearSearchedPlace: _handleClearSearchedPlace,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
