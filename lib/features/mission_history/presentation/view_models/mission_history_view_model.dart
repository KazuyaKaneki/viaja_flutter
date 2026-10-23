import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';

enum MissionHistoryFilter { all, budaya, alam, bahari }

class MissionHistoryMonth {
  final DateTime month;
  final List<CompletedMission> missions;

  const MissionHistoryMonth({required this.month, required this.missions});
}

class MissionHistoryState {
  final List<CompletedMission> missions;
  final MissionHistoryFilter filter;

  const MissionHistoryState({
    required this.missions,
    this.filter = MissionHistoryFilter.all,
  });

  List<CompletedMission> get visibleMissions {
    if (filter == MissionHistoryFilter.all) return missions;
    final category = MissionHistoryCategory.values[filter.index - 1];
    return missions.where((m) => m.category == category).toList();
  }

  List<MissionHistoryMonth> get months {
    final grouped = <DateTime, List<CompletedMission>>{};
    for (final mission in visibleMissions) {
      final key = DateTime(mission.completedAt.year, mission.completedAt.month);
      grouped.putIfAbsent(key, () => []).add(mission);
    }
    return [
      for (final entry in grouped.entries)
        MissionHistoryMonth(month: entry.key, missions: entry.value),
    ];
  }

  CompletedMission? get latest => missions.isEmpty ? null : missions.first;

  int get totalXp => missions.fold(0, (sum, m) => sum + m.xpEarned);

  double get totalKm => missions.fold(0.0, (sum, m) => sum + m.distanceKm);

  int get badgeCount => missions.map((m) => m.badge.id).toSet().length;

  int countFor(MissionHistoryFilter value) {
    if (value == MissionHistoryFilter.all) return missions.length;
    final category = MissionHistoryCategory.values[value.index - 1];
    return missions.where((m) => m.category == category).length;
  }

  MissionHistoryState copyWith({MissionHistoryFilter? filter}) {
    return MissionHistoryState(
      missions: missions,
      filter: filter ?? this.filter,
    );
  }
}

class MissionHistoryViewModel extends Notifier<MissionHistoryState> {
  @override
  MissionHistoryState build() {
    final server = ref.watch(serverMissionHistoryProvider);
    final missions = [
      ...?server,
      if (server == null)
        ...ref.watch(missionHistoryRepositoryProvider).getCompletedMissions(),
    ]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return MissionHistoryState(missions: missions);
  }

  void setFilter(MissionHistoryFilter filter) {
    state = state.copyWith(filter: filter);
  }
}

final missionHistoryViewModelProvider =
    NotifierProvider<MissionHistoryViewModel, MissionHistoryState>(
      MissionHistoryViewModel.new,
    );
