import 'package:viaja_app/core/map/viaja_map_limits.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/services/route_progress.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';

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
  String _selectedMapLayer = 'Peta Standar';
  late final MapController _mapController;
  late final DraggableScrollableController _sheetController;
  double? _cachedScreenHeight;
  double _collapsedSnap = 0.095;
  double _expandedSnap = 0.48;
  List<double> _routeSheetSnapSizes = const [0.095, 0.48];
  late List<ExplorationRoadNode> _bfsPath;
  late final LatLng _origin;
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
    _origin = ref.read(explorationUserLocationProvider);
    _bfsPath = ref
        .read(explorationRoadGraphProvider)
        .localPath(widget.destination, origin: _origin);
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
    final osrmPath = await graph.fetchOsrmOrBfsPath(
      widget.destination,
      origin: _origin,
      profile: _profile,
    );
    if (mounted && osrmPath.isNotEmpty && !_hasArrivedInRoute) {
      final isFallback =
          osrmPath.length <= 2 &&
          HaversineDistanceCalculator.calculateDistanceMeters(
                _origin.latitude,
                _origin.longitude,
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
    Navigator.of(context).pop();
  }

  /// Urban driving at about 24 km/h, at least one minute.
  static int _drivingMinutes(double meters) =>
      (meters / 400).ceil().clamp(1, 1 << 20);

  @override
  Widget build(BuildContext context) {
    final isAtLocation = ref
        .watch(destinationStageProvider(widget.destination))
        .isAtLocation;
    if (isAtLocation && !_hasArrivedInRoute) {
      _hasArrivedInRoute = true;
    }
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

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                backgroundColor: AppColors.pageBackground,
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
              left: 16,
              top: 120,
              child: Container(
                key: const ValueKey('navigation-osrm-fallback-banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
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
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 16,
                      color: AppColors.rewardAmberText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Jalur lurus (offline)',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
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
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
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
                  onTap: _showMapLayersSheet,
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
            bottom: _hasArrivedInRoute && _stayOnRoute ? 90 : 120,
            right: 8,
            child: const ExplorationOsmAttribution(),
          ),
          if (!_hasArrivedInRoute)
            Positioned.fill(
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
                    color: AppColors.cardWhite,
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
                            key: const ValueKey(
                              'navigation-sheet-drag-region',
                            ),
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
                                    color: AppColors.slateBorder,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                0,
                                20,
                                16,
                              ),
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
                                        color: AppColors.successGreenDark,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$distanceFormatted · tiba $etaText',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.slateTextMuted,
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
                                              color:
                                                  AppColors.rewardAmberPastel,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.schedule_rounded,
                                                  size: 18,
                                                  color:
                                                      AppColors.rewardAmberText,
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
                                                      color: AppColors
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
                                              color: AppColors.brandBluePastel,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.info_outline_rounded,
                                                  size: 18,
                                                  color: AppColors.brandBlue,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'Check-in aktif saat kamu berada dalam radius ${widget.destination.checkInRadiusMeters} m',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppColors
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
                                                Navigator.of(context).pop(),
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
                                              side: const BorderSide(
                                                color: AppColors.brandBlue,
                                                width: 1.5,
                                              ),
                                              foregroundColor:
                                                  AppColors.brandBlue,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.explore_outlined,
                                                  size: 18,
                                                  color: AppColors.brandBlue,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    'Buka di Google Maps',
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
            )
          else if (_hasArrivedInRoute && _stayOnRoute)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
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
              left: 0,
              right: 0,
              bottom: 0,
              child: ClippedSheetSurface(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.48,
                ),
                color: AppColors.cardWhite,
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
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: _buildArrivedSheetContent(
                      distanceText: arrivedDistanceText,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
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
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.slateBorder,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            size: 24,
                            color: AppColors.brandBlue,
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
                                color: AppColors.slateTextDark,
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
                                color: AppColors.slateTextMuted,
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
          color: AppColors.cardWhite,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.slateTextDark),
      ),
    );
  }

  Widget _buildInstructionRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.brandBluePastel,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: AppColors.brandBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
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
              color: AppColors.slateBorder,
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
              color: AppColors.successGreenPastel,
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
            color: AppColors.slateTextDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kamu berada dalam radius check-in ($distanceText)',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.slateTextMuted,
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
                color: AppColors.brandBlue,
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

  void _showMapLayersSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final options = [
              (
                title: 'Peta Standar',
                subtitle: 'Tampilan peta umum dan jalan utama',
                icon: Icons.map_outlined,
              ),
              (
                title: 'Rute Pejalan Kaki',
                subtitle: 'Fokus pada trotoar dan rute aman pejalan kaki',
                icon: Icons.directions_walk_rounded,
              ),
              (
                title: 'Mode Kontras Tinggi',
                subtitle:
                    'Visual dengan saturasi tinggi untuk navigasi luar ruangan',
                icon: Icons.contrast_rounded,
              ),
            ];

            return ClippedSheetSurface(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.8,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              color: AppColors.cardWhite,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.slateBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pilihan Tampilan Peta',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih layer visual yang sesuai dengan kebutuhan perjalanan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...options.map((opt) {
                      final isSelected = _selectedMapLayer == opt.title;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          key: ValueKey('map-layer-${opt.title}'),
                          onTap: () {
                            setState(() {
                              _selectedMapLayer = opt.title;
                            });
                            Navigator.of(sheetContext).pop();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.brandBluePastel
                                  : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.brandBlue
                                    : AppColors.slateBorder,
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  opt.icon,
                                  size: 22,
                                  color: isSelected
                                      ? AppColors.brandBlue
                                      : AppColors.slateTextMuted,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.title,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: isSelected
                                              ? AppColors.brandBlueDark
                                              : AppColors.slateTextDark,
                                        ),
                                      ),
                                      Text(
                                        opt.subtitle,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: isSelected
                                              ? AppColors.brandBlueDark
                                              : AppColors.slateTextMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: AppColors.brandBlue,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRouteStepsSheet(List<ExplorationRouteStep> steps) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) {
        return ClippedSheetSurface(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          color: AppColors.cardWhite,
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
                    color: AppColors.slateBorder,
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
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.turn_right_rounded,
                      size: 20,
                      color: AppColors.brandBlue,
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
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        Text(
                          '${steps.length} langkah navigasi menuju destinasi',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('close-route-steps-sheet-button'),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.slateTextMuted,
                    ),
                    onPressed: () => Navigator.of(sheetContext).pop(),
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
                            ? AppColors.brandBluePastel
                            : AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isFirst
                              ? AppColors.brandBlue
                              : AppColors.slateBorder,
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
                                  : AppColors.cardWhite,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              step.icon,
                              size: 18,
                              color: isFirst
                                  ? AppColors.cardWhite
                                  : AppColors.brandBlue,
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
                                        ? AppColors.brandBlueDark
                                        : AppColors.slateTextMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step.instruction,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isFirst
                                        ? AppColors.brandBlueDark
                                        : AppColors.slateTextDark,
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
