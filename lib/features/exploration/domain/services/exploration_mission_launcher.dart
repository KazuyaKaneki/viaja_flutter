import 'package:flutter/material.dart';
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExplorationMissionBriefingView(
          destination: destination,
          mission: mission,
        ),
      ),
    );
  }
}
