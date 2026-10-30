import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

import '../../helpers/fake_location_service.dart';

const _mission = ExplorationMission(
  id: 'srv-mission-1',
  title: 'Misi Uji',
  xpReward: 300,
  waypointCount: 2,
  durationMinutes: 30,
  difficulty: 'Sedang',
);

ExplorationDestination _destination(String id, {int serverId = 16}) {
  final base = const ExplorationRepositoryImpl().getDestinationById(id)!;
  return base.copyWith(
    serverId: serverId,
    checkInRadiusMeters: 100,
    mission: _mission,
  );
}

ServerMissionRun _run({
  bool inProgress = false,
  bool completed = false,
  int id = 1,
}) => ServerMissionRun(
  missionId: id,
  title: 'Misi $id',
  completionBonusXp: 100,
  completionBonusAwarded: completed,
  isCompleted: completed,
  isInProgress: inProgress,
  waypoints: const [],
  completedWaypointIds: const {},
  currentWaypointIndex: 0,
  accumulatedXp: 0,
);

void main() {
  late ExplorationDestination pawon;
  late ExplorationDestination borobudur;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = true;
    pawon = _destination(DestinationCatalog.candiPawonId);
    borobudur = _destination(DestinationCatalog.candiBorobudurId, serverId: 15);
  });
  tearDown(SampleData.reset);

  Future<ProviderContainer> containerAt(
    ExplorationDestination? spot, {
    double accuracy = 8,
    bool isMocked = false,
    Map<int, List<ServerMissionRun>> runs = const {},
    Set<String> checkedIn = const {},
  }) async {
    final fix = spot == null
        ? null
        : FakeLocationService.gpsFix(
            latitude: spot.latitude,
            longitude: spot.longitude,
            accuracy: accuracy,
            isMocked: isMocked,
          );
    final service = FakeLocationService(lastKnown: fix, current: fix);
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(service),
        serverMissionRunsProvider.overrideWith(
          (ref, serverId) async => runs[serverId] ?? const [],
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(userLocationProvider);
    await Future<void>.delayed(Duration.zero);
    await container.read(userLocationProvider.notifier).recheck();
    for (final id in checkedIn) {
      container.read(checkedInDestinationsProvider.notifier).checkIn(id);
    }
    for (final serverId in runs.keys) {
      await container.read(serverMissionRunsProvider(serverId).future);
    }
    return container;
  }

  DestinationStageInfo stageOf(
    ProviderContainer container,
    ExplorationDestination destination,
  ) {
    final subscription = container.listen(
      destinationStageProvider(destination),
      (previous, next) {},
    );
    addTearDown(subscription.close);
    return subscription.read();
  }

  test(
    'without a GPS position the stage is locating, with no distance',
    () async {
      final container = await containerAt(null);

      final info = stageOf(container, pawon);

      expect(info.stage, DestinationStage.locating);
      expect(info.distanceMeters, isNull);
      expect(info.reason, isNotEmpty);
    },
  );

  test('an inaccurate or faked fix is never good enough', () async {
    final inaccurate = await containerAt(pawon, accuracy: 120);
    final faked = await containerAt(pawon, isMocked: true);

    expect(stageOf(inaccurate, pawon).stage, DestinationStage.locating);
    expect(stageOf(faked, pawon).stage, DestinationStage.locating);
  });

  test(
    'an accurate fix far from the spot is away, with the distance',
    () async {
      final container = await containerAt(borobudur);

      final info = stageOf(container, pawon);

      expect(info.stage, DestinationStage.away);
      expect(info.distanceMeters, greaterThan(100));
      expect(info.isAtLocation, isFalse);
      expect(info.reason, contains('lagi'));
    },
  );

  test('an accurate fix inside the radius can check in', () async {
    final container = await containerAt(pawon);

    final info = stageOf(container, pawon);

    expect(info.stage, DestinationStage.canCheckIn);
    expect(info.isAtLocation, isTrue);
  });

  test('checked in with a mission to do can start it', () async {
    final container = await containerAt(
      pawon,
      checkedIn: {pawon.id},
      runs: {
        16: [_run()],
      },
    );

    expect(stageOf(container, pawon).stage, DestinationStage.canStartMission);
  });

  test('a mission in progress wins over everything else', () async {
    final container = await containerAt(
      borobudur,
      runs: {
        16: [_run(inProgress: true)],
      },
    );

    expect(stageOf(container, pawon).stage, DestinationStage.missionActive);
  });

  test('all missions finished is missionDone', () async {
    final container = await containerAt(
      pawon,
      checkedIn: {pawon.id},
      runs: {
        16: [_run(completed: true), _run(completed: true, id: 2)],
      },
    );

    expect(stageOf(container, pawon).stage, DestinationStage.missionDone);
  });

  test('one finished mission of two still leaves a mission to start', () async {
    final container = await containerAt(
      pawon,
      checkedIn: {pawon.id},
      runs: {
        16: [_run(completed: true), _run(id: 2)],
      },
    );

    expect(stageOf(container, pawon).stage, DestinationStage.canStartMission);
  });

  test('a finished mission elsewhere never changes this destination', () async {
    final container = await containerAt(
      pawon,
      runs: {
        15: [_run(completed: true)],
      },
    );

    expect(stageOf(container, borobudur).stage, DestinationStage.missionDone);
    expect(stageOf(container, pawon).stage, DestinationStage.canCheckIn);
  });

  test('checked in at a destination without a mission is checkedIn', () async {
    final noMission = pawon.copyWith(serverId: 99);
    final container = await containerAt(noMission, checkedIn: {noMission.id});
    final withoutMission = ExplorationDestination(
      id: noMission.id,
      name: noMission.name,
      category: noMission.category,
      latitude: noMission.latitude,
      longitude: noMission.longitude,
      rating: 0,
      reviewCount: 0,
      xpReward: 100,
      isOpen: true,
      openingHours: '',
      ticketPrice: '',
      address: '',
      description: '',
      serverId: 99,
    );

    expect(container.read(destinationMissionProvider(withoutMission)), isNull);
    expect(
      stageOf(container, withoutMission).stage,
      DestinationStage.checkedIn,
    );
  });

  test('picking the run: one in progress, else first open, else last', () {
    final done = _run(completed: true);
    final running = _run(inProgress: true, id: 2);
    final fresh = _run(id: 3);

    expect(preferredMissionRun([done, fresh, running])?.missionId, 2);
    expect(preferredMissionRun([done, fresh])?.missionId, 3);
    expect(
      preferredMissionRun([done, _run(completed: true, id: 4)])?.missionId,
      4,
    );
    expect(preferredMissionRun(const []), isNull);
  });
}
