import 'package:flutter/material.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';

abstract class ExplorationActiveMissionLauncher {
  void launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  });
}

class DefaultExplorationActiveMissionLauncher
    implements ExplorationActiveMissionLauncher {
  const DefaultExplorationActiveMissionLauncher();

  @override
  void launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  }) {
    final modeLabel = playMode == ExplorationMissionPlayMode.challenge
        ? 'Tantangan'
        : 'Santai';
    final missionTitle = destination.mission?.title ?? destination.name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memulai misi $missionTitle (Mode $modeLabel)'),
      ),
    );
  }
}
