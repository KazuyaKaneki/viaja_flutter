import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

/// The server mission at a destination (by server id) with the user's
/// progress; null when signed out, offline, or the destination has none.
final serverMissionRunProvider = FutureProvider.autoDispose
    .family<ServerMissionRun?, int>((ref, destinationServerId) async {
      final session = ref.watch(sessionProvider).value;
      if (session == null || !session.hasAccessToken) return null;
      try {
        final api = ref.read(explorationApiServiceProvider);
        final missionId = await api.findMissionIdForDestination(
          destinationServerId,
        );
        if (missionId == null) return null;
        final run = MissionServerMapper.run(
          await api.getMissionProgress(missionId),
        );
        return run.waypoints.isEmpty ? null : run;
      } catch (_) {
        return null;
      }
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
      );
    });
