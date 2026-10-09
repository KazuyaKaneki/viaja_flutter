import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';

class HubMisiState {
  final int selectedRegionIndex;
  final List<String> regions;
  final List<QuestItem> regionalQuests;

  const HubMisiState({
    this.selectedRegionIndex = 0,
    required this.regions,
    required this.regionalQuests,
  });

  HubMisiState copyWith({
    int? selectedRegionIndex,
    List<String>? regions,
    List<QuestItem>? regionalQuests,
  }) {
    return HubMisiState(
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
          badgeRarity: 'Epic',
          badgeTitle: 'Lencana: Pejalan Tiga Candi',
          imagePath: 'assets/images/quest_tiga_candi.png',
          duration: '±2j',
          difficulty: 'Sedang',
        ),
        QuestItem(
          id: '2',
          title: 'Sunrise Setumbu',
          subtitle: 'Punthuk Setumbu',
          xpReward: 350,
          currentProgress: 0,
          maxProgress: 2,
          badgeRarity: 'Rare',
          badgeTitle: 'Lencana: Pemburu Fajar',
          imagePath: 'assets/images/quest_sunrise_setumbu.png',
          duration: '±1j 30m',
          difficulty: 'Mudah',
        ),
        QuestItem(
          id: '3',
          title: 'Rasa Magelang',
          subtitle: 'Kuliner khas Magelang',
          xpReward: 400,
          currentProgress: 0,
          maxProgress: 4,
          badgeTitle: 'Lencana: Penjelajah Rasa',
          imagePath: 'assets/images/quest_rasa_magelang.png',
        ),
        QuestItem(
          id: '4',
          title: 'Bukit Rhema',
          subtitle: 'Gereja Ayam & View Merapi',
          xpReward: 150,
          currentProgress: 0,
          maxProgress: 1,
          badgeRarity: 'Common',
          badgeTitle: 'Lencana: Penjaga Bukit',
          imagePath: 'assets/images/quest_bukit_rhema.png',
          duration: '±45m',
        ),
        QuestItem(
          id: '5',
          title: 'Jelajah Dieng Kuno',
          subtitle: 'Dieng Plateau',
          xpReward: 800,
          currentProgress: 0,
          maxProgress: 5,
          difficulty: 'Tantangan',
          badgeTitle: 'Butuh Level 16',
          imagePath: 'assets/images/quest_dieng_kuno.png',
          duration: '±4j',
        ),
      ],
    );
  }

  void selectRegion(int index) {
    state = state.copyWith(selectedRegionIndex: index);
  }
}

final hubMisiViewModelProvider =
    NotifierProvider<HubMisiViewModel, HubMisiState>(HubMisiViewModel.new);
