import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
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

/// Region the user picked in the dropdown; null until they pick one.
class ExplorationPickedRegionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String id) => state = id;

  void clear() => state = null;
}

final explorationPickedRegionProvider =
    NotifierProvider<ExplorationPickedRegionNotifier, String?>(
      ExplorationPickedRegionNotifier.new,
    );

/// The shown region: the user's pick, else the region of the live GPS
/// position, else Magelang. Derived, so it never lags behind the position.
class ExplorationSelectedRegionNotifier extends Notifier<RegionItem> {
  @override
  RegionItem build() {
    final regions = ref.watch(explorationRegionListProvider);
    final picked = ref.watch(explorationPickedRegionProvider);
    final live = ref.watch(
      userLocationProvider.select(
        (s) => s.fix != null && s.fix!.isLive ? s.fix!.latLng : null,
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
  }

  void select(RegionItem region) =>
      ref.read(explorationPickedRegionProvider.notifier).pick(region.id);

  RegionItem? selectById(String id) {
    final region = ref
        .read(explorationRegionsProvider)
        .where((r) => r.id == id)
        .firstOrNull;
    if (region != null) select(region);
    return region;
  }

  /// Switches to the region of [destination] (e.g. opened from search).
  void selectRegionOf(ExplorationDestination destination) {
    final id = ExplorationRegions.regionIdOf(destination);
    if (id != state.id) selectById(id);
  }

  /// Back to the automatic region (GPS or Magelang).
  void reset() => ref.read(explorationPickedRegionProvider.notifier).clear();
}

final explorationSelectedRegionProvider =
    NotifierProvider<ExplorationSelectedRegionNotifier, RegionItem>(
      ExplorationSelectedRegionNotifier.new,
    );

/// Every listed region has destinations; the default one too unless the
/// catalog is empty.
final isExplorationRegionCoveredProvider = Provider<bool>((ref) {
  final selected = ref.watch(explorationSelectedRegionProvider);
  return ref
      .watch(explorationRegionListProvider)
      .any((region) => region.id == selected.id);
});

/// Center of the nearby search: the user's position inside their own
/// region, the region center elsewhere. Null means "use the user".
final explorationSearchCenterProvider = Provider<LatLng?>((ref) {
  final selected = ref.watch(explorationSelectedRegionProvider);
  final regions = ref.watch(explorationRegionListProvider);
  final region = regions.where((r) => r.id == selected.id).firstOrNull;
  if (region == null) return null;
  final user = ref.watch(explorationUserLocationProvider);
  final userRegion = ExplorationRegions.nearest(regions, user);
  return userRegion?.id == region.id ? null : region.center;
});

final explorationRegionOptionsProvider = Provider<List<RegionDropdownItem>>((
  ref,
) {
  final regions = ref.watch(explorationRegionListProvider);
  if (regions.isEmpty) {
    return const [
      RegionDropdownItem(
        id: explorationCoveredRegionId,
        name: 'Magelang, Jawa Tengah',
        subtitle: 'Jawa Tengah',
        count: 0,
      ),
    ];
  }
  return List.unmodifiable([
    for (final region in regions)
      RegionDropdownItem(
        id: region.id,
        name: region.name,
        subtitle: region.province,
        count: region.destinationCount,
      ),
  ]);
});
