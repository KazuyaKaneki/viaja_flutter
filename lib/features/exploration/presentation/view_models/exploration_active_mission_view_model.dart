import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/models/waypoint_photo_result.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';

class ExplorationActiveMissionState {
  final ExplorationDestination? destination;
  final ExplorationMissionPlayMode playMode;
  final ExplorationActiveMissionStage stage;
  final List<ExplorationWaypointTask> waypoints;
  final int currentWaypointIndex;
  final Set<String> completedWaypointIds;
  final int earnedWaypointXp;
  final bool isPaused;

  /// When the challenge timer started (pressing the start button), and
  /// when every waypoint of this run was verified.
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final bool hasTimer;
  final bool isFinalRewardClaimed;
  final bool isMissionCompleted;

  /// Server mission id when the waypoints come from the server; null for
  /// the offline demo mission (which gives no XP).
  final int? serverMissionId;

  /// Completion bonus the server gave in this run (0 if given before).
  final int awardedCompletionBonusXp;
  final bool isVerifying;

  const ExplorationActiveMissionState({
    this.destination,
    this.playMode = ExplorationMissionPlayMode.challenge,
    this.stage = ExplorationActiveMissionStage.preparingRoute,
    this.waypoints = borobudurWaypointTasks,
    this.currentWaypointIndex = 0,
    this.completedWaypointIds = const {},
    this.earnedWaypointXp = 0,
    this.isPaused = false,
    this.startedAt,
    this.finishedAt,
    this.hasTimer = true,
    this.isFinalRewardClaimed = false,
    this.isMissionCompleted = false,
    this.serverMissionId,
    this.awardedCompletionBonusXp = 0,
    this.isVerifying = false,
  });

  bool get isServerBacked => serverMissionId != null;

  ExplorationWaypointTask get currentWaypoint =>
      waypoints[currentWaypointIndex.clamp(0, waypoints.length - 1)];

  bool get isMissionActive => destination != null && !isPaused;
  bool get isSessionPaused => isPaused;

  int get completedCount => completedWaypointIds.length;

  /// Time allowed in challenge mode.
  static const Duration challengeLimit = Duration(hours: 2);

  /// Challenge time left at [now]; it stops counting once the run is done.
  Duration remainingAt(DateTime now) {
    final start = startedAt;
    if (start == null) return challengeLimit;
    final left = challengeLimit - (finishedAt ?? now).difference(start);
    return left.isNegative ? Duration.zero : left;
  }

  /// "01:40:30".
  static String formatClock(Duration duration) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(duration.inHours)}:'
        '${two(duration.inMinutes.remainder(60))}:'
        '${two(duration.inSeconds.remainder(60))}';
  }

  int get totalWaypoints => waypoints.length;
  int get completionPercentage =>
      waypoints.isEmpty ? 0 : ((completedCount / totalWaypoints) * 100).round();
  int get totalPossibleXp =>
      waypoints.fold<int>(0, (sum, wp) => sum + wp.xpReward);

  int get completionBonusXp =>
      isServerBacked ? awardedCompletionBonusXp : demoCompletionBonusXp;

  /// The timer challenge gives no extra XP; only the server awards XP.
  int get challengeBonusXp => 0;

  static const int demoCompletionBonusXp = 200;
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
    DateTime? Function()? finishedAt,
    bool? hasTimer,
    bool? isFinalRewardClaimed,
    bool? isMissionCompleted,
    int? Function()? serverMissionId,
    int? awardedCompletionBonusXp,
    bool? isVerifying,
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
      startedAt: startedAt,
      finishedAt: finishedAt != null ? finishedAt() : this.finishedAt,
      hasTimer: hasTimer ?? this.hasTimer,
      isFinalRewardClaimed: isFinalRewardClaimed ?? this.isFinalRewardClaimed,
      isMissionCompleted: isMissionCompleted ?? this.isMissionCompleted,
      serverMissionId: serverMissionId != null
          ? serverMissionId()
          : this.serverMissionId,
      awardedCompletionBonusXp:
          awardedCompletionBonusXp ?? this.awardedCompletionBonusXp,
      isVerifying: isVerifying ?? this.isVerifying,
    );
  }
}

/// Runs the active mission. Signed in, a destination with a server
/// mission uses the server waypoints; each plaque code is verified by the
/// server, which also gives the waypoint and completion XP. Otherwise the
/// offline demo waypoints run without XP.
class ExplorationActiveMissionViewModel
    extends Notifier<ExplorationActiveMissionState> {
  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Coba lagi.';

  @override
  ExplorationActiveMissionState build() {
    return const ExplorationActiveMissionState();
  }

  /// The destination's own waypoints: built in (Borobudur demo) or from
  /// its server mission when that is already loaded; empty otherwise.
  List<ExplorationWaypointTask> _waypointsFor(
    ExplorationDestination destination,
  ) {
    final mission = destination.mission;
    if (mission == null) return const [];
    final local = ref
        .read(explorationRepositoryProvider)
        .getMissionWaypoints(mission.id);
    if (local.isNotEmpty) return local;
    final serverId = destination.serverId;
    if (serverId == null) return const [];
    return ref.read(serverMissionRunProvider(serverId)).value?.waypoints ??
        const [];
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

    final waypoints = _waypointsFor(destination);
    // Never borrow another destination's waypoints: a mission without its
    // own (built-in or server) waypoints does not start.
    if (waypoints.isEmpty) return;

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
      startedAt: ref.read(missionClockProvider)(),
      hasTimer: playMode == ExplorationMissionPlayMode.challenge,
      isFinalRewardClaimed: false,
      isMissionCompleted: wasAlreadyCompleted,
    );
    final serverId = destination.serverId;
    final session = ref.read(sessionProvider).value;
    if (serverId != null && session != null && session.hasAccessToken) {
      Future.microtask(() => _loadServerMission(destination.id, serverId));
    }
  }

  /// Replaces the demo waypoints with the server mission of the destination
  /// and the user's progress in it. Keeps the demo when there is none.
  Future<void> _loadServerMission(
    String destinationId,
    int destinationServerId,
  ) async {
    try {
      final api = ref.read(explorationApiServiceProvider);
      final missionId = await api.findMissionIdForDestination(
        destinationServerId,
      );
      if (missionId == null || !ref.mounted) return;
      final run = MissionServerMapper.run(
        await api.getMissionProgress(missionId),
      );
      if (!ref.mounted ||
          run.waypoints.isEmpty ||
          state.destination?.id != destinationId) {
        return;
      }
      state = state.copyWith(
        serverMissionId: () => run.missionId,
        waypoints: run.waypoints,
        completedWaypointIds: Set.unmodifiable(run.completedWaypointIds),
        currentWaypointIndex: run.currentWaypointIndex,
        earnedWaypointXp: run.accumulatedXp,
        isMissionCompleted: run.isCompleted,
        awardedCompletionBonusXp: 0,
      );
    } catch (_) {
      // Offline or server error: keep the demo mission.
    }
  }

  /// Verifies the current waypoint's plaque [code] on the server with the
  /// current position. Returns an error message, or null when verified.
  /// The demo mission accepts any code (and gives no XP).
  Future<String?> verifyCurrentWaypointOnServer(String code) async {
    final missionId = state.serverMissionId;
    final stepId = MissionServerMapper.stepIdOf(state.currentWaypoint);
    if (missionId == null || stepId == null) {
      markCurrentWaypointVerified();
      return null;
    }
    if (state.isVerifying) return 'Verifikasi sedang berjalan.';
    state = state.copyWith(isVerifying: true);
    try {
      final location = ref.read(userLocationProvider.notifier);
      final fix = await location.refreshFix();
      if (!ref.mounted) return null;
      final issue = ref.read(userLocationProvider).checkInIssue(DateTime.now());
      if (issue != null || fix == null) {
        state = state.copyWith(isVerifying: false);
        return (issue ?? CheckInLocationIssue.waitingForFix).message;
      }
      final json = await ref
          .read(explorationApiServiceProvider)
          .verifyWaypointCode(
            missionId,
            stepId: stepId,
            code: code,
            latitude: fix.latitude,
            longitude: fix.longitude,
            isMocked: fix.isMocked,
          );
      if (!ref.mounted) return null;
      _applyVerified(json);
      await ref.read(accountSyncProvider.notifier).refreshXpStats();
      return null;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return error.message;
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return networkErrorMessage;
    }
  }

  /// Applies a server "waypoint verified" payload (code or photo).
  void _applyVerified(Map<String, dynamic> json) {
    final rewards = json['rewards'] is Map<String, dynamic>
        ? json['rewards'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final progress = json['progress'] is Map<String, dynamic>
        ? json['progress'] as Map<String, dynamic>
        : const <String, dynamic>{};
    int asInt(Object? value) => value is num ? value.toInt() : 0;
    final updated = Set<String>.from(state.completedWaypointIds)
      ..add(state.currentWaypoint.id);
    state = state.copyWith(
      isVerifying: false,
      completedWaypointIds: Set.unmodifiable(updated),
      earnedWaypointXp: asInt(rewards['accumulated_xp']),
      awardedCompletionBonusXp:
          state.awardedCompletionBonusXp +
          asInt(rewards['completion_bonus_xp']),
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted:
          progress['mission_complete'] == true || state.isMissionCompleted,
      finishedAt: progress['mission_complete'] == true
          ? () => state.finishedAt ?? ref.read(missionClockProvider)()
          : null,
    );
  }

  /// Sends a photo of the current photo waypoint to the server, where an AI
  /// checks it. Only an approved photo verifies the waypoint and opens the
  /// next one. The demo mission (no server) accepts any photo.
  Future<WaypointPhotoResult> verifyCurrentWaypointPhoto({
    required List<int> photoBytes,
    required String fileName,
  }) async {
    final missionId = state.serverMissionId;
    final stepId = MissionServerMapper.stepIdOf(state.currentWaypoint);
    if (missionId == null || stepId == null) {
      markCurrentWaypointVerified();
      return const WaypointPhotoResult(
        status: WaypointPhotoStatus.approved,
        message: 'Foto diterima (misi demo tanpa server).',
      );
    }
    if (state.isVerifying) {
      return WaypointPhotoResult.error('Verifikasi sedang berjalan.');
    }
    state = state.copyWith(isVerifying: true);
    try {
      final location = ref.read(userLocationProvider.notifier);
      final fix = await location.refreshFix();
      if (!ref.mounted) return WaypointPhotoResult.error('');
      final issue = ref.read(userLocationProvider).checkInIssue(DateTime.now());
      if (issue != null || fix == null) {
        state = state.copyWith(isVerifying: false);
        return WaypointPhotoResult.error(
          (issue ?? CheckInLocationIssue.waitingForFix).message,
        );
      }
      final json = await ref
          .read(explorationApiServiceProvider)
          .verifyWaypointPhoto(
            missionId,
            stepId: stepId,
            photoBytes: photoBytes,
            fileName: fileName,
            latitude: fix.latitude,
            longitude: fix.longitude,
            isMocked: fix.isMocked,
          );
      if (!ref.mounted) return WaypointPhotoResult.error('');
      final result = WaypointPhotoResult.fromServer(json);
      if (result.isApproved) {
        _applyVerified(json);
        await ref.read(accountSyncProvider.notifier).refreshXpStats();
      } else {
        state = state.copyWith(isVerifying: false);
      }
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      // Too many photos (429): the plaque code is the way on, when there is one.
      return WaypointPhotoResult.error(
        error.message,
        canUseCode:
            error.statusCode == 429 && state.currentWaypoint.hasPlaqueCode,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return WaypointPhotoResult.error(networkErrorMessage);
    }
  }

  void restartMissionForReplay(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.challenge,
  }) {
    final waypoints = _waypointsFor(destination);
    // Never borrow another destination's waypoints: a mission without its
    // own (built-in or server) waypoints does not start.
    if (waypoints.isEmpty) return;

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.preparingRoute,
      waypoints: waypoints,
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      isPaused: false,
      startedAt: ref.read(missionClockProvider)(),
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

    final updatedCompleted = Set<String>.from(state.completedWaypointIds)
      ..add(currentWp.id);
    final newEarnedXp = isAlreadyCompletedInRun
        ? state.earnedWaypointXp
        : state.earnedWaypointXp + currentWp.xpReward;

    final isAllCompleted = updatedCompleted.length >= state.waypoints.length;

    state = state.copyWith(
      completedWaypointIds: Set.unmodifiable(updatedCompleted),
      earnedWaypointXp: newEarnedXp,
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted: isAllCompleted || state.isMissionCompleted,
      finishedAt: isAllCompleted
          ? () => state.finishedAt ?? ref.read(missionClockProvider)()
          : null,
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
    // Mission XP is given by the server while verifying waypoints.
    if (!state.isFinalRewardClaimed) {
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
