import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';

abstract class MissionHistoryRepository {
  List<CompletedMission> getCompletedMissions();
}

/// No sample history (release builds): only the server's missions show.
class EmptyMissionHistoryRepository implements MissionHistoryRepository {
  const EmptyMissionHistoryRepository();

  static MissionHistoryCategory categoryOf(String catalogCategory) {
    switch (catalogCategory) {
      case DestinationCatalog.categoryAlam:
        return MissionHistoryCategory.alam;
      case DestinationCatalog.categoryBahari:
        return MissionHistoryCategory.bahari;
      default:
        return MissionHistoryCategory.budaya;
    }
  }

  @override
  List<CompletedMission> getCompletedMissions() => const [];
}

final missionHistoryRepositoryProvider = Provider<MissionHistoryRepository>((
  ref,
) {
  return const EmptyMissionHistoryRepository();
});
