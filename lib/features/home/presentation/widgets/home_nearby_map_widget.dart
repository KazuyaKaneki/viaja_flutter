import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';

class _NearbySpot {
  final String title;
  final String? imagePath;
  final LatLng point;

  const _NearbySpot({required this.title, this.imagePath, required this.point});
}

const List<_NearbySpot> _nearbySpots = [
  _NearbySpot(
    title: 'Candi Borobudur',
    imagePath: 'assets/images/destination_borobudur.png',
    point: LatLng(-7.607874, 110.203751),
  ),
  _NearbySpot(title: 'Candi Pawon', point: LatLng(-7.603400, 110.219600)),
];

class HomeNearbyMapWidget extends ConsumerWidget {
  final bool isLocationEnabled;
  final VoidCallback? onEnableLocation;

  const HomeNearbyMapWidget({
    super.key,
    this.isLocationEnabled = true,
    this.onEnableLocation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userLocation = ref.watch(explorationUserLocationProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peta Terdekat',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              InkWell(
                onTap: () {
                  ref.read(homeViewModelProvider.notifier).setNavIndex(1);
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    'Buka Peta →',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.buttonBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  Positioned.fill(child: _buildMap(context, ref, userLocation)),
                  if (isLocationEnabled)
                    Positioned.fill(
                      child: GestureDetector(
                        key: const ValueKey('home-nearby-map-tap-area'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .setNavIndex(1),
                      ),
                    )
                  else
                    Positioned.fill(
                      child: _buildLocationDisabledOverlay(context),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(BuildContext context, WidgetRef ref, LatLng userLocation) {
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    const distance = Distance();

    return FlutterMap(
      options: MapOptions(
        backgroundColor: AppColors.pageBackground,
        initialCameraFit: CameraFit.coordinates(
          coordinates: [
            userLocation,
            for (final spot in _nearbySpots) spot.point,
          ],
          padding: const EdgeInsets.fromLTRB(36, 30, 96, 30),
          maxZoom: 16,
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        tileLayerBuilder(context),
        MarkerLayer(
          markers: [
            Marker(
              point: userLocation,
              width: 18,
              height: 18,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.brandBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardWhite, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
            if (isLocationEnabled)
              for (final spot in _nearbySpots)
                Marker(
                  point: spot.point,
                  width: 160,
                  height: 44,
                  child: Center(
                    child: _buildMapPin(
                      title: spot.title,
                      distance: _formatDistance(
                        distance.as(LengthUnit.Meter, userLocation, spot.point),
                      ),
                      imagePath: spot.imagePath,
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  Widget _buildLocationDisabledOverlay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.rewardAmberPastel,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                color: AppColors.rewardAmberDark,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aktifkan lokasi untuk melihat\nwaypoint di sekitarmu',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.slateTextMedium,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed:
                    onEnableLocation ??
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LocationPermissionView(),
                        ),
                      );
                    },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonBlue,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(
                  'Aktifkan Lokasi',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPin({
    required String title,
    required String distance,
    String? imagePath,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imagePath != null
                ? Image.asset(
                    imagePath,
                    width: 22,
                    height: 22,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 22,
                    height: 22,
                    color: AppColors.brandBluePastel,
                    child: const Icon(
                      Icons.temple_buddhist_rounded,
                      size: 14,
                      color: AppColors.brandBlue,
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  distance,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
