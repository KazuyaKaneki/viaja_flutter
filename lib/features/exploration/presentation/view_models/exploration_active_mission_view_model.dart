import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/models/waypoint_photo_result.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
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
  final bool isPracticeReplay;

  /// Server mission id when the waypoints come from the server; null for
  /// the offline demo mission (which gives no XP).
  final int? serverMissionId;

  /// Title of the server mission being played (null for the offline demo).
  final String? missionTitle;

  /// Completion bonus the server gave in this run (0 if given before).
  final int awardedCompletionBonusXp;
  final int awardedBadgeXp;
  final ProfileBadge? unlockedBadge;
  final bool isVerifying;

  const ExplorationActiveMissionState({
    this.destination,
    this.playMode = ExplorationMissionPlayMode.relaxed,
    this.stage = ExplorationActiveMissionStage.navigating,
    this.waypoints = const [],
    this.currentWaypointIndex = 0,
    this.completedWaypointIds = const {},
    this.earnedWaypointXp = 0,
    this.isPaused = false,
    this.startedAt,
    this.finishedAt,
    this.hasTimer = false,
    this.isFinalRewardClaimed = false,
    this.isMissionCompleted = false,
    this.isPracticeReplay = false,
    this.serverMissionId,
    this.missionTitle,
    this.awardedCompletionBonusXp = 0,
    this.awardedBadgeXp = 0,
    this.unlockedBadge,
    this.isVerifying = false,
  });

  bool get isServerBacked => serverMissionId != null;

  ExplorationWaypointTask get currentWaypoint =>
      waypoints[currentWaypointIndex.clamp(0, waypoints.length - 1)];

  ExplorationWaypointTask? get currentWaypointOrNull => waypoints.isEmpty
      ? null
      : waypoints[currentWaypointIndex.clamp(0, waypoints.length - 1)];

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

  int get completionBonusXp => isPracticeReplay
      ? 0
      : isServerBacked
      ? awardedCompletionBonusXp
      : demoCompletionBonusXp;

  /// The timer challenge gives no extra XP; only the server awards XP.
  int get challengeBonusXp => 0;

  static const int demoCompletionBonusXp = 200;
  int get totalMissionXp =>
      earnedWaypointXp +
      completionBonusXp +
      (isPracticeReplay ? 0 : awardedBadgeXp) +
      challengeBonusXp;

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
    bool? isPracticeReplay,
    int? Function()? serverMissionId,
    String? missionTitle,
    int? awardedCompletionBonusXp,
    int? awardedBadgeXp,
    ProfileBadge? Function()? unlockedBadge,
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
      isPracticeReplay: isPracticeReplay ?? this.isPracticeReplay,
      serverMissionId: serverMissionId != null
          ? serverMissionId()
          : this.serverMissionId,
      missionTitle: missionTitle ?? this.missionTitle,
      awardedCompletionBonusXp:
          awardedCompletionBonusXp ?? this.awardedCompletionBonusXp,
      awardedBadgeXp: awardedBadgeXp ?? this.awardedBadgeXp,
      unlockedBadge:
          unlockedBadge != null ? unlockedBadge() : this.unlockedBadge,
      isVerifying: isVerifying ?? this.isVerifying,
    );
  }
}

/// Runs the active mission. Signed in, a destination with a server
/// mission uses the server waypoints; each plaque code or photo is verified
/// by the server, which also gives the waypoint and completion XP. Only
/// sample builds (debug) fall back to the offline demo waypoints, which give
/// no XP; release builds never accept an unverified waypoint.
class ExplorationActiveMissionViewModel
    extends Notifier<ExplorationActiveMissionState> {
  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Coba lagi.';

  static const String notOnServerMessage =
      'Misi ini belum tersambung ke server, jadi belum bisa diverifikasi.';

  static const String signInMessage = 'Masuk dulu untuk memulai misi.';

  /// Why the last [startMission] did not start, for the screen to show.
  String? lastStartError;

  @override
  ExplorationActiveMissionState build() {
    return const ExplorationActiveMissionState(
      waypoints: <ExplorationWaypointTask>[],
    );
  }

  /// The built-in route of the destination's mission. Only sample builds
  /// have one; release builds run server missions only.
  List<ExplorationWaypointTask> _localWaypointsFor(
    ExplorationDestination destination,
  ) {
    final mission = destination.mission;
    if (mission == null) return const [];
    return ref
        .read(explorationRepositoryProvider)
        .getMissionWaypoints(mission.id);
  }

  /// The mission the destination's button acts on, fetched fresh so the
  /// waypoints and the user's progress are the server's. Null when signed
  /// out, offline, or the destination has no mission with waypoints.
  Future<ServerMissionRun?> _fetchRun(
    ExplorationDestination destination,
  ) async {
    final serverId = destination.serverId;
    final session = ref.read(sessionProvider).value;
    if (serverId == null || session == null || !session.hasAccessToken) {
      return null;
    }
    try {
      final runs = await ref.refresh(
        serverMissionRunsProvider(serverId).future,
      );
      return preferredMissionRun(runs);
    } catch (_) {
      return null;
    }
  }

  /// Starts (or resumes) the destination's mission. With a server mission
  /// it is loaded first, so the first verification already knows its id;
  /// without one the state is set at once. Returns false, with
  /// [lastStartError], when there is nothing to start.
  Future<bool> startMission(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.relaxed,
  }) {
    lastStartError = null;
    if (state.isPaused &&
        (state.completedWaypointIds.isNotEmpty || state.isPracticeReplay) &&
        !state.isMissionCompleted &&
        state.destination?.id == destination.id) {
      state = state.copyWith(
        isPaused: false,
        stage: ExplorationActiveMissionStage.navigating,
      );
      return Future.value(true);
    }

    final serverId = destination.serverId;
    final session = ref.read(sessionProvider).value;
    if (serverId == null || session == null || !session.hasAccessToken) {
      return Future.value(_begin(destination, playMode, null));
    }
    return _fetchRun(destination)
        .then((run) => ref.mounted && _begin(destination, playMode, run));
  }

  bool _begin(
    ExplorationDestination destination,
    ExplorationMissionPlayMode playMode,
    ServerMissionRun? run,
  ) {
    // Never borrow another destination's waypoints: a mission without its
    // own (built-in or server) waypoints does not start.
    final waypoints = run?.waypoints ?? _localWaypointsFor(destination);
    if (waypoints.isEmpty) {
      final session = ref.read(sessionProvider).value;
      lastStartError = session == null || !session.hasAccessToken
          ? signInMessage
          : 'Belum ada misi yang bisa dimulai di destinasi ini.';
      return false;
    }

    final wasAlreadyCompleted =
        state.isMissionCompleted && state.destination?.id == destination.id;

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.navigating,
      waypoints: waypoints,
      currentWaypointIndex: run?.currentWaypointIndex ?? 0,
      completedWaypointIds: run == null
          ? const {}
          : Set.unmodifiable(run.completedWaypointIds),
      earnedWaypointXp: run?.accumulatedXp ?? 0,
      isPaused: false,
      startedAt: ref.read(missionClockProvider)(),
      hasTimer: playMode == ExplorationMissionPlayMode.challenge,
      isFinalRewardClaimed: false,
      isMissionCompleted: run?.isCompleted ?? wasAlreadyCompleted,
      serverMissionId: run?.missionId,
      missionTitle: run?.title,
    );
    return true;
  }

  /// Confirms arrival at the active waypoint using non-mocked GPS within the
  /// waypoint's radius. Applies to both live missions and Practice replay.
  /// Returns an error message, or null when confirmed.
  Future<String?> confirmCurrentWaypointArrival() async {
    if (state.waypoints.isEmpty) return notOnServerMessage;
    if (state.isVerifying) return 'Verifikasi sedang berjalan.';
    final currentWp = state.currentWaypoint;

    if (state.isPracticeReplay) {
      final loc = ref.read(userLocationProvider);
      final fix = loc.demoFix ?? loc.fix;
      if (fix == null || !loc.hasAccurateFix) {
        final issue = loc.checkInIssue(DateTime.now());
        return (issue ?? CheckInLocationIssue.waitingForFix).message;
      }
      final distance = HaversineDistanceCalculator.calculateDistanceMeters(
        fix.latitude,
        fix.longitude,
        currentWp.latitude,
        currentWp.longitude,
      );
      if (distance > currentWp.scanRadiusMeters) {
        return 'Kamu masih berjarak ${distance.round()} m (maksimal ${currentWp.scanRadiusMeters} m).';
      }
      markCurrentWaypointVerified();
      return null;
    }

    final missionId = state.serverMissionId;
    final stepId = MissionServerMapper.stepIdOf(currentWp);
    if (missionId == null || stepId == null) {
      if (!SampleData.enabled) {
        return notOnServerMessage;
      }
      markCurrentWaypointVerified();
      return null;
    }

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
          .confirmWaypointArrival(
            missionId,
            stepId: stepId,
            latitude: fix.latitude,
            longitude: fix.longitude,
            isMocked: fix.isMocked,
          );
      if (!ref.mounted) return null;
      _applyVerified(json);
      await _afterServerVerified(
        missionCompleted: state.isMissionCompleted,
      );
      return null;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return error.message;
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return networkErrorMessage;
    }
  }

  /// Verifies the current waypoint's plaque [code] on the server with the
  /// current position. Returns an error message, or null when verified.
  /// Only sample builds accept a waypoint without the server (no XP).
  Future<String?> verifyCurrentWaypointOnServer(String code) async {
    if (state.isPracticeReplay) {
      return _verifyPracticeWaypointCode(code);
    }
    final missionId = state.serverMissionId;
    final stepId = state.waypoints.isEmpty
        ? null
        : MissionServerMapper.stepIdOf(state.currentWaypoint);
    if (missionId == null || stepId == null) {
      if (!SampleData.enabled || state.waypoints.isEmpty) {
        return notOnServerMessage;
      }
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
      await _afterServerVerified(missionCompleted: state.isMissionCompleted);
      return null;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return error.message;
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return networkErrorMessage;
    }
  }

  Future<String?> _verifyPracticeWaypointCode(String code) async {
    if (state.waypoints.isEmpty) return notOnServerMessage;
    final currentWp = state.currentWaypoint;
    if (currentWp.isGpsOnly) {
      markCurrentWaypointVerified();
      return null;
    }
    final missionId = state.serverMissionId;
    final stepId = MissionServerMapper.stepIdOf(currentWp);
    if (missionId == null || stepId == null) {
      if (SampleData.enabled && state.destination?.serverId == null) {
        markCurrentWaypointVerified();
        return null;
      }
      return notOnServerMessage;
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
      final result = await ref
          .read(explorationApiServiceProvider)
          .checkPracticeStepCode(
            missionId,
            stepId: stepId,
            code: code,
            latitude: fix.latitude,
            longitude: fix.longitude,
            accuracyMeters: fix.accuracyMeters,
          );
      if (!ref.mounted) return null;
      if (!result.valid) {
        state = state.copyWith(isVerifying: false);
        return result.message;
      }
      state = state.copyWith(isVerifying: false);
      markCurrentWaypointVerified();
      return null;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return error.message;
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
      return networkErrorMessage;
    }
  }

  /// After the server verified a waypoint: reload the Hub quests and the
  /// destination's missions, then XP, badges, history and profile.
  Future<void> _afterServerVerified({bool missionCompleted = false}) async {
    final serverId = state.destination?.serverId;
    if (serverId != null) ref.invalidate(serverMissionRunsProvider(serverId));
    unawaited(ref.read(hubMisiViewModelProvider.notifier).refresh());
    if (missionCompleted) {
      unawaited(ref.read(serverBadgesProvider.notifier).refresh());
      unawaited(ref.read(serverMissionHistoryProvider.notifier).refresh());
    }
    await ref.read(accountSyncProvider.notifier).refreshXpStats();
  }

  /// Applies a server "waypoint verified" payload.
  void _applyVerified(Map<String, dynamic> json) {
    final rewards = json['rewards'] is Map<String, dynamic>
        ? json['rewards'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final progress = json['progress'] is Map<String, dynamic>
        ? json['progress'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawUnlockedBadge = json['unlocked_badge'];
    final ProfileBadge? parsedUnlockedBadge =
        rawUnlockedBadge is Map<String, dynamic>
        ? BadgeRemoteRepository.parse({
            ...rawUnlockedBadge,
            'is_unlocked': true,
            'is_new': true,
            'progress_current': 1,
            'progress_target': 1,
          })
        : null;
    int asInt(Object? value) => value is num ? value.toInt() : 0;
    final updated = Set<String>.from(state.completedWaypointIds)
      ..add(state.currentWaypoint.id);
    final missionComplete =
        progress['mission_complete'] == true || state.isMissionCompleted;
    state = state.copyWith(
      isVerifying: false,
      completedWaypointIds: Set.unmodifiable(updated),
      earnedWaypointXp: asInt(rewards['accumulated_xp']),
      awardedCompletionBonusXp:
          state.awardedCompletionBonusXp +
          asInt(rewards['completion_bonus_xp']),
      awardedBadgeXp:
          state.awardedBadgeXp + asInt(rewards['badge_xp_awarded']),
      unlockedBadge: parsedUnlockedBadge != null
          ? () => parsedUnlockedBadge
          : null,
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted: missionComplete,
      finishedAt: missionComplete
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
    if (state.isPracticeReplay) {
      markCurrentWaypointVerified();
      return const WaypointPhotoResult(
        status: WaypointPhotoStatus.approved,
        message: 'Waypoint latihan selesai. Progres server dan XP tidak berubah.',
      );
    }
    final missionId = state.serverMissionId;
    final stepId = state.waypoints.isEmpty
        ? null
        : MissionServerMapper.stepIdOf(state.currentWaypoint);
    if (missionId == null || stepId == null) {
      if (!SampleData.enabled || state.waypoints.isEmpty) {
        return WaypointPhotoResult.error(notOnServerMessage);
      }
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
        await _afterServerVerified(missionCompleted: state.isMissionCompleted);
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

  /// Whether a finished mission can be played again. The server refuses
  /// verification once a mission is complete. This keeps the legacy local
  /// replay entry point limited to sample builds.
  static bool get canReplay => SampleData.enabled;

  /// Completed server missions can be replayed locally as practice without
  /// changing the completed server progress or awarding XP again.
  static bool get canPracticeReplay => true;

  Future<bool> startPracticeReplay(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.relaxed,
    List<ExplorationWaypointTask>? waypoints,
    String? missionTitle,
    int? serverMissionId,
  }) async {
    lastStartError = null;
    ServerMissionRun? serverRun;
    if ((waypoints == null || waypoints.isEmpty || serverMissionId == null) &&
        destination.serverId != null) {
      serverRun = await _fetchRun(destination);
      if (waypoints == null || waypoints.isEmpty) {
        waypoints = serverRun?.waypoints;
      }
      missionTitle ??= serverRun?.title;
      serverMissionId ??= serverRun?.missionId;
    }

    final replayWaypoints = waypoints?.isNotEmpty == true
        ? waypoints!
        : _localWaypointsFor(destination);
    if (replayWaypoints.isEmpty) {
      lastStartError = 'Rute misi belum tersedia untuk latihan ulang.';
      return false;
    }

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.navigating,
      waypoints: List.unmodifiable(replayWaypoints),
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      isPaused: false,
      startedAt: ref.read(missionClockProvider)(),
      hasTimer: playMode == ExplorationMissionPlayMode.challenge,
      isFinalRewardClaimed: false,
      isMissionCompleted: false,
      isPracticeReplay: true,
      serverMissionId: serverMissionId,
      missionTitle: missionTitle ?? destination.mission?.title ?? destination.name,
    );
    return true;
  }

  void restartMissionForReplay(
    ExplorationDestination destination, {
    ExplorationMissionPlayMode playMode = ExplorationMissionPlayMode.relaxed,
  }) {
    if (!canReplay) return;
    final waypoints = _localWaypointsFor(destination);
    // Never borrow another destination's waypoints: a mission without its
    // own built-in waypoints does not start.
    if (waypoints.isEmpty) return;

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: playMode,
      stage: ExplorationActiveMissionStage.navigating,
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
        : state.earnedWaypointXp +
              (state.isPracticeReplay ? 0 : currentWp.xpReward);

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
    final serverId = state.destination?.serverId;
    state = const ExplorationActiveMissionState();
    if (serverId != null) {
      ref.invalidate(serverMissionRunsProvider(serverId));
    }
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

  /// Starts a debug sandbox mission with 3 nearby synthetic waypoints around
  /// [destination] so GPS tracking, photo skip, code skip, and completion XP /
  /// achievements can be tested on any destination without a server mission.
  bool startDebugSandboxMission(ExplorationDestination destination) {
    if (!ExplorationDebugConfig.isAvailable) return false;
    lastStartError = null;
    const metersPerDegLat = 111320.0;
    final cosLat = math
        .cos(destination.latitude * math.pi / 180.0)
        .abs()
        .clamp(0.01, 1.0);
    final wp1Lat = destination.latitude + (18.0 / metersPerDegLat);
    final wp1Lng = destination.longitude;
    final wp2Lat = destination.latitude + (18.0 / metersPerDegLat);
    final wp2Lng =
        destination.longitude + (36.0 / (metersPerDegLat * cosLat));
    final wp3Lat = destination.latitude - (18.0 / metersPerDegLat);
    final wp3Lng =
        destination.longitude + (36.0 / (metersPerDegLat * cosLat));

    final sandboxWaypoints = <ExplorationWaypointTask>[
      ExplorationWaypointTask(
        id: 'debug-wp-1',
        missionId: 'debug-${destination.id}',
        number: 1,
        title: 'Titik GPS Pertama',
        subtitle: destination.name,
        listDescription: 'Uji auto check-in GPS saat memasuki radius waypoint.',
        xpReward: 75,
        instructionTitle: 'Menuju Titik GPS #1',
        instructionSubtitle: 'Ketuk peta atau gunakan D-pad untuk masuk radius',
        distanceText: '18 m',
        durationText: '1 mnt',
        autoOpenHint: 'Terverifikasi otomatis saat masuk radius 20 m.',
        nearDistanceMeters: 20,
        distanceMeters: 18,
        scanRadiusMeters: 20,
        verificationType: 'gps',
        latitude: wp1Lat,
        longitude: wp1Lng,
        targetTitle: 'Check-in Radius GPS',
        targetSubtitle: 'Uji perpindahan posisi & geofence waypoint',
        aiAnalyzingText: 'Memverifikasi posisi GPS...',
        aiMatchedSubtitle: 'Lokasi masuk radius waypoint!',
        verifiedLocationSubtitle: destination.name,
        isQrVerifiedBadge: false,
        nextPreviewText: 'Berikutnya: WP #2 Verifikasi Foto AI',
        nextDistanceDurationText: '36 m · ±1 mnt',
      ),
      ExplorationWaypointTask(
        id: 'debug-wp-2',
        missionId: 'debug-${destination.id}',
        number: 2,
        title: 'Spot Foto Uji',
        subtitle: destination.name,
        listDescription: 'Uji tombol Skip Scan Foto AI atau auto-skip.',
        xpReward: 100,
        instructionTitle: 'Menuju Titik Foto #2',
        instructionSubtitle: 'Masuk radius lalu uji skip image scanning AI',
        distanceText: '36 m',
        durationText: '1 mnt',
        autoOpenHint: 'Buka Foto Objek lalu ketuk Skip Scan Foto AI (Debug).',
        nearDistanceMeters: 20,
        distanceMeters: 36,
        scanRadiusMeters: 20,
        verificationType: 'gps',
        latitude: wp2Lat,
        longitude: wp2Lng,
        targetTitle: 'Konfirmasi Waypoint #2',
        targetSubtitle: 'Masuk area radius lalu ketuk Konfirmasi Tiba',
        aiAnalyzingText: 'Mengonfirmasi GPS...',
        aiMatchedSubtitle: 'Lokasi terkonfirmasi.',
        verifiedLocationSubtitle: destination.name,
        isQrVerifiedBadge: false,
        nextPreviewText: 'Berikutnya: WP #3 Titik Terakhir',
        nextDistanceDurationText: '36 m · ±1 mnt',
      ),
      ExplorationWaypointTask(
        id: 'debug-wp-3',
        missionId: 'debug-${destination.id}',
        number: 3,
        title: 'Titik Penutup Misi',
        subtitle: destination.name,
        listDescription: 'Waypoint terakhir menuju layar pencapaian & Cap Paspor.',
        xpReward: 125,
        instructionTitle: 'Menuju Titik #3',
        instructionSubtitle: 'Selesaikan waypoint terakhir untuk mencetak Cap Paspor',
        distanceText: '36 m',
        durationText: '1 mnt',
        autoOpenHint: 'Masuk area radius lalu ketuk Konfirmasi Tiba di Waypoint.',
        nearDistanceMeters: 20,
        distanceMeters: 36,
        scanRadiusMeters: 20,
        verificationType: 'gps',
        latitude: wp3Lat,
        longitude: wp3Lng,
        targetTitle: 'Titik Penutup Misi',
        targetSubtitle: 'Konfirmasi kedatangan GPS pada titik terakhir',
        isLastWaypoint: true,
        aiAnalyzingText: 'Mengonfirmasi GPS...',
        aiMatchedSubtitle: 'Lokasi terkonfirmasi.',
        verifiedLocationSubtitle: destination.name,
        isQrVerifiedBadge: false,
        nextPreviewText: 'Semua waypoint selesai!',
        nextDistanceDurationText: '',
      ),
    ];

    state = ExplorationActiveMissionState(
      destination: destination,
      playMode: ExplorationMissionPlayMode.relaxed,
      stage: ExplorationActiveMissionStage.navigating,
      waypoints: List.unmodifiable(sandboxWaypoints),
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      isPaused: false,
      startedAt: ref.read(missionClockProvider)(),
      hasTimer: false,
      isFinalRewardClaimed: false,
      isMissionCompleted: false,
      isPracticeReplay: false,
      serverMissionId: null,
      missionTitle: 'Misi Uji Debug · ${destination.name}',
    );
    return true;
  }

  /// Skips server/photo/code verification for the current waypoint in debug
  /// builds so the full mission flow can be tested without walking or AI calls.
  void debugSkipCurrentWaypoint() {
    if (!ExplorationDebugConfig.isAvailable || state.waypoints.isEmpty) return;
    final currentWp = state.currentWaypoint;
    final isAlreadyCompletedInRun = state.completedWaypointIds.contains(
      currentWp.id,
    );
    final updatedCompleted = Set<String>.from(state.completedWaypointIds)
      ..add(currentWp.id);
    final newEarnedXp = isAlreadyCompletedInRun
        ? state.earnedWaypointXp
        : state.earnedWaypointXp +
              (state.isPracticeReplay ? 0 : currentWp.xpReward);
    final isAllCompleted = updatedCompleted.length >= state.waypoints.length;
    final shouldGrantDebugBonus =
        isAllCompleted &&
        state.isServerBacked &&
        !state.isPracticeReplay &&
        state.awardedCompletionBonusXp == 0;

    state = state.copyWith(
      isVerifying: false,
      completedWaypointIds: Set.unmodifiable(updatedCompleted),
      earnedWaypointXp: newEarnedXp,
      awardedCompletionBonusXp: shouldGrantDebugBonus
          ? ExplorationActiveMissionState.demoCompletionBonusXp
          : state.awardedCompletionBonusXp,
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted: isAllCompleted || state.isMissionCompleted,
      finishedAt: isAllCompleted
          ? () => state.finishedAt ?? ref.read(missionClockProvider)()
          : null,
    );
  }

  /// Skips AI photo verification for the current waypoint and returns an
  /// approved result for [ExplorationWaypointVerificationView].
  WaypointPhotoResult debugSkipCurrentPhotoWaypoint() {
    debugSkipCurrentWaypoint();
    return const WaypointPhotoResult(
      status: WaypointPhotoStatus.approved,
      confidence: 1.0,
      message:
          '[DEBUG] Scan foto AI dilewati. Waypoint langsung terverifikasi.',
    );
  }

  /// Completes every waypoint in the active mission so the user can jump
  /// straight to the completion/achievement & badge screen.
  void debugCompleteAllWaypoints() {
    if (!ExplorationDebugConfig.isAvailable || state.waypoints.isEmpty) return;
    final allIds = {for (final wp in state.waypoints) wp.id};
    final shouldGrantDebugBonus =
        state.isServerBacked &&
        !state.isPracticeReplay &&
        state.awardedCompletionBonusXp == 0;

    state = state.copyWith(
      isVerifying: false,
      currentWaypointIndex: state.waypoints.length - 1,
      completedWaypointIds: Set.unmodifiable(allIds),
      earnedWaypointXp: state.isPracticeReplay ? 0 : state.totalPossibleXp,
      awardedCompletionBonusXp: shouldGrantDebugBonus
          ? ExplorationActiveMissionState.demoCompletionBonusXp
          : state.awardedCompletionBonusXp,
      stage: ExplorationActiveMissionStage.waypointVerified,
      isMissionCompleted: true,
      finishedAt: () => state.finishedAt ?? ref.read(missionClockProvider)(),
    );
  }

  /// Resets the current run progress back to Waypoint #1 for re-testing.
  void debugResetMissionProgress() {
    if (!ExplorationDebugConfig.isAvailable || state.waypoints.isEmpty) return;
    state = state.copyWith(
      isVerifying: false,
      currentWaypointIndex: 0,
      completedWaypointIds: const {},
      earnedWaypointXp: 0,
      awardedCompletionBonusXp: 0,
      isFinalRewardClaimed: false,
      isMissionCompleted: false,
      finishedAt: () => null,
      stage: ExplorationActiveMissionStage.navigating,
    );
  }
}
