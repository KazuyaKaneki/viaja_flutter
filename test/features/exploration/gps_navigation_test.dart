import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/services/route_progress.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';

import '../../helpers/fake_location_service.dart';

ExplorationRoadNode _node(String id, double lat, double lng) =>
    ExplorationRoadNode(id: id, latitude: lat, longitude: lng, streetName: id);

// Straight route north: ~111 m per 0.001 degree of latitude.
final _path = [
  _node('a', -7.6100, 110.2000),
  _node('b', -7.6090, 110.2000),
  _node('c', -7.6080, 110.2000),
];
const _target = LatLng(-7.6080, 110.2000);

RouteProgress _progress(LatLng user, {int radius = 50}) {
  return RouteProgress.compute(
    path: _path,
    user: user,
    target: _target,
    arrivalRadiusMeters: radius,
  );
}

void main() {
  group('RouteProgress', () {
    test('at the start the whole route remains', () {
      final progress = _progress(const LatLng(-7.6100, 110.2000));
      expect(progress.segmentIndex, 0);
      expect(progress.remainingMeters, closeTo(221, 3));
      expect(progress.distanceFromRouteMeters, closeTo(0, 0.5));
      expect(progress.hasArrived, isFalse);
      expect(progress.remainingMinutes, 3);
    });

    test('halfway along the second segment', () {
      final progress = _progress(const LatLng(-7.6085, 110.2000));
      expect(progress.segmentIndex, 1);
      expect(progress.remainingMeters, closeTo(55, 2));
    });

    test('a point on a joint counts as the later segment', () {
      expect(_progress(const LatLng(-7.6090, 110.2000)).segmentIndex, 1);
    });

    test('measures how far the user is from the route', () {
      // ~110 m east of node b.
      final progress = _progress(const LatLng(-7.6090, 110.2010));
      expect(progress.distanceFromRouteMeters, closeTo(110, 3));
      expect(progress.isOffRoute, isTrue);
    });

    test('arrives inside the radius of the target', () {
      final progress = _progress(const LatLng(-7.6083, 110.2000));
      expect(progress.hasArrived, isTrue);
      expect(progress.distanceToTargetMeters, closeTo(33, 2));
      expect(progress.remainingMeters, progress.distanceToTargetMeters);
    });
  });

  group('RerouteTracker', () {
    final offRoute = _progress(const LatLng(-7.6090, 110.2010));
    final onRoute = _progress(const LatLng(-7.6090, 110.2000));

    test('needs several off-route updates in a row', () {
      final tracker = RerouteTracker();
      final now = DateTime(2026, 10, 22, 10);
      expect(tracker.shouldReroute(offRoute, now), isFalse);
      expect(tracker.shouldReroute(offRoute, now), isFalse);
      expect(tracker.shouldReroute(offRoute, now), isTrue);
    });

    test('an on-route update resets the count', () {
      final tracker = RerouteTracker();
      final now = DateTime(2026, 10, 22, 10);
      tracker.shouldReroute(offRoute, now);
      tracker.shouldReroute(offRoute, now);
      expect(tracker.shouldReroute(onRoute, now), isFalse);
      expect(tracker.shouldReroute(offRoute, now), isFalse);
    });

    test('reroutes at most once per interval', () {
      final tracker = RerouteTracker();
      final start = DateTime(2026, 10, 22, 10);
      for (var i = 0; i < 3; i++) {
        tracker.shouldReroute(offRoute, start);
      }
      for (var i = 0; i < 3; i++) {
        expect(
          tracker.shouldReroute(
            offRoute,
            start.add(const Duration(seconds: 5)),
          ),
          isFalse,
        );
      }
      expect(
        tracker.shouldReroute(offRoute, start.add(const Duration(seconds: 40))),
        isTrue,
      );
    });
  });

  group('ExplorationNavigationView with live GPS', () {
    testWidgets('arrives automatically when GPS enters the radius', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(service),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kamu sudah tiba!'), findsNothing);

      // ~30 m from the Borobudur pin, inside its 100 m radius.
      service.fixes.add(
        FakeLocationService.gpsFix(
          latitude: borobudur.latitude + 0.00027,
          longitude: borobudur.longitude,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('navigation-arrived-pill')),
        findsOneWidget,
      );
    });

    testWidgets('leaving the route fetches a new one', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(service),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final pawon = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-pawon');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: pawon),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Three updates ~1 km south of the route, far outside the 50 m band.
      for (var i = 0; i < RerouteTracker.requiredOffRouteUpdates; i++) {
        service.fixes.add(
          FakeLocationService.gpsFix(
            latitude: -7.6200 - i * 0.0002,
            longitude: 110.2100,
          ),
        );
        await tester.pumpAndSettle();
      }

      expect(
        find.byKey(const ValueKey('navigation-reroute-snackbar')),
        findsOneWidget,
      );
    });
  });
}
