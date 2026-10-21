import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';

class DailyMissionState {
  final List<DailyMission> missions;
  final bool isLoading;

  const DailyMissionState({
    required this.missions,
    this.isLoading = false,
  });

  int get completedCount => missions.where((m) => m.isCompleted).length;
  int get totalCount => missions.length;
  double get progressRatio =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  DailyMissionState copyWith({
    List<DailyMission>? missions,
    bool? isLoading,
  }) {
    return DailyMissionState(
      missions: missions ?? this.missions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DailyMissionViewModel extends Notifier<DailyMissionState> {
  late final MissionRepository _repository;

  @override
  DailyMissionState build() {
    _repository = ref.watch(missionRepositoryProvider);
    _loadMissions();
    return const DailyMissionState(missions: []);
  }

  Future<void> _loadMissions() async {
    final list = await _repository.getDailyMissions();
    state = state.copyWith(missions: list);
  }

  Future<void> toggleMission(String id) async {
    await _repository.toggleDailyMission(id);
    final updated = await _repository.getDailyMissions();
    state = state.copyWith(missions: updated);
  }

  Future<bool> completeShareMissionIfPosted({
    required String missionId,
    required Set<String> postIdsBefore,
    required Iterable<String> postIdsAfter,
  }) async {
    final hasNewPost = postIdsAfter.any((id) => !postIdsBefore.contains(id));
    if (!hasNewPost) return false;
    await _repository.completeDailyMission(missionId);
    final updated = await _repository.getDailyMissions();
    state = state.copyWith(missions: updated);
    return true;
  }
}

final dailyMissionProvider =
    NotifierProvider<DailyMissionViewModel, DailyMissionState>(() {
  return DailyMissionViewModel();
});
