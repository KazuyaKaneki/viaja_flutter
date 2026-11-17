import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';

import '../../helpers/fake_location_service.dart';

// Simpang Lima, Semarang: far from the Borobudur demo area.
const _semarang = LatLng(-6.990, 110.423);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  SharedPreferences.setMockInitialValues({});
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Exploration uses the user position', () {
    test('distances follow live GPS instead of the simulated spot', () async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      Iterable<String> nearestIds() => container
          .read(explorationViewModelProvider)
          .destinations
          .map((d) => d.id);

      container.read(explorationViewModelProvider);
      await _settle();
      expect(nearestIds(), contains(DestinationCatalog.candiBorobudurId));

      service.fixes.add(
        FakeLocationService.gpsFix(
          latitude: _semarang.latitude,
          longitude: _semarang.longitude,
        ),
      );
      await _settle();

      expect(container.read(explorationUserLocationProvider), _semarang);
      // Borobudur is ~60 km from Semarang, outside the 10 km "Terdekat" radius.
      expect(
        nearestIds(),
        isNot(contains(DestinationCatalog.candiBorobudurId)),
      );
    });

    test('demo arrival fakes the position and leaving restores it', () async {
      final service = FakeLocationService(access: LocationAccess.unsupported);
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);
      final arrival = container.read(homeArrivalViewModelProvider.notifier);

      arrival.arriveAt(DestinationCatalog.candiPawon);
      final location = container.read(userLocationProvider);
      expect(location.isDemo, isTrue);
      expect(
        location.effectiveFix.latitude,
        DestinationCatalog.candiPawon.latitude,
      );
      expect(location.effectiveFix.source, LocationSource.demo);

      arrival.leaveDestination();
      expect(container.read(userLocationProvider).isDemo, isFalse);
    });
  });

  group('ExplorationRoadGraph origin', () {
    final graph = ExplorationRoadGraph.instance;
    final borobudur = ProviderContainer()
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == DestinationCatalog.candiBorobudurId);

    test('near the demo start the local road graph is used', () {
      final path = graph.localPath(borobudur);
      expect(path.first.streetName, ExplorationRoadGraph.userStartStreet);
      expect(path.length, greaterThanOrEqualTo(4));
    });

    test('far away the offline path is a straight line from the user', () {
      final path = graph.localPath(borobudur, origin: _semarang);
      expect(path, hasLength(2));
      expect(path.first.latitude, _semarang.latitude);
      expect(path.first.streetName, ExplorationRoadGraph.userPositionLabel);
      expect(path.last.id, borobudur.id);
    });

    test('OSRM is asked for a route from the real origin', () async {
      Uri? requested;
      final client = MockClient((request) async {
        requested = request.url;
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'geometry': {
                  'coordinates': [
                    [_semarang.longitude, _semarang.latitude],
                    [110.30, -7.30],
                    [borobudur.longitude, borobudur.latitude],
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final path = await graph.fetchOsrmOrBfsPath(
        borobudur,
        origin: _semarang,
        client: client,
      );

      expect(requested.toString(), contains('110.423,-6.99;'));
      expect(path, hasLength(3));
      expect(path.first.id, ExplorationRoadGraph.userStartId);
      expect(path.last.id, borobudur.id);
    });

    test('OSRM failure falls back to the offline path', () async {
      final client = MockClient((_) async => http.Response('down', 503));
      final path = await graph.fetchOsrmOrBfsPath(
        borobudur,
        origin: _semarang,
        client: client,
      );
      expect(path, hasLength(2));
    });
  });

  group('ExplorationGpsStatusChip', () {
    Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('shows the real accuracy', (tester) async {
      await tester.pumpWidget(
        wrap(const ExplorationGpsStatusChip(accuracyMeters: 12.4)),
      );
      expect(find.text('GPS aktif · akurasi 12 m'), findsOneWidget);
    });

    testWidgets('says demo instead of GPS for the demo position', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const ExplorationGpsStatusChip(isDemoPosition: true)),
      );
      expect(find.text('Posisi demo · akurasi 5 m'), findsOneWidget);
      expect(find.textContaining('GPS aktif'), findsNothing);
    });

    testWidgets('shows the estimated label without a live fix', (tester) async {
      await tester.pumpWidget(
        wrap(const ExplorationGpsStatusChip(isEstimatedPosition: true)),
      );
      expect(
        find.text(ExplorationGpsStatusChip.estimatedLabel),
        findsOneWidget,
      );
    });
  });
}
