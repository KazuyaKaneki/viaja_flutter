import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/core/widgets/location_search_box.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';

/// Full-screen map where the contributor places one point. The map owns every
/// gesture here, so panning and zooming never fight a scrolling page.
/// Pops with the chosen [LatLng], or null when the contributor backs out.
class ContributorMapPickerPage extends ConsumerStatefulWidget {
  final String title;
  final LatLng? selected;
  final LatLng startCenter;
  final List<LatLng> otherPoints;
  final int? radiusMeters;

  /// Replaces the built-in place search field when given.
  final Widget? searchBar;

  const ContributorMapPickerPage({
    super.key,
    required this.title,
    required this.selected,
    required this.startCenter,
    this.otherPoints = const [],
    this.radiusMeters,
    this.searchBar,
  });

  @override
  ConsumerState<ContributorMapPickerPage> createState() =>
      _ContributorMapPickerPageState();
}

class _ContributorMapPickerPageState
    extends ConsumerState<ContributorMapPickerPage> {
  static const double _minZoom = 5;
  static const double _maxZoom = 18;

  final _mapController = MapController();
  LatLng? _picked;
  LatLng? _searchedPoint;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _picked = widget.selected;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    _mapController.move(
      camera.center,
      (camera.zoom + delta).clamp(_minZoom, _maxZoom),
    );
  }

  /// Moves the camera to a searched place. The point is not chosen for the
  /// contributor: they still tap the map to place it.
  void _goToPlace(GeoPlace place) {
    setState(() => _searchedPoint = place.latLng);
    _mapController.move(
      place.latLng,
      _mapController.camera.zoom < 15 ? 15 : _mapController.camera.zoom,
    );
  }

  /// Moves to the user's GPS position. Uses the app's location provider, so
  /// the OS permission dialog only shows when access was never granted.
  Future<void> _goToMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final notifier = ref.read(userLocationProvider.notifier);
    var state = ref.read(userLocationProvider);
    var fix = state.demoFix ?? state.fix;
    if (fix == null) {
      await notifier.requestAccess();
      await notifier.refreshFix();
      if (!mounted) return;
      state = ref.read(userLocationProvider);
      fix = state.demoFix ?? state.fix;
    }
    if (!mounted) return;
    setState(() => _locating = false);
    if (fix == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Lokasi belum tersedia. Nyalakan GPS dan izinkan akses lokasi.',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          ),
        );
      return;
    }
    _mapController.move(
      fix.latLng,
      _mapController.camera.zoom < 16 ? 16 : _mapController.camera.zoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tileLayer = ref.watch(tileLayerBuilderProvider);
    final picked = _picked;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              key: const ValueKey('contributor-map-picker-map'),
              mapController: _mapController,
              options: MapOptions(
                initialCenter: picked ?? widget.startCenter,
                initialZoom: 16,
                minZoom: _minZoom,
                maxZoom: _maxZoom,
                onTap: (_, point) => setState(() => _picked = point),
              ),
              children: [
                tileLayer(context),
                if (picked != null && widget.radiusMeters != null)
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: picked,
                        radius: widget.radiusMeters!.toDouble(),
                        useRadiusInMeter: true,
                        color: AppColors.brandBlue.withValues(alpha: 0.15),
                        borderColor: AppColors.brandBlue,
                        borderStrokeWidth: 1.5,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    for (final point in widget.otherPoints)
                      Marker(
                        point: point,
                        width: 16,
                        height: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.slateTextLight,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.cardWhite,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    if (_searchedPoint != null)
                      Marker(
                        key: const ValueKey('contributor-map-picker-search-pin'),
                        point: _searchedPoint!,
                        width: 30,
                        height: 30,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.place_rounded,
                          size: 30,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    if (picked != null)
                      Marker(
                        key: const ValueKey('contributor-map-picker-marker'),
                        point: picked,
                        width: 40,
                        height: 40,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.location_on_rounded,
                          size: 40,
                          color: AppColors.badgeRed,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: ResponsiveCenter(
              maxWidth: 560,
              child:
                  widget.searchBar ??
                  LocationSearchBox(
                    key: const ValueKey('contributor-map-picker-search'),
                    near: _searchedPoint ?? picked ?? widget.startCenter,
                    maxResultsHeight: 280,
                    onPlaceSelected: _goToPlace,
                  ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 132,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapButton(
                  key: const ValueKey('picker-my-location'),
                  tooltip: 'Lokasi saya',
                  icon: Icons.my_location_rounded,
                  isBusy: _locating,
                  onTap: _goToMyLocation,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  key: const ValueKey('picker-zoom-in'),
                  tooltip: 'Perbesar',
                  icon: Icons.add_rounded,
                  onTap: () => _zoomBy(1),
                ),
                const SizedBox(height: 8),
                _MapButton(
                  key: const ValueKey('picker-zoom-out'),
                  tooltip: 'Perkecil',
                  icon: Icons.remove_rounded,
                  onTap: () => _zoomBy(-1),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ResponsiveCenter(
              maxWidth: 520,
              child: ClippedSheetSurface(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              color: context.cardBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 12,
                  offset: Offset(0, -2),
                ),
              ],
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      picked == null
                          ? 'Ketuk peta untuk menaruh titik'
                          : 'Titik: ${picked.latitude.toStringAsFixed(5)}, '
                                '${picked.longitude.toStringAsFixed(5)}',
                      key: const ValueKey('contributor-map-picker-status'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      key: const ValueKey('picker-use-point'),
                      onPressed: picked == null
                          ? null
                          : () => AppNav.pop(context, picked),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(
                        'Pakai titik ini',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                        ),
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
}

class _MapButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool isBusy;

  const _MapButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.cardBg,
      elevation: 3,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, color: context.brandColor),
      ),
    );
  }
}
