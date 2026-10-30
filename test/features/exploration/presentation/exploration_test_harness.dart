import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_route_launcher.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_active_mission_launcher.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';

Widget createExplorationTestWidget({required Widget child}) {
  return ProviderScope(
    overrides: [
      tileLayerBuilderProvider.overrideWithValue(
        (context) => const SizedBox.shrink(),
      ),
    ],
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

Future<void> openExplorationListSheet(WidgetTester tester) async {
  final pillFinder = find.byType(ExplorationNearDestinationsPill);
  if (pillFinder.evaluate().isNotEmpty) {
    await tester.tap(pillFinder);
    await tester.pumpAndSettle();
  }
}

class TestRouteLauncher implements ExplorationRouteLauncher {
  bool called = false;
  ExplorationDestination? destination;

  @override
  void openRoute(BuildContext context, ExplorationDestination destination) {
    called = true;
    this.destination = destination;
  }
}

class TestMissionLauncher implements ExplorationMissionLauncher {
  bool called = false;
  ExplorationDestination? destination;
  ExplorationMission? mission;

  @override
  void startMission(
    BuildContext context,
    ExplorationDestination destination,
    ExplorationMission mission,
  ) {
    called = true;
    this.destination = destination;
    this.mission = mission;
  }
}

class TestActiveMissionLauncher implements ExplorationActiveMissionLauncher {
  bool called = false;
  ExplorationDestination? destination;
  ExplorationMissionPlayMode? playMode;

  @override
  Future<void> launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  }) async {
    called = true;
    this.destination = destination;
    this.playMode = playMode;
  }
}
