import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

const String explorationCoveredRegionId = 'magelang';

const RegionItem explorationDefaultRegion = RegionItem(
  id: explorationCoveredRegionId,
  name: 'Magelang, Jawa Tengah',
  shortName: 'Magelang',
  missionCount: 5,
);

final explorationRegionsProvider = FutureProvider<List<RegionItem>>((ref) {
  return ref.watch(missionRepositoryProvider).getRegions();
});

class ExplorationSelectedRegionNotifier extends Notifier<RegionItem> {
  @override
  RegionItem build() => explorationDefaultRegion;

  void select(RegionItem region) => state = region;

  RegionItem? selectById(String id) {
    final regions =
        ref.read(explorationRegionsProvider).value ?? const <RegionItem>[];
    final region = [
      ...regions,
      explorationDefaultRegion,
    ].where((r) => r.id == id).firstOrNull;
    if (region != null) state = region;
    return region;
  }

  void reset() => state = explorationDefaultRegion;
}

final explorationSelectedRegionProvider =
    NotifierProvider<ExplorationSelectedRegionNotifier, RegionItem>(
      ExplorationSelectedRegionNotifier.new,
    );

final isExplorationRegionCoveredProvider = Provider<bool>((ref) {
  return ref.watch(explorationSelectedRegionProvider).id ==
      explorationCoveredRegionId;
});

final explorationRegionOptionsProvider =
    Provider.family<List<RegionDropdownItem>, int>((ref, coveredCount) {
      final regions = ref
          .watch(explorationRegionsProvider)
          .maybeWhen(
            data: (items) => items.isEmpty ? [explorationDefaultRegion] : items,
            orElse: () => const [explorationDefaultRegion],
          );
      return List.unmodifiable([
        for (final region in regions)
          RegionDropdownItem(
            id: region.id,
            name: region.name,
            subtitle: region.province,
            count: region.id == explorationCoveredRegionId ? coveredCount : 0,
          ),
      ]);
    });
