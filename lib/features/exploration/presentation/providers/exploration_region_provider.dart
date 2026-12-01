import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

/// Region shown until a live GPS fix picks the nearest one.
const String explorationCoveredRegionId = 'magelang';

const RegionItem explorationDefaultRegion = RegionItem(
  id: explorationCoveredRegionId,
  name: 'Magelang, Jawa Tengah',
  shortName: 'Magelang',
  missionCount: 5,
);

/// Regions built from every destination the app knows (catalog and server).
final explorationRegionListProvider = Provider<List<ExplorationRegion>>((ref) {
  final repository = ref.watch(explorationRepositoryProvider);
  return ExplorationRegions.build(repository.getAllDestinations());
});

final explorationRegionsProvider = Provider<List<RegionItem>>((ref) {
  return [
    for (final region in ref.watch(explorationRegionListProvider))
      region.toItem(),
  ];
});

ExplorationRegion? explorationRegionById(Ref ref, String id) => ref
    .read(explorationRegionListProvider)
    .where((region) => region.id == id)
    .firstOrNull;

/// Region the user picked (dropdown, or a destination opened from
/// elsewhere); null while the region follows GPS. All region actions live
/// here so nothing reads the derived region's own state while it builds.
class ExplorationPickedRegionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Picks the region [id]; returns it, or null when no destination is in
  /// such a region.
  RegionItem? selectById(String id) {
    if (id == ExplorationRegions.allRegionId) {
      final totalCount = ref
          .read(explorationRepositoryProvider)
          .getAllDestinations()
          .length;
      state = ExplorationRegions.allRegionId;
      ref.read(explorationSearchedPlaceProvider.notifier).clear();
      return RegionItem(
        id: ExplorationRegions.allRegionId,
        name: 'Semua Destinasi',
        shortName: 'Semua',
        missionCount: totalCount,
      );
    }
    final region = ref
        .read(explorationRegionsProvider)
        .where((r) => r.id == id)
        .firstOrNull;
    if (region != null) {
      state = region.id;
      ref.read(explorationSearchedPlaceProvider.notifier).clear();
    }
    return region;
  }

  /// Switches to the region of [destination] (e.g. opened from search).
  void selectRegionOf(ExplorationDestination destination) {
    final destinations = ref
        .read(explorationRepositoryProvider)
        .getAllDestinations();
    final idMap = ExplorationRegions.regionIdMap(destinations);
    selectById(idMap[destination.id] ?? ExplorationRegions.regionIdOf(destination));
  }

  /// Back to the automatic region (GPS or Magelang).
  void reset() {
    state = null;
    ref.read(explorationSearchedPlaceProvider.notifier).clear();
  }
}

final explorationPickedRegionProvider =
    NotifierProvider<ExplorationPickedRegionNotifier, String?>(
      ExplorationPickedRegionNotifier.new,
    );

/// Radius around a searched place (shared with Beranda and Hub Misi).
const double explorationSearchedPlaceRadiusKm = searchedPlaceRadiusKm;

final explorationSearchedPlaceProvider =
    NotifierProvider<SearchedPlaceNotifier, GeoPlace?>(
      SearchedPlaceNotifier.new,
    );

/// Destinations within [explorationSearchedPlaceRadiusKm] of the searched
/// place, 0 when no place is searched.
final explorationSearchedPlaceCountProvider = Provider<int>((ref) {
  final place = ref.watch(explorationSearchedPlaceProvider);
  if (place == null) return 0;
  final destinations = ref
      .watch(explorationRepositoryProvider)
      .getAllDestinations();
  return destinations
      .where((d) => isNearPlace(place, d.latitude, d.longitude))
      .length;
});

/// Id of the stand-in region while a place is searched.
const String explorationSearchedPlaceRegionId = 'search-place';

/// The shown region: the user's pick, else the region of the live GPS
/// position, else Magelang. A plain derived value, so it never lags behind
/// the position and has no state to read before it is built.
final explorationSelectedRegionProvider = Provider<RegionItem>((ref) {
  final searched = ref.watch(explorationSearchedPlaceProvider);
  if (searched != null) {
    return RegionItem(
      id: explorationSearchedPlaceRegionId,
      name: searched.fullName,
      shortName: searched.name,
      missionCount: ref.watch(explorationSearchedPlaceCountProvider),
    );
  }
  final regions = ref.watch(explorationRegionListProvider);
  final picked = ref.watch(explorationPickedRegionProvider);
  if (picked == ExplorationRegions.allRegionId) {
    final totalCount = regions.fold<int>(0, (s, r) => s + r.destinationCount);
    return RegionItem(
      id: ExplorationRegions.allRegionId,
      name: 'Semua Destinasi',
      shortName: 'Semua',
      missionCount: totalCount,
    );
  }
  // Coarse (about 550 m) so GPS jitter does not recompute the region on
  // every fix; a region never needs metre precision.
  final live = ref.watch(
    userLocationProvider.select(
      (s) => s.fix != null && s.fix!.isLive
          ? roundToCoarseGrid(s.fix!.latLng)
          : null,
    ),
  );
  final pickedRegion = regions.where((r) => r.id == picked).firstOrNull;
  if (pickedRegion != null) return pickedRegion.toItem();
  final gpsRegion = live == null
      ? null
      : ExplorationRegions.nearest(regions, live);
  if (gpsRegion != null) return gpsRegion.toItem();
  return regions
          .where((r) => r.id == explorationCoveredRegionId)
          .firstOrNull
          ?.toItem() ??
      explorationDefaultRegion;
});

/// Every listed region has destinations; the default one too unless the
/// catalog is empty.
final isExplorationRegionCoveredProvider = Provider<bool>((ref) {
  if (ref.watch(explorationSearchedPlaceProvider) != null) {
    return ref.watch(explorationSearchedPlaceCountProvider) > 0;
  }
  final selected = ref.watch(explorationSelectedRegionProvider);
  final regions = ref.watch(explorationRegionListProvider);
  if (selected.id == ExplorationRegions.allRegionId) {
    return regions.isNotEmpty;
  }
  return regions.any((region) => region.id == selected.id);
});

/// A region whose center is this close to the user counts as the user's own
/// region: the nearby search is measured from the user, not the region center.
/// Without it a region center (the mean of its destinations) can sit more than
/// the radius away from a destination that is right next to the user, and the
/// destination would vanish from the nearby list.
const double explorationNearRegionKm = 25;

/// Center of the nearby search: the user's position inside their own
/// region (or close to its center), the region center elsewhere. Null means
/// "use the user".
final explorationSearchCenterProvider = Provider<LatLng?>((ref) {
  final searched = ref.watch(explorationSearchedPlaceProvider);
  if (searched != null) return searched.latLng;
  final selected = ref.watch(explorationSelectedRegionProvider);
  if (selected.id == ExplorationRegions.allRegionId) return null;
  final regions = ref.watch(explorationRegionListProvider);
  final region = regions.where((r) => r.id == selected.id).firstOrNull;
  if (region == null) return null;
  final user = ref.watch(explorationUserLocationProvider);
  final userRegion = ExplorationRegions.nearest(regions, user);
  if (userRegion?.id == region.id) return null;
  final metersToRegion = HaversineDistanceCalculator.calculateDistanceMeters(
    user.latitude,
    user.longitude,
    region.latitude,
    region.longitude,
  );
  return metersToRegion / 1000 <= explorationNearRegionKm
      ? null
      : region.center;
});

final explorationRegionOptionsProvider = Provider<List<RegionDropdownItem>>((
  ref,
) {
  final regions = ref.watch(explorationRegionListProvider);
  final totalCount = regions.fold<int>(0, (s, r) => s + r.destinationCount);
  if (regions.isEmpty) {
    return const [
      RegionDropdownItem.all(name: 'Semua Destinasi', count: 0),
      RegionDropdownItem(
        id: explorationCoveredRegionId,
        name: 'Magelang, Jawa Tengah',
        subtitle: 'Jawa Tengah',
        count: 0,
      ),
    ];
  }
  return List.unmodifiable([
    RegionDropdownItem.all(name: 'Semua Destinasi', count: totalCount),
    for (final region in regions)
      RegionDropdownItem(
        id: region.id,
        name: region.name,
        subtitle: region.province,
        count: region.destinationCount,
      ),
  ]);
});
