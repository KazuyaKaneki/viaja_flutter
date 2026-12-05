import 'package:flutter/material.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';

abstract class ExplorationMissionLauncher {
  void startMission(
    BuildContext context,
    ExplorationDestination destination,
    ExplorationMission mission,
  );
}

class DefaultExplorationMissionLauncher implements ExplorationMissionLauncher {
  const DefaultExplorationMissionLauncher();

  @override
  void startMission(
    BuildContext context,
    ExplorationDestination destination,
    ExplorationMission mission,
  ) {
    AppNav.pushPage(
      context,
      AppRoutes.explorationMissionBriefing,
      extra: ExplorationMissionBriefingArgs(
        destination: destination,
        mission: mission,
      ),
      builder: (_) => ExplorationMissionBriefingView(
        destination: destination,
        mission: mission,
      ),
    );
  }
}
