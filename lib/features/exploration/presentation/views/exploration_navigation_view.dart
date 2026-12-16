import 'package:viaja_app/core/map/viaja_map_limits.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/features/exploration/domain/services/route_progress.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ExplorationNavigationView extends ConsumerStatefulWidget {
  final ExplorationDestination destination;

  const ExplorationNavigationView({super.key, required this.destination});

  @override
  ConsumerState<ExplorationNavigationView> createState() =>
      _ExplorationNavigationViewState();
}

/// Chooses how to travel: on foot or by vehicle.
class _ProfileSwitch extends StatelessWidget {
  final RouteProfile profile;
  final ValueChanged<RouteProfile> onChanged;

  const _ProfileSwitch({required this.profile, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      key: const ValueKey('navigation-profile-switch'),
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final option in RouteProfile.values)
          ChoiceChip(
            key: ValueKey('navigation-profile-${option.name}'),
            selected: option == profile,
            onSelected: (_) => onChanged(option),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            avatar: Icon(
              option == RouteProfile.walking
                  ? Icons.directions_walk_rounded
                  : Icons.directions_car_rounded,
              size: 16,
            ),
            label: Text(
              option.label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _ExplorationNavigationViewState
    extends ConsumerState<ExplorationNavigationView> {
  bool _hasArrivedInRoute = false;
  bool _stayOnRoute = false;
  late final MapController _mapController;
  late final DraggableScrollableController _sheetController;
  double? _cachedScreenHeight;
  double _collapsedSnap = 0.095;
  double _expandedSnap = 0.48;
  List<double> _routeSheetSnapSizes = const [0.095, 0.48];
  late List<ExplorationRoadNode> _bfsPath;
  final RerouteTracker _rerouteTracker = RerouteTracker();
  bool _isRerouting = false;
  bool _userPannedMap = false;
  bool _isStraightLineFallback = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _sheetController = DraggableScrollableController();
    _hasArrivedInRoute = ref
        .read(destinationStageProvider(widget.destination))
        .isAtLocation;
    final origin = ref.read(explorationUserLocationProvider);
    _bfsPath = ref
        .read(explorationRoadGraphProvider)
        .localPath(widget.destination, origin: origin);
    _loadOsrmPath();
    // First check (arrival only): keep the initial overview of the route.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onPositionChanged(
        ref.read(explorationUserLocationProvider),
        followCamera: false,
      );
    });
  }

  /// Point and radius that count as "arrived": the server check-in point.
  CheckInTarget _target() {
    return CheckInTarget.of(
      widget.destination,
      ref.read(destinationDirectoryProvider),
    );
  }

  RouteProgress _progressFor(LatLng user) {
    final target = _target();
    return RouteProgress.compute(
      path: _bfsPath,
      user: user,
      target: LatLng(target.latitude, target.longitude),
      arrivalRadiusMeters: target.radiusMeters,
    );
  }

  /// Runs after every position change: detects arrival, reroutes when the
  /// user left the route, and keeps the camera on the user.
  void _onPositionChanged(LatLng user, {bool followCamera = true}) {
    if (!mounted || _hasArrivedInRoute) return;
    final progress = _progressFor(user);
    if (progress.hasArrived && ref.read(userLocationProvider).hasAccurateFix) {
      _onArrived();
      return;
    }
    if (_rerouteTracker.shouldReroute(progress, DateTime.now())) {
      _reroute(user);
    }
    if (followCamera && !_userPannedMap) _moveCamera(user);
  }

  void _moveCamera(LatLng point, {double? zoom}) {
    try {
      _mapController.move(point, zoom ?? _mapController.camera.zoom);
    } catch (_) {
      // The map is not laid out yet; the next update moves it.
    }
  }

  Future<void> _reroute(LatLng user) async {
    if (_isRerouting) return;
    _isRerouting = true;
    final path = await ref
        .read(explorationRoadGraphProvider)
        .fetchOsrmOrBfsPath(
          widget.destination,
          origin: user,
          profile: _profile,
        );
    _isRerouting = false;
    if (!mounted || _hasArrivedInRoute || path.isEmpty) return;
    setState(() => _bfsPath = _withDestinationEnd(path));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        key: ValueKey('navigation-reroute-snackbar'),
        content: Text('Kamu keluar jalur. Rute diperbarui.'),
      ),
    );
  }

  List<ExplorationRoadNode> _withDestinationEnd(
    List<ExplorationRoadNode> path,
  ) {
    final sanitized = List<ExplorationRoadNode>.from(path);
    sanitized[sanitized.length - 1] = ExplorationRoadNode(
      id: widget.destination.id,
      latitude: widget.destination.latitude,
      longitude: widget.destination.longitude,
      streetName: widget.destination.name,
    );
    return sanitized;
  }

  /// How the route is travelled; changes the OSRM profile and the ETA.
  RouteProfile _profile = RouteProfile.walking;

  void _setProfile(RouteProfile profile) {
    if (profile == _profile) return;
    setState(() => _profile = profile);
    _loadOsrmPath();
  }

  Future<void> _loadOsrmPath() async {
    final graph = ref.read(explorationRoadGraphProvider);
    final currentOrigin = ref.read(explorationUserLocationProvider);
    final osrmPath = await graph.fetchOsrmOrBfsPath(
      widget.destination,
      origin: currentOrigin,
      profile: _profile,
    );
    if (mounted && osrmPath.isNotEmpty && !_hasArrivedInRoute) {
      final isFallback =
          osrmPath.length <= 2 &&
          HaversineDistanceCalculator.calculateDistanceMeters(
                currentOrigin.latitude,
                currentOrigin.longitude,
                widget.destination.latitude,
                widget.destination.longitude,
              ) >
              100;
      setState(() {
        _bfsPath = _withDestinationEnd(osrmPath);
        _isStraightLineFallback = isFallback;
      });
    }
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenHeight = MediaQuery.sizeOf(context).height;
    if (_cachedScreenHeight != screenHeight) {
      _cachedScreenHeight = screenHeight;
      final collapsed = (76.0 / screenHeight).clamp(0.08, 0.105);
      final expanded = (390.0 / screenHeight).clamp(0.40, 0.56);
      _collapsedSnap = collapsed;
      _expandedSnap = expanded;
      _routeSheetSnapSizes = List<double>.unmodifiable([collapsed, expanded]);
    }
  }

  /// Debug only: jumps the demo position to the destination.
  void _simulateArrival() {
    if (!DemoConfig.isDemoMenuVisible || _hasArrivedInRoute) return;
    final target = _target();
    ref
        .read(userLocationProvider.notifier)
        .simulateAt(target.latitude, target.longitude);
    _onArrived();
  }

  void _onArrived() {
    if (_hasArrivedInRoute) return;
    ref
        .read(explorationViewModelProvider.notifier)
        .markArrivedAtDestination(widget.destination.id);
    setState(() {
      _hasArrivedInRoute = true;
      _stayOnRoute = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mapController.move(
          LatLng(widget.destination.latitude, widget.destination.longitude),
          16.5,
        );
      }
    });
  }

  /// Debug only: moves the demo position to the next node of the route.
  void _stepForward() {
    if (!DemoConfig.isDemoMenuVisible || _hasArrivedInRoute) return;
    final progress = _progressFor(ref.read(explorationUserLocationProvider));
    final next = progress.segmentIndex + 1;
    if (next >= _bfsPath.length - 1) {
      _simulateArrival();
      return;
    }
    ref
        .read(userLocationProvider.notifier)
        .simulateAt(_bfsPath[next].latitude, _bfsPath[next].longitude);
  }

  void _handleContinueToCheckIn() {
    final state = ref.read(explorationViewModelProvider);
    final fresh =
        state.destinations
            .where((d) => d.id == widget.destination.id)
            .firstOrNull ??
        widget.destination;
    ref
        .read(explorationViewModelProvider.notifier)
        .selectDestination(fresh, openSheet: true);
    AppNav.pop(context);
  }

  /// Urban driving at about 24 km/h, at least one minute.
  static int _drivingMinutes(double meters) =>
      (meters / 400).ceil().clamp(1, 1 << 20);

  @override
  Widget build(BuildContext context) {
    ref.listen(destinationStageProvider(widget.destination), (previous, next) {
      if (next.isAtLocation && !_hasArrivedInRoute) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _onArrived();
        });
      }
    });
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    final userLocation = ref.watch(explorationUserLocationProvider);
    ref.listen<LatLng>(explorationUserLocationProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onPositionChanged(next),
      );
    });
    final progress = _progressFor(userLocation);

    final destLat = widget.destination.latitude;
    final destLon = widget.destination.longitude;

    final effectiveUserLocation = userLocation;

    final userLat = effectiveUserLocation.latitude;
    final userLon = effectiveUserLocation.longitude;

    // Walked part (grey) up to the user's point on the route, rest in blue.
    final routePoints = [
      for (final n in _bfsPath) LatLng(n.latitude, n.longitude),
    ];
    final splitIndex = _hasArrivedInRoute
        ? routePoints.length - 1
        : progress.segmentIndex;
    final splitPoint = _hasArrivedInRoute ? routePoints.last : progress.snapped;
    final polylines = <Polyline>[
      if (splitIndex > 0 ||
          _hasArrivedInRoute ||
          splitPoint != routePoints.first)
        Polyline(
          points: [...routePoints.sublist(0, splitIndex + 1), splitPoint],
          color: AppColors.slateBorder,
          strokeWidth: 4.0,
        ),
      if (!_hasArrivedInRoute)
        Polyline(
          points: [splitPoint, ...routePoints.sublist(splitIndex + 1)],
          color: AppColors.brandBlue,
          strokeWidth: 5.0,
        ),
    ];

    final arrivedDistanceText = HaversineDistanceCalculator.formatDistance(
      progress.distanceToTargetMeters,
    );
    final distanceFormatted = _hasArrivedInRoute
        ? arrivedDistanceText
        : HaversineDistanceCalculator.formatDistance(progress.remainingMeters);
    final remainingMinutes = _hasArrivedInRoute
        ? 1
        : _profile == RouteProfile.driving
        ? _drivingMinutes(progress.remainingMeters)
        : progress.remainingMinutes;
    final eta = DateTime.now().add(Duration(minutes: remainingMinutes));
    final etaText =
        '${eta.hour.toString().padLeft(2, '0')}:${eta.minute.toString().padLeft(2, '0')}';
    // Warn before the trip when the place is closed at the arrival time.
    final schedule = widget.destination.schedule;
    final closedOnArrival =
        !_hasArrivedInRoute && schedule?.isOpenAt(eta) == false;
    final reopenText = closedOnArrival ? schedule!.nextChangeText(eta) : null;

    final routeSteps = ExplorationRoadGraph.instance.buildRouteSteps(
      _bfsPath,
      widget.destination.id,
    );

    final markers = <Marker>[
      Marker(
        point: effectiveUserLocation,
        width: 40,
        height: 40,
        alignment: Alignment.center,
        child: const ExplorationUserMarker(),
      ),
    ];

    markers.add(
      Marker(
        point: LatLng(destLat, destLon),
        width: 140,
        height: 110,
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 15,
              child: ExplorationCategoryMarker(
                destination: widget.destination,
                isSelected: true,
                onTap: _simulateArrival,
              ),
            ),
            Positioned(
              top: 70,
              child: Center(
                child: UnconstrainedBox(
                  child: GestureDetector(
                    key: _hasArrivedInRoute
                        ? const ValueKey('navigation-arrived-pill')
                        : const ValueKey('navigation-distance-pill'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _simulateArrival,
                    child: Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.slateTextDark,
                        borderRadius: BorderRadius.circular(999),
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
                          if (_hasArrivedInRoute) ...[
                            const Icon(
                              Icons.check_rounded,
                              size: 12,
                              color: AppColors.successGreen,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            _hasArrivedInRoute
                                ? arrivedDistanceText
                                : '→ $distanceFormatted',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final subtitle = widget.destination.address;

    final isWide = ResponsiveLayout.isTwoPane(context);
    final sidePanelWidth = ResponsiveLayout.sidePanelWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Scaffold(
      backgroundColor: context.pageBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                backgroundColor: context.pageBg,
                initialCenter: ViajaMapLimits.startCenter(
                  LatLng(
                    (userLat + destLat) / 2 - 0.0015,
                    (userLon + destLon) / 2,
                  ),
                  fallback: LatLng(destLat, destLon),
                ),
                initialZoom: 15.5,
                minZoom: ViajaMapLimits.minZoom,
                maxZoom: 18.0,
                cameraConstraint: ViajaMapLimits.cameraConstraint,
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture) _userPannedMap = true;
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                tileLayerBuilder(context),
                PolylineLayer(polylines: polylines),
                ExplorationCheckInRadius.circleLayer(LatLng(destLat, destLon)),
                ExplorationCheckInRadiusLabelLayer(
                  center: LatLng(destLat, destLon),
                  labelKey: const ValueKey('navigation-radius-capsule'),
                ),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
          if (_isStraightLineFallback && !_hasArrivedInRoute)
            Positioned(
              key: const ValueKey('navigation-osrm-fallback-slot'),
              left: 16,
              top: 120,
              child: Container(
                key: const ValueKey('navigation-osrm-fallback-banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.rewardAmber),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 16,
                      color: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Jalur lurus (offline)',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _loadOsrmPath,
                      child: Text(
                        'Coba lagi',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: context.brandColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            key: const ValueKey('navigation-map-controls-slot'),
            right: 16,
            top: 120,
            child: Column(
              children: [
                _buildMapCircleButton(
                  key: const ValueKey('navigation-recenter-button'),
                  icon: Icons.my_location_rounded,
                  onTap: () {
                    _userPannedMap = false;
                    _moveCamera(effectiveUserLocation);
                  },
                ),
                const SizedBox(height: 8),
                _buildMapCircleButton(
                  key: const ValueKey('navigation-layers-button'),
                  icon: Icons.layers_outlined,
                  onTap: () => ExplorationMapStyleSheet.show(context),
                ),
                const SizedBox(height: 8),
                _buildMapCircleButton(
                  key: const ValueKey('navigation-menu-button'),
                  icon: Icons.menu_rounded,
                  onTap: () => _showRouteStepsSheet(routeSteps),
                ),
                if (DemoConfig.isDemoMenuVisible) ...[
                  const SizedBox(height: 8),
                  _buildMapCircleButton(
                    key: const ValueKey('navigation-step-forward-button'),
                    icon: Icons.directions_walk_rounded,
                    onTap: _stepForward,
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            key: const ValueKey('navigation-osm-attribution-slot'),
            bottom: _hasArrivedInRoute && _stayOnRoute ? 90 : 120,
            right: 8,
            child: const ExplorationOsmAttribution(),
          ),
          if (!_hasArrivedInRoute)
            Positioned(
              key: const ValueKey('navigation-route-sheet-slot'),
              left: isWide ? 16 : 0,
              right: isWide ? null : 0,
              top: 0,
              bottom: 0,
              width: isWide ? sidePanelWidth : null,
              child: ViajaSheetEntrance(
                child: DraggableScrollableSheet(
                  key: const ValueKey('navigation-route-sheet'),
                controller: _sheetController,
                initialChildSize: _expandedSnap,
                minChildSize: _collapsedSnap,
                maxChildSize: _expandedSnap,
                snap: true,
                snapSizes: _routeSheetSnapSizes,
                builder: (context, scrollController) {
                  return ClippedSheetSurface(
                    color: context.cardBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowMedium,
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                    child: SafeArea(
                      top: false,
                      child: Column(
                        children: [
                          ExplorationSheetDragRegion(
                            key: const ValueKey('navigation-sheet-drag-region'),
                            controller: _sheetController,
                            snapSizes: _routeSheetSnapSizes,
                            minSize: _collapsedSnap,
                            maxSize: _expandedSnap,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 12,
                              ),
                              child: Center(
                                child: Container(
                                  key: const ValueKey(
                                    'navigation-sheet-drag-handle',
                                  ),
                                  width: 36,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: context.borderColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                              children: [
                                _ProfileSwitch(
                                  profile: _profile,
                                  onChanged: _setProfile,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  key: const ValueKey('navigation-summary-row'),
                                  children: [
                                    Text(
                                      '$remainingMinutes mnt',
                                      style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: context.isDarkMode
                                            ? const Color(0xFF4ADE80)
                                            : AppColors.successGreenDark,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$distanceFormatted · tiba $etaText',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: context.textMuted,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                ListenableBuilder(
                                  listenable: _sheetController,
                                  builder: (context, _) {
                                    final isNearCollapsed =
                                        _sheetController.isAttached &&
                                        _sheetController.size <=
                                            _collapsedSnap + 0.03;
                                    if (isNearCollapsed) {
                                      return const SizedBox.shrink();
                                    }
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const SizedBox(height: 14),
                                        _buildInstructionRow(
                                          icon: routeSteps[0].icon,
                                          text: routeSteps[0].instruction,
                                        ),
                                        if (routeSteps.length > 1) ...[
                                          const SizedBox(height: 10),
                                          _buildInstructionRow(
                                            icon: routeSteps[1].icon,
                                            text: routeSteps[1].instruction,
                                          ),
                                        ],
                                        if (closedOnArrival) ...[
                                          const SizedBox(height: 14),
                                          Container(
                                            key: const ValueKey(
                                              'navigation-closed-on-arrival',
                                            ),
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: context.isDarkMode
                                                  ? AppColors.rewardAmber
                                                        .withValues(alpha: 0.14)
                                                  : AppColors.rewardAmberPastel,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.schedule_rounded,
                                                  size: 18,
                                                  color: context.isDarkMode
                                                      ? AppColors.rewardAmber
                                                      : AppColors.rewardAmberText,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    reopenText == null
                                                        ? 'Kamu tiba $etaText saat tempat ini tutup.'
                                                        : 'Kamu tiba $etaText saat tempat ini tutup · $reopenText.',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: context.isDarkMode
                                                          ? AppColors.rewardAmber
                                                          : AppColors
                                                                .rewardAmberText,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        ...[
                                          const SizedBox(height: 14),
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: context.isDarkMode
                                                  ? context.brandColor
                                                        .withValues(alpha: 0.14)
                                                  : AppColors.brandBluePastel,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.info_outline_rounded,
                                                  size: 18,
                                                  color: context.brandColor,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'Check-in aktif saat kamu berada dalam radius ${widget.destination.checkInRadiusMeters} m',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: context.isDarkMode
                                                          ? context.brandColor
                                                          : AppColors
                                                                .brandBlueDark,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          height: 48,
                                          child: ElevatedButton(
                                            key: const ValueKey(
                                              'navigation-cancel-button',
                                            ),
                                            onPressed: () =>
                                                AppNav.pop(context),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.brandBlue,
                                              foregroundColor:
                                                  AppColors.cardWhite,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: Text(
                                              'Batalkan Navigasi',
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        SizedBox(
                                          height: 48,
                                          child: OutlinedButton(
                                            key: const ValueKey(
                                              'navigation-google-maps-button',
                                            ),
                                            onPressed: _copyGoogleMapsLink,
                                            style: OutlinedButton.styleFrom(
                                              side: BorderSide(
                                                color: context.brandColor,
                                                width: 1.5,
                                              ),
                                              foregroundColor:
                                                  context.brandColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.explore_outlined,
                                                  size: 18,
                                                  color: context.brandColor,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    'Salin Tautan Google Maps',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              ),
            )
          else if (_hasArrivedInRoute && _stayOnRoute)
            Positioned(
              left: isWide ? 16 : 24,
              right: isWide ? null : 24,
              bottom: 24,
              width: isWide ? sidePanelWidth : null,
              child: GestureDetector(
                key: const ValueKey('navigation-floating-checkin-pill'),
                onTap: () {
                  setState(() {
                    _stayOnRoute = false;
                  });
                },
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.brandBlue,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowBrand,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.where_to_vote_rounded,
                        size: 20,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Lanjut ke Check-in ($arrivedDistanceText)',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Positioned(
              left: isWide ? 16 : 0,
              right: isWide ? null : 0,
              bottom: 0,
              width: isWide ? sidePanelWidth : null,
              child: ViajaSheetEntrance(
                child: ClippedSheetSurface(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.48,
                  ),
                  color: context.cardBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                      child: _buildArrivedSheetContent(
                        distanceText: arrivedDistanceText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: isWide ? null : 0,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 480 : double.infinity,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          key: const ValueKey('navigation-back-button'),
                          onTap: () => AppNav.pop(context),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 24,
                              color: context.brandColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Menuju ${widget.destination.name}',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: context.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCircleButton({
    Key? key,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.cardBg,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: context.textPrimary),
      ),
    );
  }

  Widget _buildInstructionRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? context.brandColor.withValues(alpha: 0.16)
                : AppColors.brandBluePastel,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: context.brandColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArrivedSheetContent({required String distanceText}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: context.borderColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? AppColors.successGreen.withValues(alpha: 0.16)
                  : AppColors.successGreenPastel,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.successGreen, width: 2),
            ),
            child: const Icon(
              Icons.where_to_vote_rounded,
              size: 32,
              color: AppColors.successGreen,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Kamu sudah tiba!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kamu berada dalam radius check-in ($distanceText)',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            key: const ValueKey('navigation-continue-checkin-button'),
            onPressed: _handleContinueToCheckIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandBlue,
              foregroundColor: AppColors.cardWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.where_to_vote_rounded,
                  size: 18,
                  color: AppColors.cardWhite,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Lanjut ke Check-in',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            key: const ValueKey('navigation-stay-on-route-button'),
            onPressed: () {
              setState(() {
                _stayOnRoute = true;
              });
            },
            child: Text(
              'Tetap di Rute',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.brandColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _copyGoogleMapsLink() {
    final url = ExplorationShareText.googleMapsDirectionsUrl(
      latitude: widget.destination.latitude,
      longitude: widget.destination.longitude,
    );
    Clipboard.setData(ClipboardData(text: url));
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Tautan Google Maps disalin'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showRouteStepsSheet(List<ExplorationRouteStep> steps) {
    showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      constraints: ResponsiveLayout.sheetConstraints(context),
      builder: (sheetContext) {
        return ClippedSheetSurface(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            24 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          color: sheetContext.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetContext.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: sheetContext.isDarkMode
                          ? sheetContext.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.turn_right_rounded,
                      size: 20,
                      color: sheetContext.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rincian Langkah Rute',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: sheetContext.textPrimary,
                          ),
                        ),
                        Text(
                          '${steps.length} langkah navigasi menuju destinasi',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: sheetContext.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: steps.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    final isFirst = index == 0;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isFirst
                            ? (context.isDarkMode
                                  ? context.brandColor.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel)
                            : context.pageBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isFirst
                              ? context.brandColor
                              : context.borderColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isFirst
                                  ? AppColors.brandBlue
                                  : context.cardBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              step.icon,
                              size: 18,
                              color: isFirst
                                  ? AppColors.cardWhite
                                  : context.brandColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isFirst
                                      ? 'Langkah Saat Ini'
                                      : 'Langkah ${index + 1}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isFirst
                                        ? (context.isDarkMode
                                              ? context.brandColor
                                              : AppColors.brandBlueDark)
                                        : context.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step.instruction,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isFirst
                                        ? (context.isDarkMode
                                              ? context.textPrimary
                                              : AppColors.brandBlueDark)
                                        : context.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
