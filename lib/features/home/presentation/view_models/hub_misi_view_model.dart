import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

class HubMisiState {
  final int userLevel;
  final String eventRank;
  final RegionItem selectedRegion;
  final List<RegionItem> regions;
  final MissionSortOption selectedSort;
  final List<QuestItem> regionalQuests;

  const HubMisiState({
    this.userLevel = 14,
    this.eventRank = '#18',
    required this.selectedRegion,
    required this.regions,
    this.selectedSort = MissionSortOption.nearest,
    required this.regionalQuests,
  });

  List<RegionDropdownItem> get regionOptions => List.unmodifiable([
        for (final region in regions)
          RegionDropdownItem(
            id: region.id,
            name: region.name,
            subtitle: region.province,
            count: region.missionCount,
          ),
      ]);

  HubMisiState copyWith({
    int? userLevel,
    String? eventRank,
    RegionItem? selectedRegion,
    List<RegionItem>? regions,
    MissionSortOption? selectedSort,
    List<QuestItem>? regionalQuests,
  }) {
    return HubMisiState(
      userLevel: userLevel ?? this.userLevel,
      eventRank: eventRank ?? this.eventRank,
      selectedRegion: selectedRegion ?? this.selectedRegion,
      regions: regions ?? this.regions,
      selectedSort: selectedSort ?? this.selectedSort,
      regionalQuests: regionalQuests ?? this.regionalQuests,
    );
  }
}

class HubMisiViewModel extends Notifier<HubMisiState> {
  late final MissionRepository _repository;

  @override
  HubMisiState build() {
    _repository = ref.watch(missionRepositoryProvider);
    final initialRegion = const RegionItem(
      id: 'magelang',
      name: 'Magelang, Jawa Tengah',
      shortName: 'Magelang',
      missionCount: 5,
    );
    _initData();
    return HubMisiState(
      userLevel: 14,
      eventRank: '#18',
      selectedRegion: initialRegion,
      regions: [initialRegion],
      selectedSort: MissionSortOption.nearest,
      regionalQuests: const [],
    );
  }

  Future<void> _initData() async {
    final regions = await _repository.getRegions();
    final defaultRegion = regions.isNotEmpty ? regions.first : state.selectedRegion;
    final quests = await _repository.getQuestsByRegion(defaultRegion.id);
    final sorted = _sortQuests(quests, state.selectedSort);
    state = state.copyWith(
      regions: regions,
      selectedRegion: defaultRegion,
      regionalQuests: sorted,
    );
  }

  Future<void> selectRegion(RegionItem region) async {
    final quests = await _repository.getQuestsByRegion(region.id);
    final sorted = _sortQuests(quests, state.selectedSort);
    state = state.copyWith(
      selectedRegion: region,
      regionalQuests: sorted,
    );
  }

  Future<void> selectRegionById(String id) async {
    final region = state.regions.where((r) => r.id == id).firstOrNull;
    if (region == null) return;
    await selectRegion(region);
  }

  void setSortOption(MissionSortOption sortOption) {
    final sorted = _sortQuests(List.of(state.regionalQuests), sortOption);
    state = state.copyWith(
      selectedSort: sortOption,
      regionalQuests: sorted,
    );
  }

  List<QuestItem> _sortQuests(List<QuestItem> list, MissionSortOption sortOption) {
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

