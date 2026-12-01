import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/data/repositories/quest_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/core/config/sample_data.dart';

class HubMisiState {
  final int userLevel;
  final RegionItem selectedRegion;
  final List<RegionItem> regions;
  final MissionSortOption selectedSort;
  final List<QuestItem> regionalQuests;

  /// True when the quests come from the server (signed in); false for the
  /// sample quests shown signed out or offline.
  final bool isServerBacked;

  /// Every server quest, all regions (empty for the sample quests).
  final List<QuestItem> serverQuests;

  const HubMisiState({
    this.userLevel = initialUserLevel,
    required this.selectedRegion,
    required this.regions,
    this.selectedSort = MissionSortOption.nearest,
    required this.regionalQuests,
    this.isServerBacked = false,
    this.serverQuests = const [],
  });

  /// The server quest being played: started, not finished, the one closest
  /// to done first. Null for the sample quests or when none is started.
  QuestItem? get ongoingQuest {
    if (!isServerBacked) return null;
    QuestItem? best;
    for (final quest in serverQuests) {
      if (!quest.isInProgress) continue;
      if (best == null || quest.progressRatio > best.progressRatio) {
        best = quest;
      }
    }
    return best;
  }

  List<RegionDropdownItem> get regionOptions {
    final totalCount = regions.fold<int>(0, (s, r) => s + r.missionCount);
    return List.unmodifiable([
      RegionDropdownItem.all(count: totalCount),
      for (final region in regions)
        RegionDropdownItem(
          id: region.id,
          name: region.name,
          subtitle: region.province,
          count: region.missionCount,
        ),
    ]);
  }

  HubMisiState copyWith({
    int? userLevel,
    RegionItem? selectedRegion,
    List<RegionItem>? regions,
    MissionSortOption? selectedSort,
    List<QuestItem>? regionalQuests,
    bool? isServerBacked,
    List<QuestItem>? serverQuests,
  }) {
    return HubMisiState(
      userLevel: userLevel ?? this.userLevel,
      selectedRegion: selectedRegion ?? this.selectedRegion,
      regions: regions ?? this.regions,
      selectedSort: selectedSort ?? this.selectedSort,
      regionalQuests: regionalQuests ?? this.regionalQuests,
      isServerBacked: isServerBacked ?? this.isServerBacked,
      serverQuests: serverQuests ?? this.serverQuests,
    );
  }
}

/// Hub Misi quests. Signed in, the quests, their regions and progress come
/// from the server; signed out or offline, the sample quests are shown.
class HubMisiViewModel extends Notifier<HubMisiState> {
  late MissionRepository _repository;

  /// A region is the user's own when its nearest quest is this close.
  static const double _ownRegionMaxKm = 50;

  @override
  HubMisiState build() {
    _repository = ref.watch(missionRepositoryProvider);
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasOnline = previous?.value?.hasAccessToken ?? false;
      final isOnline = next.value?.hasAccessToken ?? false;
      if (wasOnline != isOnline) Future.microtask(_load);
    });
    ref.listen<int>(userProgressProvider.select((p) => p.level), (_, level) {
      state = state.copyWith(userLevel: level);
    });
    final initialRegion = SampleData.enabled
        ? const RegionItem(
            id: 'magelang',
            name: 'Magelang, Jawa Tengah',
            shortName: 'Magelang',
            missionCount: 5,
          )
        : const RegionItem(
            id: '',
            name: 'Belum ada misi',
            shortName: 'Wilayah',
            missionCount: 0,
          );
    _load();
    return HubMisiState(
      userLevel: ref.read(userProgressProvider).level,
      selectedRegion: initialRegion,
      regions: [initialRegion],
      selectedSort: MissionSortOption.nearest,
      regionalQuests: const [],
    );
  }

  bool get _isOnline {
    final session = ref.read(sessionProvider).value;
    return session != null && session.isLoggedIn && session.hasAccessToken;
  }

  /// Re-reads the quests (e.g. after a waypoint is verified).
  Future<void> refresh() => _load();

  Future<void> _load() async {
    if (_isOnline) {
      try {
        final quests = await ref.read(questRemoteRepositoryProvider).fetch();
        if (!ref.mounted) return;
        if (quests.isNotEmpty) {
          _applyServerQuests(quests);
          return;
        }
      } catch (_) {
        // Offline or server error: fall back to the sample quests.
      }
      if (!ref.mounted) return;
    }
    await _loadSample();
  }

  Future<void> _loadSample() async {
    final regions = await _repository.getRegions();
    if (!ref.mounted) return;
    final defaultRegion = regions.isNotEmpty
        ? regions.first
        : state.selectedRegion;
    final quests = await _repository.getQuestsByRegion(defaultRegion.id);
    if (!ref.mounted) return;
    final sorted = sortQuests(quests, state.selectedSort);
    state = state.copyWith(
      regions: regions,
      selectedRegion: defaultRegion,
      regionalQuests: sorted,
      isServerBacked: false,
      serverQuests: const [],
    );
  }

  void _applyServerQuests(List<QuestItem> fetched) {
    final position = ref.read(userLocationProvider).effectiveFix.latLng;
    final destinations = ref
        .read(explorationRepositoryProvider)
        .getAllDestinations();
    final expRegions = ExplorationRegions.build(destinations);
    final destRegionIdMap = ExplorationRegions.regionIdMap(destinations);
    final quests = [
      for (final quest in fetched)
        QuestRemoteRepository.reconcileRegion(
          _withDistance(quest, position),
          destinations: destinations,
          expRegions: expRegions,
          destRegionIdMap: destRegionIdMap,
        ),
    ];
    final regions = QuestRemoteRepository.regionsOf(quests);
    final previous = state.isServerBacked
        ? (state.selectedRegion.id == RegionDropdownItem.allId
              ? state.selectedRegion
              : regions
                    .where((r) => r.id == state.selectedRegion.id)
                    .firstOrNull)
        : null;
    final selected =
        previous ?? _ownRegion(quests, regions) ?? regions.first;
    final visible = selected.id == RegionDropdownItem.allId
        ? quests
        : quests.where((q) => q.regionId == selected.id).toList();
    state = state.copyWith(
      regions: regions,
      selectedRegion: selected,
      regionalQuests: sortQuests(visible, state.selectedSort),
      isServerBacked: true,
      serverQuests: quests,
    );
  }

  /// Keeps the server distance (sample quests) when the quest has no position.
  QuestItem _withDistance(QuestItem quest, LatLng position) {
    if (!quest.hasCoordinates) return quest;
    final meters = HaversineDistanceCalculator.calculateDistanceMeters(
      position.latitude,
      position.longitude,
      quest.latitude!,
      quest.longitude!,
    );
    return quest.copyWith(distanceKm: meters / 1000);
  }

  /// Region of the quest nearest to the user, when it is close enough.
  RegionItem? _ownRegion(List<QuestItem> quests, List<RegionItem> regions) {
    QuestItem? nearest;
    for (final quest in quests) {
      if (!quest.hasCoordinates) continue;
      if (nearest == null || quest.distanceKm < nearest.distanceKm) {
        nearest = quest;
      }
    }
    if (nearest == null || nearest.distanceKm > _ownRegionMaxKm) return null;
    final regionId = nearest.regionId;
    return regions.where((r) => r.id == regionId).firstOrNull;
  }

  Future<void> selectRegion(RegionItem region) async {
    if (state.isServerBacked) {
      final quests = region.id == RegionDropdownItem.allId
          ? state.serverQuests
          : state.serverQuests
                .where((q) => q.regionId == region.id)
                .toList();
      state = state.copyWith(
        selectedRegion: region,
        regionalQuests: sortQuests(quests, state.selectedSort),
      );
      return;
    }
    if (region.id == RegionDropdownItem.allId) {
      final allQuests = <QuestItem>[];
      for (final r in state.regions) {
        allQuests.addAll(await _repository.getQuestsByRegion(r.id));
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        selectedRegion: region,
        regionalQuests: sortQuests(allQuests, state.selectedSort),
      );
      return;
    }
    final quests = await _repository.getQuestsByRegion(region.id);
    if (!ref.mounted) return;
    final sorted = sortQuests(quests, state.selectedSort);
    state = state.copyWith(selectedRegion: region, regionalQuests: sorted);
  }

  Future<void> selectRegionById(String id) async {
    if (id == RegionDropdownItem.allId) {
      final totalCount = state.regions.fold<int>(
        0,
        (s, r) => s + r.missionCount,
      );
      await selectRegion(
        RegionItem(
          id: RegionDropdownItem.allId,
          name: 'Semua Wilayah',
          shortName: 'Semua',
          missionCount: totalCount,
        ),
      );
      return;
    }
    final region = state.regions.where((r) => r.id == id).firstOrNull;
    if (region == null) return;
    await selectRegion(region);
  }

  void setSortOption(MissionSortOption sortOption) {
    final sorted = sortQuests(List.of(state.regionalQuests), sortOption);
    state = state.copyWith(selectedSort: sortOption, regionalQuests: sorted);
  }

  List<QuestItem> sortQuests(
    List<QuestItem> list,
    MissionSortOption sortOption,
  ) {
    final sorted = List<QuestItem>.from(list);
    switch (sortOption) {
      case MissionSortOption.nearest:
        sorted.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        break;
      case MissionSortOption.highestXp:
        sorted.sort((a, b) => b.xpReward.compareTo(a.xpReward));
        break;
      case MissionSortOption.shortestDuration:
        sorted.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
        break;
    }
    return sorted;
  }

  String formatDuration(int minutes) {
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes > 0) {
        return '±${hours}j ${remainingMinutes}m';
      }
      return '±${hours}j';
    }
    return '±${minutes}m';
  }

  String formatDifficulty(MissionDifficulty difficulty) {
    switch (difficulty) {
      case MissionDifficulty.easy:
        return 'Mudah';
      case MissionDifficulty.medium:
        return 'Sedang';
      case MissionDifficulty.hard:
        return 'Tantangan';
    }
  }

  String formatRarity(MissionRarity rarity) {
    switch (rarity) {
      case MissionRarity.common:
        return 'Common';
      case MissionRarity.rare:
        return 'Rare';
      case MissionRarity.epic:
        return 'Epic';
      case MissionRarity.legendary:
        return 'Legendary';
    }
  }

  String getSortLabel(MissionSortOption sortOption) {
    switch (sortOption) {
      case MissionSortOption.nearest:
        return 'Terdekat';
      case MissionSortOption.highestXp:
        return 'XP tertinggi';
      case MissionSortOption.shortestDuration:
        return 'Durasi tersingkat';
    }
  }
}

final hubMisiViewModelProvider =
    NotifierProvider<HubMisiViewModel, HubMisiState>(HubMisiViewModel.new);
final hubMisiProvider = hubMisiViewModelProvider;

/// Place searched for on Hub Misi; leaves the other pages untouched.
final hubSearchedPlaceProvider =
    NotifierProvider<SearchedPlaceNotifier, GeoPlace?>(
      SearchedPlaceNotifier.new,
    );

/// Quests shown in the list: the selected region's, or, while a place is
/// searched, every quest within [searchedPlaceRadiusKm] of it with its
/// distance measured from that place, in the chosen order.
final hubVisibleQuestsProvider = Provider<List<QuestItem>>((ref) {
  final state = ref.watch(hubMisiViewModelProvider);
  final place = ref.watch(hubSearchedPlaceProvider);
  if (place == null) return state.regionalQuests;
  final pool = state.isServerBacked ? state.serverQuests : state.regionalQuests;
  final near = [
    for (final quest in pool)
      if (quest.hasCoordinates &&
          isNearPlace(place, quest.latitude!, quest.longitude!))
        quest.copyWith(
          distanceKm: kmFromPlace(place, quest.latitude!, quest.longitude!),
        ),
  ];
  return List.unmodifiable(
    ref
        .read(hubMisiViewModelProvider.notifier)
        .sortQuests(near, state.selectedSort),
  );
});
