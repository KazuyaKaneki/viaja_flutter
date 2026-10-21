import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

class ExplorationActiveMissionState {
  final ExplorationDestination? destination;
  final ExplorationMissionPlayMode playMode;
  final ExplorationActiveMissionStage stage;
  final List<ExplorationWaypointTask> waypoints;
  final int currentWaypointIndex;
  final Set<String> completedWaypointIds;
  final int earnedWaypointXp;
  final bool isPaused;
  final String remainingTimerText;
  final bool hasTimer;
  final bool isFinalRewardClaimed;
  final bool isMissionCompleted;

  const ExplorationActiveMissionState({
    this.destination,
    this.playMode = ExplorationMissionPlayMode.challenge,
    this.stage = ExplorationActiveMissionStage.preparingRoute,
    this.waypoints = borobudurWaypointTasks,
    this.currentWaypointIndex = 0,
    this.completedWaypointIds = const {},
    this.earnedWaypointXp = 0,
    this.isPaused = false,
    this.remainingTimerText = '14:59',
    this.hasTimer = true,
    this.isFinalRewardClaimed = false,
    this.isMissionCompleted = false,
  });

  ExplorationWaypointTask get currentWaypoint =>
      waypoints[currentWaypointIndex.clamp(0, waypoints.length - 1)];

  bool get isMissionActive => destination != null && !isPaused;
  bool get isSessionPaused => isPaused;

  int get completedCount => completedWaypointIds.length;
  int get totalWaypoints => waypoints.length;
  int get completionPercentage =>
      waypoints.isEmpty ? 0 : ((completedCount / totalWaypoints) * 100).round();
  int get totalPossibleXp =>
      waypoints.fold<int>(0, (sum, wp) => sum + wp.xpReward);

  int get completionBonusXp => 200;
  int get challengeBonusXp =>
      playMode == ExplorationMissionPlayMode.challenge ? 200 : 0;
  int get totalMissionXp =>
      earnedWaypointXp + completionBonusXp + challengeBonusXp;

  ExplorationActiveMissionState copyWith({
    ExplorationDestination? destination,
    ExplorationMissionPlayMode? playMode,
    ExplorationActiveMissionStage? stage,
    List<ExplorationWaypointTask>? waypoints,
    int? currentWaypointIndex,
    Set<String>? completedWaypointIds,
    int? earnedWaypointXp,
    bool? isPaused,
    String? remainingTimerText,
    bool? hasTimer,
    bool? isFinalRewardClaimed,
    bool? isMissionCompleted,
  }) {
    return ExplorationActiveMissionState(
      destination: destination ?? this.destination,
      playMode: playMode ?? this.playMode,
      stage: stage ?? this.stage,
      waypoints: waypoints ?? this.waypoints,
      currentWaypointIndex: currentWaypointIndex ?? this.currentWaypointIndex,
      completedWaypointIds: completedWaypointIds ?? this.completedWaypointIds,
      earnedWaypointXp: earnedWaypointXp ?? this.earnedWaypointXp,
      isPaused: isPaused ?? this.isPaused,
      remainingTimerText: remainingTimerText ?? this.remainingTimerText,
      hasTimer: hasTimer ?? this.hasTimer,
      isFinalRewardClaimed: isFinalRewardClaimed ?? this.isFinalRewardClaimed,
      isMissionCompleted: isMissionCompleted ?? this.isMissionCompleted,
    );
  }
}

class ExplorationActiveMissionViewModel
    extends Notifier<ExplorationActiveMissionState> {
  final Set<String> _creditedWaypointIds = {};
  bool _isFinalBonusCredited = false;

  @override
  ExplorationActiveMissionState build() {
    return const ExplorationActiveMissionState();
  }

  void startMission(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.challenge,
  }) {
    if (state.isPaused &&
        state.completedWaypointIds.isNotEmpty &&
        !state.isMissionCompleted &&
        state.destination?.id == destination.id) {
      state = state.copyWith(
        isPaused: false,
        stage: ExplorationActiveMissionStage.navigating,
      );
      return;
    }

    final missionWaypoints = ref
        .read(explorationRepositoryProvider)
        .getMissionWaypoints(
          destination.mission?.id ?? 'mgl-borobudur-challenge',
        );
    final waypoints = missionWaypoints.isNotEmpty
        ? missionWaypoints
        : borobudurWaypointTasks;

    final wasAlreadyCompleted =
        state.isMissionCompleted && state.destination?.id == destination.id;

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.preparingRoute,
      waypoints: waypoints,
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      isPaused: false,
      remainingTimerText: playMode == ExplorationMissionPlayMode.challenge
          ? '14:59'
          : '',
      hasTimer: playMode == ExplorationMissionPlayMode.challenge,
      isFinalRewardClaimed: false,
      isMissionCompleted: wasAlreadyCompleted,
    );
  }

  void restartMissionForReplay(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.challenge,
  }) {
    final missionWaypoints = ref
        .read(explorationRepositoryProvider)
        .getMissionWaypoints(
          destination.mission?.id ?? 'mgl-borobudur-challenge',
        );
    final waypoints = missionWaypoints.isNotEmpty
        ? missionWaypoints
        : borobudurWaypointTasks;

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.preparingRoute,
      waypoints: waypoints,
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      isPaused: false,
      remainingTimerText: playMode == ExplorationMissionPlayMode.challenge
          ? '14:59'
          : '',
      hasTimer: playMode == ExplorationMissionPlayMode.challenge,
      isFinalRewardClaimed: false,
      isMissionCompleted: true,
    );
  }

  void skipPreparingRoute() {
    state = state.copyWith(stage: ExplorationActiveMissionStage.navigating);
  }

  void arriveAtCurrentWaypoint() {
    state = state.copyWith(stage: ExplorationActiveMissionStage.nearWaypoint);
  }

  void markCurrentWaypointVerified() {
    final currentWp = state.currentWaypoint;
    final isAlreadyCompletedInRun = state.completedWaypointIds.contains(
      currentWp.id,
    );
    final isAlreadyCreditedEver = _creditedWaypointIds.contains(currentWp.id);

    final updatedCompleted = Set<String>.from(state.completedWaypointIds)
      ..add(currentWp.id);
    final newEarnedXp = isAlreadyCompletedInRun
        ? state.earnedWaypointXp
        : state.earnedWaypointXp + currentWp.xpReward;

    if (!isAlreadyCreditedEver) {
      _creditedWaypointIds.add(currentWp.id);
      ref.read(userProgressProvider.notifier).addXp(currentWp.xpReward);
    }

    final isAllCompleted = updatedCompleted.length >= state.waypoints.length;

    state = state.copyWith(
      completedWaypointIds: Set.unmodifiable(updatedCompleted),
      earnedWaypointXp: newEarnedXp,
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted: isAllCompleted || state.isMissionCompleted,
    );
  }

  void advanceToNextWaypoint() {
    if (state.currentWaypointIndex < state.waypoints.length - 1) {
      state = state.copyWith(
        currentWaypointIndex: state.currentWaypointIndex + 1,
        stage: ExplorationActiveMissionStage.navigating,
      );
    }
  }

  void claimFinalMissionRewards() {
    if (!state.isFinalRewardClaimed) {
      final bonus = state.completionBonusXp + state.challengeBonusXp;
      if (bonus > 0 && !_isFinalBonusCredited) {
        _isFinalBonusCredited = true;
        ref.read(userProgressProvider.notifier).addXp(bonus);
      }
      state = state.copyWith(
        isFinalRewardClaimed: true,
        isMissionCompleted: true,
      );
    }
  }

  void verifyAndAdvanceWaypoint() {
    markCurrentWaypointVerified();
    if (state.currentWaypointIndex < state.waypoints.length - 1) {
      advanceToNextWaypoint();
    }
  }

  void pauseMission() {
    state = state.copyWith(isPaused: true);
  }

  void pauseAndSaveMission() {
    state = state.copyWith(isPaused: true);
  }

  void resumeMission() {
    state = state.copyWith(isPaused: false);
  }

  void cancelMission() {
    state = const ExplorationActiveMissionState();
  }

  void continueWithoutTimer() {
    state = state.copyWith(hasTimer: false);
  }

  void setStage(ExplorationActiveMissionStage stage) {
    state = state.copyWith(stage: stage);
  }

  void setCurrentWaypointIndex(int index) {
    state = state.copyWith(
      currentWaypointIndex: index.clamp(0, state.waypoints.length - 1),
    );
  }
}
