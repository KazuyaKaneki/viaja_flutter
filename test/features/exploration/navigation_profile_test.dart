import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const borobudur = ExplorationDestination(
    id: 'srv-1',
    serverId: 1,
    name: 'Candi Borobudur',
    latitude: -7.607874,
    longitude: 110.203751,
    rating: 4.9,
    reviewCount: 100,
    xpReward: 250,
    isOpen: true,
    openingHours: '06.00 - 17.00',
    ticketPrice: 'Rp 50.000',
    address: 'Magelang, Jawa Tengah',
    description: 'Candi Buddha terbesar di dunia.',
  );
  const farAway = LatLng(-6.2, 106.8);

  group('road graph', () {
    test('uses a straight line path locally', () {
      final path = ExplorationRoadGraph.instance.localPath(
        borobudur,
        origin: ExplorationRoadGraph.demoOrigin,
      );

      expect(path, hasLength(2));
      expect(path.first.streetName, ExplorationRoadGraph.userPositionLabel);
      expect(path.last.id, borobudur.id);
    });

    test('driving asks the car router, walking the foot router', () async {
      final urls = <Uri>[];
      final client = MockClient((request) async {
        urls.add(request.url);
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'geometry': {
                  'coordinates': [
                    [106.8, -6.2],
                    [110.2, -7.6],
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final graph = ExplorationRoadGraph.instance;

      await graph.fetchOsrmOrBfsPath(
        borobudur,
        origin: farAway,
        client: client,
        profile: RouteProfile.driving,
      );
      await graph.fetchOsrmOrBfsPath(
        borobudur,
        origin: farAway,
        client: client,
      );

      expect(urls.first.path, contains('/routed-car/route/v1/driving/'));
      expect(urls.last.path, contains('/routed-foot/route/v1/foot/'));
    });
  });

  testWidgets('navigation lets the user pick walking or driving', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationNavigationView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jalan kaki'), findsOneWidget);
    expect(find.text('Kendaraan'), findsOneWidget);
    final walking = find.byKey(const ValueKey('navigation-profile-walking'));
    expect(tester.widget<ChoiceChip>(walking).selected, isTrue);

    await tester.tap(find.byKey(const ValueKey('navigation-profile-driving')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey('navigation-profile-driving')),
          )
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}
