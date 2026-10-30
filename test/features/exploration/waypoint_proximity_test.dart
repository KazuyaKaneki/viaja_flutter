import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_proximity_provider.dart';

import '../../helpers/fake_location_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = true;
  });
  tearDown(SampleData.reset);

  Future<(ProviderContainer, ExplorationWaypointTask)> startedMission({
    double? metersNorth,
    double accuracy = 8,
    bool isMocked = false,
  }) async {
    final borobudur = const ExplorationRepositoryImpl().getDestinationById(
      DestinationCatalog.candiBorobudurId,
    )!;
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(FakeLocationService()),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(
      explorationActiveMissionViewModelProvider.notifier,
    );
    await notifier.startMission(borobudur);
    final waypoint = container
        .read(explorationActiveMissionViewModelProvider)
        .currentWaypoint;
    if (metersNorth != null) {
      // One degree of latitude is about 111 km.
      final service = FakeLocationService(
        lastKnown: FakeLocationService.gpsFix(
          latitude: waypoint.latitude + metersNorth / 111000,
          longitude: waypoint.longitude,
          accuracy: accuracy,
          isMocked: isMocked,
        ),
      );
      final located = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(located.dispose);
      await located
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      located.read(userLocationProvider);
      await Future<void>.delayed(Duration.zero);
      await located.read(userLocationProvider.notifier).recheck();
      return (located, waypoint);
    }
    return (container, waypoint);
  }

  WaypointProximity proximityOf(ProviderContainer container) {
    final subscription = container.listen(
      waypointProximityProvider,
      (previous, next) {},
    );
    addTearDown(subscription.close);
    return subscription.read();
  }

  test('without a GPS position the waypoint is out of range', () async {
    final (container, waypoint) = await startedMission();

    final proximity = proximityOf(container);

    expect(proximity.inRange, isFalse);
    expect(proximity.distanceMeters, isNull);
    expect(proximity.radiusMeters, waypoint.scanRadiusMeters);
    expect(proximity.reason, isNotEmpty);
  });

  test('inside the waypoint radius is in range', () async {
    final (container, waypoint) = await startedMission(metersNorth: 3);

    final proximity = proximityOf(container);

    expect(waypoint.scanRadiusMeters, greaterThan(3));
    expect(proximity.inRange, isTrue);
    expect(proximity.distanceMeters, lessThan(waypoint.scanRadiusMeters));
  });

  test('outside the radius says how far there is to go', () async {
    final (container, waypoint) = await startedMission(metersNorth: 400);

    final proximity = proximityOf(container);

    expect(proximity.inRange, isFalse);
    expect(proximity.distanceMeters, greaterThan(waypoint.scanRadiusMeters));
    expect(proximity.hasWalkedAway, isTrue);
    expect(proximity.reason, contains('lagi'));
  });

  test('a fix that is too inaccurate never counts as arrival', () async {
    final (container, _) = await startedMission(metersNorth: 3, accuracy: 120);

    expect(proximityOf(container).inRange, isFalse);
  });

  test('a faked location never counts as arrival', () async {
    final (container, _) = await startedMission(metersNorth: 3, isMocked: true);

    expect(proximityOf(container).inRange, isFalse);
  });
}
