import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';

class HubMisiState {
  final int userLevel;
  final String eventRank;
  final int selectedRegionIndex;
  final List<String> regions;
  final List<QuestItem> regionalQuests;

  const HubMisiState({
    this.userLevel = 14,
    this.eventRank = '#18',
    this.selectedRegionIndex = 0,
    required this.regions,
    required this.regionalQuests,
  });

  HubMisiState copyWith({
    int? userLevel,
    String? eventRank,
    int? selectedRegionIndex,
    List<String>? regions,
    List<QuestItem>? regionalQuests,
  }) {
    return HubMisiState(
      userLevel: userLevel ?? this.userLevel,
      eventRank: eventRank ?? this.eventRank,
      selectedRegionIndex: selectedRegionIndex ?? this.selectedRegionIndex,
      regions: regions ?? this.regions,
      regionalQuests: regionalQuests ?? this.regionalQuests,
    );
  }
}

class HubMisiViewModel extends Notifier<HubMisiState> {
  @override
  HubMisiState build() {
    return const HubMisiState(
      userLevel: 14,
      eventRank: '#18',
      regions: [
        'Magelang (5)',
        'Semarang (4)',
        'Yogyakarta (6)',
        'Dieng (3)',
        'Banyuwangi (8)',
      ],
      regionalQuests: [
        QuestItem(
          id: '1',
          title: 'Jejak Tiga Candi',
          subtitle: 'Pawon · Mendut · Borobudur',
          xpReward: 600,
          currentProgress: 0,
          maxProgress: 3,
          waypointCount: 3,
          durationMinutes: 120,
          difficulty: MissionDifficulty.medium,
          badgeRarity: MissionRarity.epic,
          badgeTitle: 'Pejalan Tiga Candi',
          imagePath: 'assets/images/quest_tiga_candi.png',
        ),
        QuestItem(
          id: '2',
          title: 'Sunrise Setumbu',
          subtitle: 'Punthuk Setumbu',
          xpReward: 350,
          currentProgress: 0,
          maxProgress: 2,
          waypointCount: 2,
          durationMinutes: 90,
          difficulty: MissionDifficulty.easy,
          badgeRarity: MissionRarity.rare,
          badgeTitle: 'Pemburu Fajar',
          imagePath: 'assets/images/quest_sunrise_setumbu.png',
        ),
        QuestItem(
          id: '3',
          title: 'Rasa Magelang',
          subtitle: 'Kuliner khas Magelang',
          xpReward: 400,
          currentProgress: 0,
          maxProgress: 4,
          waypointCount: 4,
          durationMinutes: 60,
          difficulty: MissionDifficulty.easy,
          badgeRarity: MissionRarity.rare,
          badgeTitle: 'Penjelajah Rasa',
          imagePath: 'assets/images/quest_rasa_magelang.png',
        ),
        QuestItem(
          id: '4',
          title: 'Bukit Rhema',
          subtitle: 'Gereja Ayam & View Merapi',
          xpReward: 150,
          currentProgress: 0,
          maxProgress: 1,
          waypointCount: 1,
          durationMinutes: 45,
          difficulty: MissionDifficulty.easy,
          badgeRarity: MissionRarity.common,
          badgeTitle: 'Penjaga Bukit',
          imagePath: 'assets/images/quest_bukit_rhema.png',
        ),
        QuestItem(
          id: '5',
          title: 'Jelajah Dieng Kuno',
          subtitle: 'Dieng Plateau',
          xpReward: 800,
          currentProgress: 0,
          maxProgress: 5,
          waypointCount: 5,
          durationMinutes: 240,
          difficulty: MissionDifficulty.hard,
          requiredLevel: 16,
          imagePath: 'assets/images/quest_dieng_kuno.png',
        ),
      ],
    );
  }

  void selectRegion(int index) {
    state = state.copyWith(selectedRegionIndex: index);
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
}

final hubMisiViewModelProvider =
    NotifierProvider<HubMisiViewModel, HubMisiState>(HubMisiViewModel.new);
