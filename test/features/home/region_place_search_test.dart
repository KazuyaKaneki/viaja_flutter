import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/widgets/region_place_actions.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_location_service.dart';

const _tembalang = GeoPlace(
  name: 'Tembalang',
  subtitle: 'Semarang, Jawa Tengah',
  latLng: LatLng(-7.0525, 110.4412),
);
const _jayapura = GeoPlace(name: 'Jayapura', latLng: LatLng(-2.53, 140.7));

class _FakeDestinations extends DestinationRemoteRepository {
  _FakeDestinations() : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<List<Map<String, dynamic>>> fetchAllRaw() async => [
    {
      'id': 901,
      'name': 'Desa Adat Uji',
      'latitude': -7.0540,
      'longitude': 110.4420,
      'city': 'Semarang',
      'province': 'Jawa Tengah',
    },
  ];
}

// An approved contributor destination 30 m from the Polines GPS fix.
class _FakeNearUser extends DestinationRemoteRepository {
  _FakeNearUser() : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<List<Map<String, dynamic>>> fetchAllRaw() async => [
    {
      'id': 902,
      'name': 'Desa Adat Dekat',
      'latitude': -7.0530,
      'longitude': 110.4356,
      'city': 'Semarang',
      'province': 'Jawa Tengah',
    },
  ];
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the radius is one shared constant', () {
    expect(searchedPlaceRadiusKm, 50);
    expect(explorationSearchedPlaceRadiusKm, searchedPlaceRadiusKm);
  });

  group('RegionPlaceActions', () {
    Future<void> pump(WidgetTester tester, {required bool hasPlace}) {
      var place = hasPlace;
      return tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: RegionPlaceActions(
                keyPrefix: 'x',
                hasPlace: place,
                onSearchTap: () {},
                onClear: () => setState(() => place = false),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('search shows always, my location only with a place', (
      tester,
    ) async {
      await pump(tester, hasPlace: false);
      expect(find.byKey(const ValueKey('x-search-place')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('x-searched-place-clear')),
        findsNothing,
      );

      await pump(tester, hasPlace: true);
      expect(
        find.byKey(const ValueKey('x-searched-place-clear')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);
      expect(find.byIcon(Icons.travel_explore_rounded), findsOneWidget);
    });

    testWidgets('my location drops the place', (tester) async {
      await pump(tester, hasPlace: true);
      await tester.tap(find.byKey(const ValueKey('x-searched-place-clear')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('x-searched-place-clear')),
        findsNothing,
      );
    });
  });

  group('Beranda', () {
    final nearbyIds = DestinationCatalog.nearbyRecommendationIds;
    final items = HomeRecommendationsWidget.catalogItems(nearbyIds);

    Future<ProviderContainer> pumpHome(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          homeClockProvider.overrideWithValue(() => DateTime(2026, 10, 21, 18)),
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeDestinations(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeRecommendationsWidget(items: items),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    List<String> ids(ProviderContainer c) => [
      for (final i in c.read(
        homeRecommendationResultsProvider(HomeRecommendationQuery(items)),
      ))
        i.id,
    ];

    testWidgets('a picked place sets label and list, nearest first', (
      tester,
    ) async {
      final container = await pumpHome(tester);
      expect(find.byKey(const ValueKey('home-reco-wilayah')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-search-place')), findsNothing);
      expect(
        find.byKey(const ValueKey('home-searched-place-clear')),
        findsNothing,
      );

      container.read(homeSearchedPlaceProvider.notifier).select(_tembalang);
      await tester.pumpAndSettle();

      expect(find.textContaining('Tembalang, Semarang'), findsOneWidget);
      final shown = ids(container);
      expect(shown, containsAll(nearbyIds));
      expect(shown.first, DestinationCatalog.lawangSewuId);
      expect(
        find.byKey(const ValueKey('home-searched-place-clear')),
        findsOneWidget,
      );
    });

    testWidgets('a server-only destination near the place comes first', (
      tester,
    ) async {
      final container = await pumpHome(tester);
      await tester.runAsync(
        () => container.read(destinationDirectoryProvider.notifier).refresh(),
      );
      container.read(homeSearchedPlaceProvider.notifier).select(_tembalang);
      await tester.pumpAndSettle();

      final shown = ids(container);
      expect(shown.first, startsWith('srv-'));
      expect(shown, contains(DestinationCatalog.lawangSewuId));
      expect(find.text('Desa Adat Uji'), findsOneWidget);
    });

    testWidgets('no destination near the place shows the empty text', (
      tester,
    ) async {
      final container = await pumpHome(tester);
      container.read(homeSearchedPlaceProvider.notifier).select(_jayapura);
      await tester.pumpAndSettle();

      expect(ids(container), isEmpty);
      expect(find.byKey(const ValueKey('home-reco-empty')), findsOneWidget);
      expect(find.text('Belum ada destinasi di sekitar sini'), findsOneWidget);
    });

    testWidgets('my location brings the first list back', (tester) async {
      final container = await pumpHome(tester);
      final before = ids(container);
      container.read(homeSearchedPlaceProvider.notifier).select(_jayapura);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-searched-place-clear')));
      await tester.pumpAndSettle();

      expect(container.read(homeSearchedPlaceProvider), isNull);
      expect(ids(container), before);
      expect(find.byKey(const ValueKey('home-reco-empty')), findsNothing);
      expect(find.text('Semua Wilayah'), findsOneWidget);
    });
  });

  group('Hub Misi', () {
    Map<String, dynamic> quest(
      String id,
      String title,
      double lat,
      double lng,
      String region,
    ) => {
      'id': id,
      'title': title,
      'subtitle': title,
      'xp_reward': 300,
      'current_progress': 0,
      'max_progress': 3,
      'is_completed': false,
      'duration_minutes': 60,
      'waypoint_count': 3,
      'difficulty': 'medium',
      'is_locked': false,
      'destination_id': int.parse(id),
      'destination_name': title,
      'city': region,
      'province': 'Jawa Tengah',
      'latitude': lat,
      'longitude': lng,
      'region_id': region.toLowerCase(),
      'region_name': '$region, Jawa Tengah',
    };

    // Rawa Pening is ~25 km from Tembalang, Komodo is far from everything.
    final quests = [
      quest('3', 'Jejak Rawa Pening', -7.2857, 110.4372, 'Semarang'),
      quest('4', 'Kota Lama', -6.968, 110.4278, 'Semarang'),
      quest('5', 'Ekspedisi Komodo', -8.55, 119.4833, 'Manggarai'),
    ];

    MockClient server() => MockClient((request) async {
      final body = request.url.path == '/api/gamification/quests'
          ? {'data': quests, 'message': 'ok'}
          : {'data': [], 'message': 'ok'};
      return http.Response(jsonEncode(body), 200);
    });

    Future<ProviderContainer> pumpHub(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: server(), baseUrl: 'http://fake.local'),
          ),
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              lastKnown: FakeLocationService.gpsFix(
                latitude: -8.55,
                longitude: 119.4833,
              ),
            ),
          ),
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20),
          ),
          streakClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 12),
          ),
          journeyClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 12),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        container.read(userLocationProvider);
        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
        await container.read(destinationDirectoryProvider.notifier).refresh();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: HubMisiView(showBackButton: false)),
        ),
      );
      await tester.runAsync(
        () => container.read(hubMisiViewModelProvider.notifier).refresh(),
      );
      await tester.pumpAndSettle();
      return container;
    }

    List<String> ids(ProviderContainer c) => [
      for (final q in c.read(hubVisibleQuestsProvider)) q.id,
    ];

    testWidgets('a picked place lists quests within 50 km, nearest first', (
      tester,
    ) async {
      final container = await pumpHub(tester);
      expect(ids(container), ['5']);
      expect(find.byKey(const ValueKey('hub-misi-wilayah')), findsOneWidget);
      expect(find.byKey(const ValueKey('hub-search-place')), findsNothing);

      container.read(hubSearchedPlaceProvider.notifier).select(_tembalang);
      await tester.pumpAndSettle();

      expect(ids(container), ['4', '3']);
      expect(find.textContaining('Tembalang, Semarang'), findsOneWidget);
      expect(find.text('2 misi'), findsOneWidget);
      final nearest = container.read(hubVisibleQuestsProvider).first;
      expect(nearest.distanceKm, lessThan(20));
    });

    testWidgets('no quest near the place shows the empty text', (tester) async {
      final container = await pumpHub(tester);
      container.read(hubSearchedPlaceProvider.notifier).select(_jayapura);
      await tester.pumpAndSettle();

      expect(ids(container), isEmpty);
      expect(find.text('0 misi'), findsOneWidget);
      expect(find.text('Belum ada misi di sekitar sini'), findsOneWidget);
    });

    testWidgets('my location brings the first list back', (tester) async {
      final container = await pumpHub(tester);
      final before = ids(container);
      container.read(hubSearchedPlaceProvider.notifier).select(_jayapura);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('hub-searched-place-clear')));
      await tester.pumpAndSettle();

      expect(ids(container), before);
      expect(find.text('Belum ada misi di sekitar sini'), findsNothing);
    });

    testWidgets('a place picked on one page leaves the others alone', (
      tester,
    ) async {
      final container = await pumpHub(tester);
      container.read(hubSearchedPlaceProvider.notifier).select(_tembalang);
      await tester.pump();

      expect(container.read(homeSearchedPlaceProvider), isNull);
      expect(container.read(explorationSearchedPlaceProvider), isNull);

      container.read(homeSearchedPlaceProvider.notifier).select(_jayapura);
      container
          .read(explorationSearchedPlaceProvider.notifier)
          .select(_jayapura);
      container.read(hubSearchedPlaceProvider.notifier).clear();
      expect(container.read(homeSearchedPlaceProvider), _jayapura);
      expect(container.read(explorationSearchedPlaceProvider), _jayapura);
    });
  });

  group('Beranda tanpa tempat terpilih', () {
    Future<ProviderContainer> pumpDefault(
      WidgetTester tester,
      Widget body, {
      bool gps = true,
    }) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          homeClockProvider.overrideWithValue(() => DateTime(2026, 10, 21, 18)),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
          destinationRemoteRepositoryProvider.overrideWithValue(
            _FakeNearUser(),
          ),
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              current: gps
                  ? FakeLocationService.gpsFix(
                      latitude: -7.0527,
                      longitude: 110.4354,
                      accuracy: 5,
                    )
                  : null,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        await container.read(destinationDirectoryProvider.notifier).refresh();
        await container.read(userLocationProvider.notifier).refreshFix();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: body)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    final items = HomeRecommendationsWidget.catalogItems(
      DestinationCatalog.nearbyRecommendationIds,
    );

    testWidgets('a server destination next to the user comes first', (
      tester,
    ) async {
      final container = await pumpDefault(
        tester,
        HomeRecommendationsWidget(items: items),
      );

      final shown = container.read(
        homeRecommendationResultsProvider(HomeRecommendationQuery(items)),
      );
      expect(shown.first.id, startsWith('srv-'));
      expect(shown.first.title, 'Desa Adat Dekat');
      expect(
        shown.map((i) => i.id),
        containsAll(DestinationCatalog.nearbyRecommendationIds),
      );
      expect(find.text('Desa Adat Dekat'), findsOneWidget);
    });

    testWidgets('Peta Terdekat lists it with its real distance', (
      tester,
    ) async {
      await pumpDefault(tester, const HomeNearbyMapWidget(playful: true));

      expect(find.text('Desa Adat Dekat'), findsOneWidget);
      expect(find.textContaining('dari lokasimu'), findsWidgets);
    });

    testWidgets('Terdekat darimu is that destination too', (tester) async {
      final container = await pumpDefault(tester, const SizedBox());

      final arrival = container.read(homeArrivalViewModelProvider);
      expect(arrival.destinationName, 'Desa Adat Dekat');
      expect(arrival.distanceLabel, endsWith(' m'));
    });

    testWidgets('without location permission no distance is shown', (
      tester,
    ) async {
      await pumpDefault(
        tester,
        const HomeNearbyMapWidget(isLocationEnabled: false),
        gps: false,
      );

      // The locked card overflows by a few pixels with the test font.
      tester.takeException();
      expect(find.textContaining('dari lokasimu'), findsNothing);
      expect(find.text('Desa Adat Dekat'), findsNothing);
    });
  });
}
