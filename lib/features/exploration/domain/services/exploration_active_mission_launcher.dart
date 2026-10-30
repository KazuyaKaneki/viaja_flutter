import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';

abstract class ExplorationActiveMissionLauncher {
  Future<void> launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  });
}

class DefaultExplorationActiveMissionLauncher
    implements ExplorationActiveMissionLauncher {
  const DefaultExplorationActiveMissionLauncher();

  @override
  Future<void> launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  }) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notifier = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(explorationActiveMissionViewModelProvider.notifier);
    final started = await notifier.startMission(
      destination,
      playMode: playMode,
    );
    if (!started) {
      final message = notifier.lastStartError;
      if (message != null) {
        messenger?.showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    navigator.push(
      MaterialPageRoute(builder: (_) => const ExplorationActiveMissionView()),
    );
  }
}
