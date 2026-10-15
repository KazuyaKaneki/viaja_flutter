import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';

class ExplorationNavigationView extends ConsumerStatefulWidget {
  final ExplorationDestination destination;

  const ExplorationNavigationView({
    super.key,
    required this.destination,
  });

  @override
  ConsumerState<ExplorationNavigationView> createState() =>
      _ExplorationNavigationViewState();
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
  int _currentPathIndex = 0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _sheetController = DraggableScrollableController();
    final hasMission = widget.destination.mission != null;
    _hasArrivedInRoute = hasMission && ref.read(isAtLocationProvider);
    _bfsPath = ExplorationRoadGraph.instance.findPathBfs(
      'user-start',
      widget.destination.id,
    );
    if (_bfsPath.isEmpty) {
      _bfsPath = [
        const ExplorationRoadNode(
          id: 'user-start',
          latitude: ExplorationRepositoryImpl.defaultUserLatitude,
          longitude: ExplorationRepositoryImpl.defaultUserLongitude,
          streetName: 'Jl. Medang Kamulan',
        ),
        ExplorationRoadNode(
          id: widget.destination.id,
          latitude: widget.destination.latitude,
          longitude: widget.destination.longitude,
          streetName: widget.destination.name,
        ),
      ];
    }
    _currentPathIndex = _hasArrivedInRoute ? _bfsPath.length - 1 : 0;
    _loadOsrmPath();
  }

  Future<void> _loadOsrmPath() async {
    final graph = ref.read(explorationRoadGraphProvider);
    final osrmPath = await graph.fetchOsrmOrBfsPath(widget.destination);
    if (mounted &&
        osrmPath.isNotEmpty &&
        !_hasArrivedInRoute &&
        _currentPathIndex == 0) {
      final sanitized = List<ExplorationRoadNode>.from(osrmPath);
      sanitized[sanitized.length - 1] = ExplorationRoadNode(
        id: widget.destination.id,
        latitude: widget.destination.latitude,
        longitude: widget.destination.longitude,
        streetName: widget.destination.name,
      );
      setState(() {
        _bfsPath = sanitized;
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

  void _simulateArrival() {
    ref
        .read(explorationViewModelProvider.notifier)
        .markArrivedAtDestination(widget.destination.id);
    setState(() {
      _currentPathIndex = _bfsPath.length - 1;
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

  void _stepForward() {
    if (_currentPathIndex < _bfsPath.length - 1) {
      setState(() {
        _currentPathIndex++;
        if (_currentPathIndex == _bfsPath.length - 1) {
          _simulateArrival();
        }
      });
    }
  }

  void _handleContinueToCheckIn() {
    final state = ref.read(explorationViewModelProvider);
    final fresh = state.destinations
            .where((d) => d.id == widget.destination.id)
            .firstOrNull ??
        widget.destination;
    ref.read(explorationViewModelProvider.notifier).selectDestination(
          fresh,
          openSheet: true,
        );
    Navigator.of(context).pop();
  }

  void _handleFinishNavigation() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hasMission = widget.destination.mission != null;
    final isAtLocation = hasMission && ref.watch(isAtLocationProvider);
    if (isAtLocation && !_hasArrivedInRoute) {
      _hasArrivedInRoute = true;
      _currentPathIndex = _bfsPath.length - 1;
    }
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    final userLocation = ref.watch(explorationUserLocationProvider);

    final destLat = widget.destination.latitude;
    final destLon = widget.destination.longitude;

    final currentNode =
        _bfsPath[_currentPathIndex.clamp(0, _bfsPath.length - 1)];
    final effectiveUserLocation = _hasArrivedInRoute
        ? (hasMission
            ? userLocation
            : LatLng(destLat - 0.0003, destLon + 0.0003))
        : LatLng(currentNode.latitude, currentNode.longitude);

    final userLat = effectiveUserLocation.latitude;
    final userLon = effectiveUserLocation.longitude;

    final polylines = <Polyline>[];
    if (_currentPathIndex > 0) {
      polylines.add(
        Polyline(
          points: _bfsPath
              .sublist(0, _currentPathIndex + 1)
              .map((n) => LatLng(n.latitude, n.longitude))
              .toList(),
          color: AppColors.slateBorder,
          strokeWidth: 4.0,
        ),
      );
    }
    if (_currentPathIndex < _bfsPath.length) {
      polylines.add(
        Polyline(
          points: _bfsPath
              .sublist(_currentPathIndex)
              .map((n) => LatLng(n.latitude, n.longitude))
              .toList(),
          color: AppColors.brandBlue,
          strokeWidth: 5.0,
        ),
      );
    }

    final totalPathDist =
        ExplorationRoadGraph.instance.calculatePathDistance(_bfsPath);
    final initialDist = widget.destination.distanceMeters ??
        (totalPathDist > 0 ? totalPathDist : 353.0);

    double remainingDistance;
    if (_hasArrivedInRoute) {
      remainingDistance = 40.0;
    } else if (_currentPathIndex == 0) {
      remainingDistance = initialDist;
    } else {
      double remainingPathDist = 0.0;
      for (int i = _currentPathIndex; i < _bfsPath.length - 1; i++) {
        remainingPathDist += HaversineDistanceCalculator.calculateDistanceMeters(
          _bfsPath[i].latitude,
          _bfsPath[i].longitude,
          _bfsPath[i + 1].latitude,
          _bfsPath[i + 1].longitude,
        );
      }
      final ratio =
          totalPathDist > 0 ? (remainingPathDist / totalPathDist) : 0.5;
      remainingDistance = initialDist * ratio;
    }

    final distanceFormatted = _hasArrivedInRoute
        ? '40 m'
        : HaversineDistanceCalculator.formatDistance(remainingDistance);
    final remainingMinutes = _hasArrivedInRoute
        ? 1
        : (_currentPathIndex == 0
            ? math.max(1, widget.destination.walkingMinutes)
            : math.max(1, (remainingDistance / 80.0).ceil()));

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

    if (hasMission) {
      markers.add(
        Marker(
          point: LatLng(destLat, destLon),
          width: 170,
          height: 170,
          alignment: Alignment.center,
          child: IgnorePointer(
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: const Size(144, 144),
                  painter: _DashedCirclePainter(
                    color: AppColors.successGreen,
                    fillColor: AppColors.successGreen.withValues(alpha: 0.12),
                  ),
                ),
                Positioned(
                  top: 2,
                  child: Center(
                    child: UnconstrainedBox(
                      child: Container(
                        key: const ValueKey('navigation-radius-capsule'),
                        height: 22,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.successGreen,
                            width: 1.5,
                          ),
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
                                color: AppColors.successGreenDark,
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
          ),
        ),
      );
    }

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
                                ? '40 m'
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

    final subtitle = widget.destination.id == 'candi-borobudur'
        ? 'Gerbang Utama · Taman Wisata Candi'
        : widget.destination.address;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                backgroundColor: AppColors.pageBackground,
                initialCenter: LatLng(
                  (userLat + destLat) / 2 - 0.0015,
                  (userLon + destLon) / 2,
                ),
                initialZoom: 15.5,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                tileLayerBuilder(context),
                PolylineLayer(
                  polylines: polylines,
                ),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 120,
            child: Column(
              children: [
                _buildMapCircleButton(
                  icon: Icons.my_location_rounded,
                  onTap: () {
                    _mapController.move(
                      effectiveUserLocation,
                      _mapController.camera.zoom,
                    );
                  },
                ),
                const SizedBox(height: 8),
                _buildMapCircleButton(
                  icon: Icons.layers_outlined,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _buildMapCircleButton(
                  icon: Icons.menu_rounded,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _buildMapCircleButton(
                  key: const ValueKey('navigation-step-forward-button'),
                  icon: Icons.directions_walk_rounded,
                  onTap: _stepForward,
                ),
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
                  return Container(
                    decoration: const BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowMedium,
                          blurRadius: 16,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                        children: [
                          Center(
                            child: Container(
                              key: const ValueKey(
                                  'navigation-sheet-drag-handle'),
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.slateBorder,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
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
                                  '$distanceFormatted · tiba 09:12',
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
                                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                  if (hasMission) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandBluePastel,
                                        borderRadius: BorderRadius.circular(12),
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
                                              'Check-in aktif saat kamu berada dalam radius 100 m',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.brandBlueDark,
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
                                          'navigation-cancel-button'),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.brandBlue,
                                        foregroundColor: AppColors.cardWhite,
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
                                          'navigation-google-maps-button'),
                                      onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Membuka Google Maps (simulasi)'),
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                            color: AppColors.brandBlue,
                                            width: 1.5),
                                        foregroundColor: AppColors.brandBlue,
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
                                                fontWeight: FontWeight.w600,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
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
                        hasMission
                            ? Icons.where_to_vote_rounded
                            : Icons.check_circle_rounded,
                        size: 20,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasMission
                            ? 'Lanjut ke Check-in (40 m)'
                            : 'Kamu sudah tiba (40 m)',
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
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.48,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: _buildArrivedSheetContent(hasMission: hasMission),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        child: Icon(
          icon,
          size: 20,
          color: AppColors.slateTextDark,
        ),
      ),
    );
  }

  Widget _buildInstructionRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.brandBluePastel,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppColors.brandBlue,
          ),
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

  Widget _buildArrivedSheetContent({required bool hasMission}) {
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
              border: Border.all(
                color: AppColors.successGreen,
                width: 2,
              ),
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
          hasMission
              ? 'Kamu berada dalam radius check-in (40 m)'
              : 'Kamu telah sampai di ${widget.destination.name}',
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
            key: hasMission
                ? const ValueKey('navigation-continue-checkin-button')
                : const ValueKey('navigation-finish-button'),
            onPressed: hasMission
                ? _handleContinueToCheckIn
                : _handleFinishNavigation,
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
                Icon(
                  hasMission
                      ? Icons.where_to_vote_rounded
                      : Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.cardWhite,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    hasMission ? 'Lanjut ke Check-in' : 'Selesai Navigasi',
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
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final Color fillColor;

  const _DashedCirclePainter({
    required this.color,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const dashLength = 6.0;
    const gapLength = 4.0;
    final circumference = 2 * math.pi * radius;
    final dashCount = (circumference / (dashLength + gapLength)).floor();
    final actualDashAngle = (dashLength / circumference) * 2 * math.pi;
    final actualGapAngle = (gapLength / circumference) * 2 * math.pi;

    double currentAngle = 0.0;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        currentAngle,
        actualDashAngle,
        false,
        strokePaint,
      );
      currentAngle += actualDashAngle + actualGapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.fillColor != fillColor;
  }
}

