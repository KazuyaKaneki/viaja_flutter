import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/core/config/sample_data.dart';

abstract class MissionRepository {
  Future<List<DailyMission>> getDailyMissions();
  Future<List<RegionItem>> getRegions();
  Future<List<QuestItem>> getQuestsByRegion(String regionId);
  Future<void> toggleDailyMission(String id);
  Future<void> completeDailyMission(String id);
}

class MockMissionRepository implements MissionRepository {
  List<DailyMission> _dailyMissions = const [
    DailyMission(
      id: 'dm-1',
      title: 'Login ke Viaja',
      subtitle: 'Masuk ke aplikasi hari ini',
      xpReward: 10,
      isCompleted: true,
      type: DailyMissionType.login,
    ),
    DailyMission(
      id: 'dm-2',
      title: 'Beri 3 suka',
      subtitle: 'Beri suka di postingan penjelajah lain',
      xpReward: 15,
      isCompleted: false,
      currentProgress: 2,
      targetProgress: 3,
      type: DailyMissionType.stamp,
    ),
    DailyMission(
      id: 'dm-3',
      title: 'Bagikan 1 postingan',
      subtitle: 'Ceritakan perjalananmu ke Feeds',
      xpReward: 25,
      isCompleted: false,
      actionText: 'Bagikan',
      type: DailyMissionType.share,
    ),
  ];

  static const List<RegionItem> _regions = [
    RegionItem(
      id: 'magelang',
      name: 'Magelang, Jawa Tengah',
      shortName: 'Magelang',
      missionCount: 5,
    ),
    RegionItem(
      id: 'semarang',
      name: 'Semarang, Jawa Tengah',
      shortName: 'Semarang',
      missionCount: 4,
    ),
    RegionItem(
      id: 'yogyakarta',
      name: 'Yogyakarta, D.I. Yogyakarta',
      shortName: 'Yogyakarta',
      missionCount: 6,
    ),
    RegionItem(
      id: 'dieng',
      name: 'Dieng, Jawa Tengah',
      shortName: 'Dieng',
      missionCount: 3,
    ),
  ];

  static const List<QuestItem> _allQuests = [
    QuestItem(
      id: 'mgl-1',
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
      regionId: 'magelang',
      distanceKm: 0.8,
    ),
    QuestItem(
      id: 'mgl-2',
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
      regionId: 'magelang',
      distanceKm: 2.4,
    ),
    QuestItem(
      id: 'mgl-3',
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
      regionId: 'magelang',
      distanceKm: 3.1,
    ),
    QuestItem(
      id: 'mgl-4',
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
      regionId: 'magelang',
      distanceKm: 4.5,
    ),
    QuestItem(
      id: 'mgl-5',
      title: 'Jejak Merapi Magelang',
      subtitle: 'Kawasan Lereng Merapi',
      xpReward: 500,
      currentProgress: 0,
      maxProgress: 3,
      waypointCount: 3,
      durationMinutes: 150,
      difficulty: MissionDifficulty.hard,
      badgeRarity: MissionRarity.epic,
      badgeTitle: 'Penjelajah Lahar',
      imagePath: 'assets/images/destination_borobudur.png',
      regionId: 'magelang',
      distanceKm: 7.2,
    ),
    QuestItem(
      id: 'smg-1',
      title: 'Rahasia Lawang Sewu',
      subtitle: 'Ikon Pintu Seribu',
      xpReward: 450,
      currentProgress: 0,
      maxProgress: 3,
      waypointCount: 3,
      durationMinutes: 60,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Penjaga Sejarah',
      imagePath: 'assets/images/thumb_lawang_sewu.png',
      regionId: 'semarang',
      distanceKm: 1.2,
    ),
    QuestItem(
      id: 'smg-2',
      title: 'Jelajah Kota Lama',
      subtitle: 'Gereja Blenduk & Polder',
      xpReward: 500,
      currentProgress: 0,
      maxProgress: 4,
      waypointCount: 4,
      durationMinutes: 90,
      difficulty: MissionDifficulty.medium,
      badgeRarity: MissionRarity.epic,
      badgeTitle: 'Penjelajah Heritage',
      imagePath: 'assets/images/destination_kota_lama.png',
      regionId: 'semarang',
      distanceKm: 2.5,
    ),
    QuestItem(
      id: 'smg-3',
      title: 'Misteri Sam Poo Kong',
      subtitle: 'Akulturasi Klenteng Megah',
      xpReward: 350,
      currentProgress: 0,
      maxProgress: 2,
      waypointCount: 2,
      durationMinutes: 45,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Sahabat Budaya',
      imagePath: 'assets/images/destination_curug_lawe.png',
      regionId: 'semarang',
      distanceKm: 3.8,
    ),
    QuestItem(
      id: 'smg-4',
      title: 'Pesona Gedong Songo',
      subtitle: 'Kompleks Candi Lereng Ungaran',
      xpReward: 600,
      currentProgress: 0,
      maxProgress: 5,
      waypointCount: 5,
      durationMinutes: 180,
      difficulty: MissionDifficulty.hard,
      badgeRarity: MissionRarity.legendary,
      badgeTitle: 'Penakluk Lereng',
      imagePath: 'assets/images/destination_gedong_songo.png',
      regionId: 'semarang',
      distanceKm: 8.0,
    ),
    QuestItem(
      id: 'jog-1',
      title: 'Eksplorasi Malioboro',
      subtitle: 'Titik Nol KM & Pasar Beringharjo',
      xpReward: 250,
      currentProgress: 0,
      maxProgress: 3,
      waypointCount: 3,
      durationMinutes: 45,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.common,
      badgeTitle: 'Pejalan Senja',
      imagePath: 'assets/images/quest_rasa_magelang.png',
      regionId: 'yogyakarta',
      distanceKm: 0.5,
    ),
    QuestItem(
      id: 'jog-2',
      title: 'Jejak Kraton Ngayogyakarta',
      subtitle: 'Kompleks Istana Mataram',
      xpReward: 500,
      currentProgress: 0,
      maxProgress: 4,
      waypointCount: 4,
      durationMinutes: 90,
      difficulty: MissionDifficulty.medium,
      badgeRarity: MissionRarity.epic,
      badgeTitle: 'Abdi Budaya',
      imagePath: 'assets/images/quest_tiga_candi.png',
      regionId: 'yogyakarta',
      distanceKm: 1.0,
    ),
    QuestItem(
      id: 'jog-3',
      title: 'Rahasia Tamansari',
      subtitle: 'Pemandian Putri & Lorong Bawah Air',
      xpReward: 400,
      currentProgress: 0,
      maxProgress: 3,
      waypointCount: 3,
      durationMinutes: 75,
      difficulty: MissionDifficulty.medium,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Penjaga Tirta',
      imagePath: 'assets/images/destination_borobudur.png',
      regionId: 'yogyakarta',
      distanceKm: 2.1,
    ),
    QuestItem(
      id: 'jog-4',
      title: 'Candi Prambanan Megah',
      subtitle: 'Kisah Roro Jonggrang',
      xpReward: 700,
      currentProgress: 0,
      maxProgress: 4,
      waypointCount: 4,
      durationMinutes: 120,
      difficulty: MissionDifficulty.hard,
      badgeRarity: MissionRarity.legendary,
      badgeTitle: 'Master Prambanan',
      imagePath: 'assets/images/quest_tiga_candi.png',
      regionId: 'yogyakarta',
      distanceKm: 14.2,
    ),
    QuestItem(
      id: 'jog-5',
      title: 'Tebing Breksi Heritage',
      subtitle: 'Ukiran Pahat Karst Megah',
      xpReward: 300,
      currentProgress: 0,
      maxProgress: 2,
      waypointCount: 2,
      durationMinutes: 60,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.common,
      badgeTitle: 'Sahabat Karst',
      imagePath: 'assets/images/quest_bukit_rhema.png',
      regionId: 'yogyakarta',
      distanceKm: 16.0,
    ),
    QuestItem(
      id: 'jog-6',
      title: 'Senja Pantai Parangtritis',
      subtitle: 'Gumuk Pasir & Sunset Selatan',
      xpReward: 350,
      currentProgress: 0,
      maxProgress: 2,
      waypointCount: 2,
      durationMinutes: 60,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Penikmat Samudera',
      imagePath: 'assets/images/quest_danau_toba.png',
      regionId: 'yogyakarta',
      distanceKm: 18.5,
    ),
    QuestItem(
      id: 'dng-1',
      title: 'Jelajah Dieng Kuno',
      subtitle: 'Dieng Plateau',
      xpReward: 800,
      currentProgress: 0,
      maxProgress: 5,
      waypointCount: 5,
      durationMinutes: 240,
      difficulty: MissionDifficulty.hard,
      badgeRarity: MissionRarity.legendary,
      badgeTitle: 'Penguasa Kahyangan',
      imagePath: 'assets/images/quest_dieng_kuno.png',
      requiredLevel: 16,
      regionId: 'dieng',
      distanceKm: 5.2,
    ),
    QuestItem(
      id: 'dng-2',
      title: 'Kawah Sikidang Vulkanik',
      subtitle: 'Aktivitas Belerang Geotermal',
      xpReward: 400,
      currentProgress: 0,
      maxProgress: 2,
      waypointCount: 2,
      durationMinutes: 60,
      difficulty: MissionDifficulty.medium,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Penjaga Api',
      imagePath: 'assets/images/quest_dieng_kuno.png',
      regionId: 'dieng',
      distanceKm: 6.8,
    ),
    QuestItem(
      id: 'dng-3',
      title: 'Sunrise Telaga Warna',
      subtitle: 'Danau Belerang Berwarna',
      xpReward: 450,
      currentProgress: 0,
      maxProgress: 3,
      waypointCount: 3,
      durationMinutes: 90,
      difficulty: MissionDifficulty.easy,
      badgeRarity: MissionRarity.rare,
      badgeTitle: 'Sahabat Telaga',
      imagePath: 'assets/images/quest_dieng_kuno.png',
      regionId: 'dieng',
      distanceKm: 8.5,
    ),
  ];

  @override
  Future<List<DailyMission>> getDailyMissions() async {
    return _dailyMissions;
  }

  @override
  Future<List<RegionItem>> getRegions() async {
    return _regions;
  }

  @override
  Future<List<QuestItem>> getQuestsByRegion(String regionId) async {
    return _allQuests.where((q) => q.regionId == regionId).toList();
  }

  @override
  Future<void> toggleDailyMission(String id) async {
    _dailyMissions = _dailyMissions.map((m) {
      if (m.id == id) {
        return m.copyWith(isCompleted: !m.isCompleted);
      }
      return m;
    }).toList();
  }

  @override
  Future<void> completeDailyMission(String id) async {
    _dailyMissions = _dailyMissions.map((m) {
      if (m.id == id && !m.isCompleted) {
        return m.copyWith(isCompleted: true);
      }
      return m;
    }).toList();
  }
}

/// No sample daily missions, regions or quests (release builds): the
/// screens show only what the server sends.
class EmptyMissionRepository implements MissionRepository {
  const EmptyMissionRepository();

  @override
  Future<List<DailyMission>> getDailyMissions() async => const [];

  @override
  Future<List<RegionItem>> getRegions() async => const [];

  @override
  Future<List<QuestItem>> getQuestsByRegion(String regionId) async =>
      const [];

  @override
  Future<void> toggleDailyMission(String id) async {}

  @override
  Future<void> completeDailyMission(String id) async {}
}

final missionRepositoryProvider = Provider<MissionRepository>((ref) {
  return SampleData.enabled
      ? MockMissionRepository()
      : const EmptyMissionRepository();
});
