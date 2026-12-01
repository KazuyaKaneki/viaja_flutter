import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_controls.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

import 'exploration_test_harness.dart';

void main() {
  testWidgets(
    'T33: ExplorationHeaderWidget renders title, wilayah card, and search field without Total XP pill',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationHeaderWidget()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Eksplorasi'), findsOneWidget);
      expect(find.byIcon(Icons.bolt_rounded), findsNothing);
      expect(find.textContaining('Total XP'), findsNothing);
      expect(find.text('WILAYAH'), findsOneWidget);
      expect(find.text('Magelang, Jawa Tengah'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      expect(
        find.text('Cari destinasi, waypoint, atau event...'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'T34: ExplorationHeaderWidget displays active category filter chip and amber dot, removes on tap',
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
          .read(explorationViewModelProvider.notifier)
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.wisataBudaya},
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: ExplorationHeaderWidget()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Wisata Budaya  ✕'), findsOneWidget);

      await tester.tap(find.text('Wisata Budaya  ✕'));
      await tester.pumpAndSettle();

      expect(find.text('Wisata Budaya  ✕'), findsNothing);
      expect(
        container.read(explorationViewModelProvider).filters.selectedCategories,
        isEmpty,
      );
    },
  );

  testWidgets(
    'T35: ExplorationGpsStatusChip renders active GPS indicator and text',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationGpsStatusChip()),
      );
      await tester.pumpAndSettle();

      expect(find.text('GPS aktif · akurasi 5 m'), findsOneWidget);
    },
  );

  testWidgets(
    'T36: ExplorationMapControls renders My Location and Layers action buttons',
    (WidgetTester tester) async {
      var myLocationTapped = false;
      var layersTapped = false;

      await tester.pumpWidget(
        createExplorationTestWidget(
          child: ExplorationMapControls(
            onMyLocationTap: () => myLocationTapped = true,
            onLayersTap: () => layersTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);
      expect(find.byIcon(Icons.layers_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.my_location_rounded));
      expect(myLocationTapped, isTrue);

      await tester.tap(find.byIcon(Icons.layers_rounded));
      expect(layersTapped, isTrue);
    },
  );

  testWidgets(
    'T37: ExplorationMapView renders user marker and category markers in Nearest tab',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMapView()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(ExplorationUserMarker), findsOneWidget);
      expect(find.byType(ExplorationCategoryMarker), findsWidgets);
      expect(find.byType(ExplorationMissionWaypointMarker), findsWidgets);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    },
  );

  testWidgets(
    'T38: ExplorationMapView renders trending markers (#1, #2, #3) in Popular tab',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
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
          child: const MaterialApp(home: Scaffold(body: ExplorationMapView())),
        ),
      );
      await tester.pumpAndSettle();

      container
          .read(explorationViewModelProvider.notifier)
          .setTab(ExplorationTab.popular);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationTrendingMarker), findsWidgets);
      expect(find.text('#1'), findsOneWidget);
    },
  );

  testWidgets(
    'T39: ExplorationMapView renders ExplorationPinPopup tooltip when a destination pin is selected',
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

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: ExplorationMapView())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationPinPopup), findsOneWidget);
      expect(find.text('Candi Borobudur'), findsWidgets);
      expect(find.text('350 m'), findsWidgets);
    },
  );

  testWidgets(
    'T40: ExplorationBottomSheet renders Nearest and Popular tabs with destination count chip',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationBottomSheet(destinations: destinations),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Destinasi di sekitar'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('Terdekat'), findsOneWidget);
      expect(find.text('Populer'), findsOneWidget);
      expect(find.text('Urutkan: Jarak'), findsOneWidget);
      expect(find.text('Favorit'), findsOneWidget);
      expect(find.text('Sudah Dikunjungi'), findsOneWidget);
      expect(find.text('Hidden Gems'), findsOneWidget);
    },
  );

  testWidgets(
    'T41: ExplorationBottomSheet hides sort dropdown when Popular tab is selected',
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
          .read(explorationViewModelProvider.notifier)
          .setTab(ExplorationTab.popular);

      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationBottomSheet(destinations: destinations),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Urutkan: Jarak'), findsNothing);
    },
  );

  testWidgets(
    'T42: ExplorationSheetCardPopular toggles destination favorite on heart button tap',
    (WidgetTester tester) async {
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
                  return ExplorationSheetCardPopular(
                    destination: destination,
                    rank: 1,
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
    },
  );

  testWidgets(
    'T43: ExplorationMainView renders on 360dp narrow width screen without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMapView), findsOneWidget);
      expect(find.byType(ExplorationHeaderWidget), findsOneWidget);
      expect(find.byType(ExplorationGpsStatusChip), findsOneWidget);
      expect(find.byType(ExplorationMapControls), findsOneWidget);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);

      await openExplorationListSheet(tester);
      expect(find.byType(ExplorationBottomSheet), findsOneWidget);
    },
  );

  testWidgets(
    'T44: MainNavigationScaffold tab index 1 mounts and displays ExplorationMainView',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
          ],
          child: const MaterialApp(home: MainNavigationScaffold()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMainView), findsNothing);

      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMainView), findsOneWidget);
    },
  );

  testWidgets(
    'T45: Tapping sheet card selects destination pin and displays ExplorationPinPopup tooltip',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationPinPopup), findsNothing);

      await openExplorationListSheet(tester);

      await tester.timedDrag(
        find.text('Destinasi di sekitar'),
        const Offset(0, -300),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Candi Borobudur').first);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationPinPopup), findsOneWidget);
      expect(find.text('350 m'), findsWidgets);
    },
  );

  testWidgets(
    'T46: Sorting by rating and XP in Nearest tab updates the order of sheet destination cards',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      await tester.timedDrag(
        find.text('Destinasi di sekitar'),
        const Offset(0, -600),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      List<String> getRenderedNearCardTitles() {
        return tester
            .widgetList<ExplorationSheetCardNear>(
              find.byType(ExplorationSheetCardNear),
            )
            .map((w) => w.destination.name)
            .toList();
      }

      final initialTitles = getRenderedNearCardTitles();
      expect(initialTitles.take(2).toList(), [
        'Candi Borobudur',
        'Candi Pawon',
      ]);

      await tester.tap(find.text('Urutkan: Jarak'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rating').last);
      await tester.pumpAndSettle();

      expect(find.text('Urutkan: Rating'), findsOneWidget);
      final ratingTitles = getRenderedNearCardTitles();
      expect(ratingTitles.take(3).toList(), [
        'Candi Borobudur',
        'Punthuk Setumbu',
        'Bukit Dagi',
      ]);

      await tester.tap(find.text('Urutkan: Rating'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('XP').last);
      await tester.pumpAndSettle();

      expect(find.text('Urutkan: XP'), findsOneWidget);
      final xpTitles = getRenderedNearCardTitles();
      expect(xpTitles.take(3).toList(), [
        'Candi Borobudur',
        'Punthuk Setumbu',
        'Bukit Rhema (Gereja Ayam)',
      ]);
    },
  );

  testWidgets(
    'T47: Toggling sub-filter updates active subFilters and filters destinations in sheet',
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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      expect(find.text('Favorit'), findsOneWidget);

      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationViewModelProvider)
            .subFilters
            .contains(ExplorationSubFilter.favorite),
        isTrue,
      );
      expect(find.text('Destinasi di sekitar'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationViewModelProvider)
            .subFilters
            .contains(ExplorationSubFilter.favorite),
        isFalse,
      );
      expect(find.text('8'), findsOneWidget);
    },
  );

  testWidgets(
    'T48: Layers and Wilayah buttons open the map style and region dropdown',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.layers_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationMapStyleSheet), findsOneWidget);
      expect(find.text('Standar'), findsOneWidget);
      expect(find.text('Satelit'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationMapStyleSheet), findsNothing);

      await tester.tap(find.text('Magelang, Jawa Tengah'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exploration-region-dropdown')),
        findsOneWidget,
      );
      expect(find.text('Cari lokasi…'), findsOneWidget);
    },
  );

  testWidgets(
    'T49: Initial sort order in Nearest tab is Jarak (ExplorationSortBy.distance)',
    (WidgetTester tester) async {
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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      final state = container.read(explorationViewModelProvider);
      expect(state.sortBy, ExplorationSortBy.distance);
      expect(find.text('Urutkan: Jarak'), findsOneWidget);
      expect(state.destinations.first.id, 'candi-borobudur');
      expect(state.destinations[1].id, 'candi-pawon');
    },
  );

  testWidgets(
    'T50: ExplorationPinPopup disappears when filter or search query removes selectedDestination',
    (WidgetTester tester) async {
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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationPinPopup), findsOneWidget);

      container
          .read(explorationViewModelProvider.notifier)
          .setSearchQuery('Punthuk Setumbu');
      await tester.pumpAndSettle();

      expect(
        container.read(explorationViewModelProvider).selectedDestination,
        isNull,
      );
      expect(find.byType(ExplorationPinPopup), findsNothing);

      container.read(explorationViewModelProvider.notifier).setSearchQuery('');
      await tester.pumpAndSettle();

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationPinPopup), findsOneWidget);

      container
          .read(explorationViewModelProvider.notifier)
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.gunungAlam},
            ),
          );
      await tester.pumpAndSettle();

      expect(
        container.read(explorationViewModelProvider).selectedDestination,
        isNull,
      );
      expect(find.byType(ExplorationPinPopup), findsNothing);
    },
  );

  testWidgets(
    'T51: Tab pill position (getTopLeft) does not shift when switching between Terdekat and Populer',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      final terdekatBefore = tester.getTopLeft(find.text('Terdekat'));
      final populerBefore = tester.getTopLeft(find.text('Populer'));

      await tester.tap(find.text('Populer'));
      await tester.pumpAndSettle();

      final terdekatAfter = tester.getTopLeft(find.text('Terdekat'));
      final populerAfter = tester.getTopLeft(find.text('Populer'));

      expect(terdekatAfter, equals(terdekatBefore));
      expect(populerAfter, equals(populerBefore));
    },
  );
}
