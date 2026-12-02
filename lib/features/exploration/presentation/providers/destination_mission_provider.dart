import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';

/// Every published server mission at a destination (by server id) with the
/// user's progress. Empty when signed out, offline, or there is none. Missions
/// without waypoints are left out.
final serverMissionRunsProvider = FutureProvider.autoDispose
    .family<List<ServerMissionRun>, int>((ref, destinationServerId) async {
      final session = ref.watch(sessionProvider).value;
      if (session == null || !session.hasAccessToken) return const [];
      try {
        final api = ref.read(explorationApiServiceProvider);
        final ids = await api.findMissionIdsForDestination(destinationServerId);
        final runs = await Future.wait([
          for (final id in ids)
            api
                .getMissionProgress(id)
                .then<ServerMissionRun?>(MissionServerMapper.run)
                .catchError((Object _) => null),
        ]);
        return [
          for (final run in runs)
            if (run != null && run.waypoints.isNotEmpty) run,
        ];
      } catch (_) {
        return const [];
      }
    });

/// The run the destination's main button acts on: one in progress, else the
/// first not finished, else the last finished one.
ServerMissionRun? preferredMissionRun(List<ServerMissionRun> runs) {
  if (runs.isEmpty) return null;
  return runs.where((run) => run.isInProgress).firstOrNull ??
      runs.where((run) => !run.isCompleted).firstOrNull ??
      runs.last;
}

/// The server mission at a destination (by server id) with the user's
/// progress; null when signed out, offline, or the destination has none.
/// With several missions it is [preferredMissionRun].
final serverMissionRunProvider = FutureProvider.autoDispose
    .family<ServerMissionRun?, int>((ref, destinationServerId) async {
      final runs = await ref.watch(
        serverMissionRunsProvider(destinationServerId).future,
      );
      return preferredMissionRun(runs);
    });

/// The destination's mission as the cards show it: waypoint count,
/// duration and XP from the server mission when there is one, otherwise
/// from the catalog. A catalog mission without real waypoints (neither
/// built in nor on the server) is not shown, so no card promises
/// "4 waypoint" that do not exist.
final destinationMissionProvider = Provider.autoDispose
    .family<ExplorationMission?, ExplorationDestination>((ref, destination) {
      final mission = destination.mission;
      if (mission == null) {
        // Server-only destinations have no catalog mission; show the
        // server mission when there is one with waypoints.
        final serverId = destination.serverId;
        if (serverId == null) return null;
        final run = ref.watch(serverMissionRunProvider(serverId)).value;
        if (run == null) return null;
        return ExplorationMission(
          id: 'srv-mission-${run.missionId}',
          title: run.title,
          xpReward: run.totalXp,
          waypointCount: run.waypoints.length,
          durationMinutes: run.durationMinutes,
          difficulty: '',
          linkedBadge: run.linkedBadge,
        );
      }
      final hasLocalWaypoints = ref
          .watch(explorationRepositoryProvider)
          .getMissionWaypoints(mission.id)
          .isNotEmpty;
      final serverId = destination.serverId;
      if (serverId == null) return hasLocalWaypoints ? mission : null;
      final run = ref.watch(serverMissionRunProvider(serverId)).value;
      if (run == null) return hasLocalWaypoints ? mission : null;
      return mission.copyWith(
        waypointCount: run.waypoints.length,
        durationMinutes: run.durationMinutes > 0
            ? run.durationMinutes
            : mission.durationMinutes,
        xpReward: run.totalXp,
        linkedBadge: () => run.linkedBadge,
      );
    });

/// The level the destination's mission still needs (from the Hub quests), or
/// null when it is open, has no level, or the quests are not loaded yet.
final missionLevelLockProvider = Provider.autoDispose
    .family<int?, ExplorationDestination>((ref, destination) {
      final serverId = destination.serverId;
      if (serverId == null) return null;
      final hub = ref.watch(hubMisiViewModelProvider);
      final quests = hub.serverQuests
          .where((quest) => quest.destinationId == serverId)
          .toList();
      if (quests.isEmpty || !quests.every((q) => q.isLocked(hub.userLevel))) {
        return null;
      }
      return quests
          .map((q) => q.requiredLevel!)
          .reduce((a, b) => a < b ? a : b);
    });
