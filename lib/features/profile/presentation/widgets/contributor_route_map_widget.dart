import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

class ContributorRouteMapWidget extends StatefulWidget {
  final List<ContributorPoi> pois;
  final double height;
  final ValueChanged<LatLng>? onMapTap;

  const ContributorRouteMapWidget({
    super.key,
    required this.pois,
    this.height = 240,
    this.onMapTap,
  });

  @override
  State<ContributorRouteMapWidget> createState() =>
      _ContributorRouteMapWidgetState();
}

class _ContributorRouteMapWidgetState extends State<ContributorRouteMapWidget> {
  late final MapController _mapController;
  bool _isSatellite = false;
  bool _isDrawMode = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  LatLng _getInitialCenter() {
    if (widget.pois.isEmpty) {
      return const LatLng(-8.3612, 116.4091);
    }
    double totalLat = 0;
    double totalLng = 0;
    for (final poi in widget.pois) {
      totalLat += poi.lat;
      totalLng += poi.lng;
    }
    return LatLng(
      totalLat / widget.pois.length,
      totalLng / widget.pois.length,
    );
  }

  void _recenterMap() {
    if (widget.pois.isEmpty) return;
    final center = _getInitialCenter();
    try {
      _mapController.move(center, 12.8);
    } catch (_) {}
  }

  double _calculateTotalDistance() {
    if (widget.pois.length < 2) return 11.4;
    double total = 0.0;
    const earthRadiusKm = 6371.0;
    for (int i = 0; i < widget.pois.length - 1; i++) {
      final p1 = widget.pois[i];
      final p2 = widget.pois[i + 1];
      final dLat = (p2.lat - p1.lat) * math.pi / 180.0;
      final dLng = (p2.lng - p1.lng) * math.pi / 180.0;
      final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
          math.cos(p1.lat * math.pi / 180.0) *
              math.cos(p2.lat * math.pi / 180.0) *
              math.sin(dLng / 2) *
              math.sin(dLng / 2);
      final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
      total += earthRadiusKm * c;
    }
    return total;
  }

  int _getPeakElevation() {
    if (widget.pois.isEmpty) return 3726;
    int maxEle = widget.pois.first.elevationMdpl;
    for (final p in widget.pois) {
      if (p.elevationMdpl > maxEle) {
        maxEle = p.elevationMdpl;
      }
    }
    return maxEle;
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.pois.map((p) => LatLng(p.lat, p.lng)).toList();
    final center = _getInitialCenter();
    final totalDistance = _calculateTotalDistance();
    final peakElevation = _getPeakElevation();

    final markers = <Marker>[];
    for (int i = 0; i < widget.pois.length; i++) {
      final poi = widget.pois[i];
      markers.add(
        Marker(
          point: LatLng(poi.lat, poi.lng),
          width: 32,
          height: 32,
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              color: poi.isPrimary ? AppColors.brandBlue : AppColors.cardWhite,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.brandBlue,
                width: 2.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${i + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color:
                      poi.isPrimary ? AppColors.cardWhite : AppColors.brandBlue,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.eventNavyStart,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                backgroundColor: AppColors.pageBackground,
                initialCenter: center,
                initialZoom: 12.8,
                maxZoom: 18.0,
                onTap: (tapPosition, point) {
                  widget.onMapTap?.call(point);
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.viaja_app',
                  maxZoom: 18,
                ),
                if (points.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: points,
                        strokeWidth: 4.0,
                        color: AppColors.brandBlue,
                      ),
                    ],
                  ),
                MarkerLayer(markers: markers),
              ],
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() => _isSatellite = !_isSatellite);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _isSatellite
                            ? AppColors.brandBlue
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.layers_rounded,
                            size: 14,
                            color: _isSatellite
                                ? AppColors.cardWhite
                                : AppColors.brandBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isSatellite ? 'Satelit On' : 'Satelit',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _isSatellite
                                  ? AppColors.cardWhite
                                  : AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      setState(() => _isDrawMode = !_isDrawMode);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _isDrawMode
                            ? AppColors.brandBluePastel
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.gesture_rounded,
                            size: 14,
                            color: _isDrawMode
                                ? AppColors.brandBlueDark
                                : AppColors.brandBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isDrawMode ? 'Mode Draw On' : 'Mode Draw Off',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _isDrawMode
                                  ? AppColors.brandBlueDark
                                  : AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  InkWell(
                    onTap: _recenterMap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        size: 18,
                        color: AppColors.brandBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _recenterMap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.fullscreen_rounded,
                        size: 18,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'TOTAL JARAK',
                      '${totalDistance.toStringAsFixed(1)} km',
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: AppColors.slateBorder,
                    ),
                    _buildStatItem(
                      'ELEVASI PEAK',
                      '${peakElevation.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} mdpl',
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: AppColors.slateBorder,
                    ),
                    _buildStatItem(
                      'TITIK POI',
                      '${widget.pois.length} Titik',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: AppColors.slateTextLight,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.brandBlue,
          ),
        ),
      ],
    );
  }
}
