import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

abstract class MissionRepository {
  Future<List<DailyMission>> getDailyMissions();
  Future<List<RegionItem>> getRegions();
  Future<List<QuestItem>> getQuestsByRegion(String regionId);
  Future<void> toggleDailyMission(String id);
  Future<void> completeDailyMission(String id);
}

class MockMissionRepository implements MissionRepository {
  const MockMissionRepository();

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
      ? const MockMissionRepository()
      : const EmptyMissionRepository();
});
