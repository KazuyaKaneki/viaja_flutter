import 'package:flutter/material.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';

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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Misi dimulai (simulasi)'),
      ),
    );
  }
}
