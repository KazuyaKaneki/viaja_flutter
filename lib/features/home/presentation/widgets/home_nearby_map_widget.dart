import 'package:viaja_app/core/utils/travel_formatters.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/domain/utils/home_destination_pool.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_playful_section_header.dart';

class _NearbySpot {
  final String title;
  final String? imagePath;
  final LatLng point;

  const _NearbySpot({required this.title, this.imagePath, required this.point});
}

/// Number of nearby destinations pinned on the Home mini map.
const int _nearbySpotCount = 2;

/// Maximum distance (in meters) for a destination to count as nearby (50 km,
/// matching the backend `/api/exploration/nearby` radius).
const double _nearbyMaxDistanceMeters = 50000;

/// Nearest destinations to [userLocation] within 50 km: everything Eksplorasi
/// knows (catalog and approved server destinations).
List<_NearbySpot> _spotsFor(WidgetRef ref, LatLng userLocation) {
  return [
    for (final (destination, _)
        in TravelFormatters.rank(
              userLocation,
              homeDestinationPool(
                ref.watch(explorationRepositoryProvider).getAllDestinations(),
              ),
            )
            .where((entry) => entry.$2 <= _nearbyMaxDistanceMeters)
            .take(_nearbySpotCount))
      _NearbySpot(
        title: destination.name,
        imagePath: destination.assetPath,
        point: LatLng(destination.latitude, destination.longitude),
      ),
  ];
}

class HomeNearbyMapWidget extends ConsumerWidget {
  final bool isLocationEnabled;
  final VoidCallback? onEnableLocation;
  final bool playful;

  const HomeNearbyMapWidget({
    super.key,
    this.isLocationEnabled = true,
    this.onEnableLocation,
    this.playful = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userLocation = ref.watch(explorationUserLocationProvider);
    if (playful) return _buildPlayful(context, ref, userLocation);
    final hPadding = ResponsiveLayout.horizontalPadding(context);
    final mapHeight = ResponsiveLayout.mapPreviewHeight(
      MediaQuery.sizeOf(context).width,
    );

    return Container(
      margin: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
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
            height: mapHeight,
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
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: const ValueKey('home-nearby-map-tap-area'),
                          onTap: () => ref
                              .read(homeViewModelProvider.notifier)
                              .setNavIndex(1),
                        ),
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
    final spots = _spotsFor(ref, userLocation);
    final tileLayerBuilder = ref.watch(tileLayerBuilderProvider);
    const distance = Distance();

    return FlutterMap(
      options: MapOptions(
        backgroundColor: AppColors.pageBackground,
        initialCameraFit: CameraFit.coordinates(
          coordinates: [userLocation, for (final spot in spots) spot.point],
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
              for (final spot in spots)
                Marker(
                  point: spot.point,
                  width: 160,
                  height: 44,
                  child: Center(
                    child: playful
                        ? _NumberedPin(number: spots.indexOf(spot) + 1)
                        : _buildMapPin(
                            title: spot.title,
                            distance: _formatDistance(
                              distance.as(
                                LengthUnit.Meter,
                                userLocation,
                                spot.point,
                              ),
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

  Widget _buildPlayful(
    BuildContext context,
    WidgetRef ref,
    LatLng userLocation,
  ) {
    final spots = _spotsFor(ref, userLocation);
    const distance = Distance();
    void openMap() => ref.read(homeViewModelProvider.notifier).setNavIndex(1);
    final hPadding = ResponsiveLayout.horizontalPadding(context);
    final mapHeight =
        (ResponsiveLayout.mapPreviewHeight(MediaQuery.sizeOf(context).width) -
                30)
            .clamp(150.0, 260.0);
    return Padding(
      key: const ValueKey('home-nearby-map-playful'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          HomePlayfulSectionHeader(
            title: 'Peta Terdekat',
            caption: spots.isEmpty
                ? 'Belum ada destinasi dalam radius 50 km'
                : '${spots.length} destinasi menunggu di sekitarmu',
            actionLabel: 'Buka Peta →',
            onAction: openMap,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: mapHeight,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(21),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: _buildMap(context, ref, userLocation),
                          ),
                          if (isLocationEnabled) ...[
                            Positioned.fill(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  key: const ValueKey(
                                    'home-nearby-map-tap-area',
                                  ),
                                  onTap: openMap,
                                ),
                              ),
                            ),
                            const Positioned(
                              left: 10,
                              top: 10,
                              child: IgnorePointer(child: _YouAreHereChip()),
                            ),
                          ] else
                            Positioned.fill(
                              child: _buildLocationDisabledOverlay(context),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (isLocationEnabled && spots.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_off_outlined,
                            size: 18,
                            color: AppColors.slateTextMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Belum ada destinasi dalam radius 50 km dari lokasimu.',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isLocationEnabled)
                    for (var i = 0; i < spots.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: AppColors.slateDivider,
                        ),
                      _NearbySpotRow(
                        number: i + 1,
                        spot: spots[i],
                        distanceLabel: _formatDistance(
                          distance.as(
                            LengthUnit.Meter,
                            userLocation,
                            spots[i].point,
                          ),
                        ),
                        onTap: openMap,
                      ),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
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
                      AppNav.push(
                        context,
                        AppRoutes.locationPermission,
                        fallback: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LocationPermissionView(),
                          ),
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
            child: DestinationImage(
              imagePath: imagePath,
              width: 22,
              height: 22,
              fit: BoxFit.cover,
              iconSize: 14,
              placeholderIcon: Icons.landscape_rounded,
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

class _YouAreHereChip extends StatelessWidget {
  const _YouAreHereChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.my_location_rounded,
            size: 13,
            color: AppColors.brandBlue,
          ),
          const SizedBox(width: 4),
          Text(
            'Kamu di sini',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberedPin extends StatelessWidget {
  final int number;

  const _NumberedPin({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.streakOrange,
        border: Border.all(color: AppColors.cardWhite, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.cardWhite,
        ),
      ),
    );
  }
}

class _NearbySpotRow extends StatelessWidget {
  final int number;
  final _NearbySpot spot;
  final String distanceLabel;
  final VoidCallback onTap;

  const _NearbySpotRow({
    required this.number,
    required this.spot,
    required this.distanceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            _NumberedPin(number: number),
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: DestinationImage(
                imagePath: spot.imagePath,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                iconSize: 20,
                placeholderIcon: Icons.landscape_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spot.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    '$distanceLabel dari lokasimu',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.slateTextLight,
            ),
          ],
        ),
      ),
    );
  }
}
