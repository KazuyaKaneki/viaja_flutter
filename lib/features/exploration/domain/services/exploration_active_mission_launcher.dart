import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';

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
    try {
      ProviderScope.containerOf(context, listen: false)
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(destination, playMode: playMode);
    } catch (_) {}

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ExplorationActiveMissionView(),
      ),
    );
  }
}
