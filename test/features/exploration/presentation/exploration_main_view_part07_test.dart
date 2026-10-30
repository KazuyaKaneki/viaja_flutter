import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

import '../../../helpers/fake_check_in_gateway.dart';

void main() {
  testWidgets(
    'T116: ExplorationSheetCardNear renders favorite heart button in right column and tapping it toggles favorite',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final destination = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) {
                  final favorites = ref.watch(explorationFavoritesProvider);
                  return ExplorationSheetCardNear(
                    destination: destination,
                    isFavorite: favorites.contains(destination.id),
                    onTap: () {},
                    onFavoriteTap: () {
                      ref
                          .read(explorationFavoritesProvider.notifier)
                          .toggle(destination.id);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationFavoritesProvider)
            .contains('candi-borobudur'),
        isFalse,
      );
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationFavoritesProvider)
            .contains('candi-borobudur'),
        isTrue,
      );
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_rounded));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationFavoritesProvider)
            .contains('candi-borobudur'),
        isFalse,
      );
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'T117: isAtLocation updates Borobudur distance to 40 m, GPS chip to Di lokasi, and draws 100 m radius circle',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      // No GPS in tests: the chip says the position is still estimated.
      expect(
        find.text(ExplorationGpsStatusChip.estimatedLabel),
        findsOneWidget,
      );
      expect(find.text('Di lokasi · akurasi 5 m'), findsNothing);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);
      await tester.pumpAndSettle();

      expect(find.text('Di lokasi · akurasi 5 m'), findsOneWidget);
      expect(find.text('Radius check-in 100 m'), findsOneWidget);

      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;
      final borobudur = destinations.firstWhere(
        (d) => d.id == 'candi-borobudur',
      );
      expect(
        HaversineDistanceCalculator.formatDistance(
          borobudur.distanceMeters ?? 0,
        ),
        equals('40 m'),
      );
    },
  );

  testWidgets('T118: Tapping locked Mulai Misi button displays dark toast', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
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

    final borobudur = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-borobudur');

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ExplorationMainView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pump();
    expect(
      find.text('Tiba di lokasi dan check-in dulu untuk membuka misi'),
      findsOneWidget,
    );

    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    container
        .read(homeArrivalViewModelProvider.notifier)
        .arriveAt(DestinationCatalog.candiBorobudur);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pump();
    expect(
      find.text('Tiba di lokasi dan check-in dulu untuk membuka misi'),
      findsOneWidget,
    );
  });

  testWidgets(
    'T119: Tapping Rute opens ExplorationNavigationView and pops on cancel',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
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

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationNavigationView), findsOneWidget);
      expect(find.text('Menuju Candi Borobudur'), findsOneWidget);
      expect(find.text('Lurus 200 m di Jl. Badrawati'), findsOneWidget);
      expect(find.text('Batalkan Navigasi'), findsOneWidget);

      await tester.tap(find.text('Batalkan Navigasi'));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationNavigationView), findsNothing);
      expect(find.byType(ExplorationMainView), findsOneWidget);
    },
  );

  testWidgets(
    'T120: Transport mode pills are removed and route instruction sheet uses DraggableScrollableSheet which collapses and expands smoothly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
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

      expect(find.text('Jalan Kaki'), findsNothing);
      expect(find.text('Motor'), findsNothing);
      expect(find.text('Mobil'), findsNothing);

      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('16 mnt'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^1,2 km · tiba \d\d:\d\d$')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('navigation-cancel-button')),
        findsOneWidget,
      );

      await tester.timedDrag(
        find.byKey(const ValueKey('navigation-sheet-drag-handle')),
        const Offset(0, 300),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(find.text('16 mnt'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^1,2 km · tiba \d\d:\d\d$')),
        findsOneWidget,
      );
      expect(find.text('Lurus 200 m di Jl. Badrawati'), findsNothing);
      expect(
        find.byKey(const ValueKey('navigation-cancel-button')),
        findsNothing,
      );

      await tester.timedDrag(
        find.byKey(const ValueKey('navigation-sheet-drag-handle')),
        const Offset(0, -300),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lurus 200 m di Jl. Badrawati'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('navigation-cancel-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T121: Tapping distance pill triggers arrived state in ExplorationNavigationView',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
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

      expect(find.text('→ 1,2 km'), findsOneWidget);
      expect(find.text('Kamu sudah tiba!'), findsNothing);

      await tester.tap(find.text('→ 1,2 km'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('navigation-arrived-pill')),
        findsOneWidget,
      );
      expect(find.text('40 m'), findsWidgets);
      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(find.text('Lanjut ke Check-in'), findsOneWidget);
      expect(find.text('Tetap di Rute'), findsOneWidget);

      await tester.tap(find.text('Tetap di Rute'));
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsNothing);
      expect(find.text('Lanjut ke Check-in (40 m)'), findsOneWidget);
    },
  );

  testWidgets(
    'T122: Tapping Lanjut ke Check-in closes navigation and shows compact arrival sheet',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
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

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationNavigationView), findsOneWidget);

      await tester.tap(find.text('→ 1,2 km'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjut ke Check-in'));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationNavigationView), findsNothing);
      expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
      expect(find.text('Check-in Sekarang'), findsOneWidget);
      expect(find.text('Mulai Misi (check-in dulu)'), findsOneWidget);
    },
  );

  testWidgets(
    'T123: Tapping Check-in Sekarang records check-in, adds 50 XP, and unlocks Mulai Misi',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(FakeCheckInGateway()),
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

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      final initialXp = container.read(userProgressProvider).currentXp;
      expect(
        container.read(isDestinationCheckedInProvider('candi-borobudur')),
        isFalse,
      );

      await tester.tap(find.text('Check-in Sekarang'));
      await tester.pumpAndSettle();

      expect(
        container.read(isDestinationCheckedInProvider('candi-borobudur')),
        isTrue,
      );
      expect(
        container.read(userProgressProvider).currentXp,
        equals(initialXp + 50),
      );
      expect(
        find.byKey(const ValueKey('checkin-success-sheet')),
        findsOneWidget,
      );
      await tester.tap(find.text('Nanti saja'));
      await tester.pumpAndSettle();

      expect(find.text('Mulai Misi'), findsOneWidget);
      expect(find.text('Check-in Sekarang'), findsNothing);

      final visitedDestinations = container
          .read(explorationRepositoryProvider)
          .queryDestinations(
            filters: const ExplorationFilters(),
            tab: ExplorationTab.nearest,
            sortBy: ExplorationSortBy.distance,
            subFilters: {ExplorationSubFilter.visited},
            checkedInIds: container
                .read(checkedInDestinationsProvider)
                .keys
                .toSet(),
          );
      expect(visitedDestinations.any((d) => d.id == 'candi-borobudur'), isTrue);
    },
  );

  testWidgets(
    'T124: ExplorationNavigationView and arrival detail sheet render on 360x640 screen without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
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

      expect(find.byType(ExplorationNavigationView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
      await tester.pumpAndSettle();
      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final freshBorobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');
      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(freshBorobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T125: Tapping Tetap di Rute preserves full FlutterMap and positions floating button at bottom (dy > screenHeight * 0.70)',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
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

      await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('navigation-stay-on-route-button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('navigation-stay-on-route-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsNothing);
      final mapFinder = find.byType(FlutterMap);
      expect(mapFinder, findsOneWidget);
      final mapRender = tester.renderObject(mapFinder) as RenderBox;
      final mapSize = mapRender.size;
      final screenSize =
          tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(mapSize.width, equals(screenSize.width));
      expect(mapSize.height, equals(screenSize.height));

      final pillFinder = find.byKey(
        const ValueKey('navigation-floating-checkin-pill'),
      );
      expect(pillFinder, findsOneWidget);
      final pillTopLeft = tester.getTopLeft(pillFinder);
      expect(pillTopLeft.dy, greaterThan(screenSize.height * 0.70));
    },
  );

  testWidgets(
    'T126: Destinations without mission (Candi Pawon, Svargabumi) still show their check-in radius in navigation, but are not arrived at before the user is',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);

      final pawon = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-pawon');
      expect(pawon.mission, isNull);

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(pawon);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba di Candi Pawon'), findsNothing);
      expect(find.text('Check-in Sekarang'), findsNothing);
      expect(
        find.byKey(const ValueKey('detail-sheet-route-button')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: pawon),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('navigation-distance-pill')),
        findsOneWidget,
      );
      expect(find.text('→ 1,8 km'), findsOneWidget);
      // Every destination offers check-in, mission or not.
      expect(find.text('Radius check-in 100 m'), findsOneWidget);
      expect(find.text('Kamu sudah tiba!'), findsNothing);
      expect(
        find.text('Check-in aktif saat kamu berada dalam radius 100 m'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('navigation-cancel-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T127: Radius check-in 100 m and distance pills in ExplorationNavigationView are compactly sized',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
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

      final radiusFinder = find.text('Radius check-in 100 m');
      expect(radiusFinder, findsOneWidget);
      final radiusSize = tester.getSize(radiusFinder);
      expect(radiusSize.width, lessThan(260.0));
      expect(radiusSize.height, lessThanOrEqualTo(26.0));

      final distFinder = find.byKey(const ValueKey('navigation-distance-pill'));
      expect(distFinder, findsOneWidget);
      final distSize = tester.getSize(distFinder);
      expect(distSize.width, lessThan(120.0));
      expect(distSize.height, lessThanOrEqualTo(26.0));
    },
  );
}
