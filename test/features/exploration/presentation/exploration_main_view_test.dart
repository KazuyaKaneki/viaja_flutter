import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_route_launcher.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_controls.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_empty_filter_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_disabled_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

Widget _createTestWidget({
  required Widget child,
}) {
  return ProviderScope(
    overrides: [
      tileLayerBuilderProvider.overrideWithValue(
        (context) => const SizedBox.shrink(),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: child,
      ),
    ),
  );
}

Future<void> _openTestListSheet(WidgetTester tester) async {
  final pillFinder = find.byType(ExplorationNearDestinationsPill);
  if (pillFinder.evaluate().isNotEmpty) {
    await tester.tap(pillFinder);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets(
      'T33: ExplorationHeaderWidget renders title, XP bolt chip, wilayah card, and search field',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationHeaderWidget(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi'), findsOneWidget);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
    expect(find.text('4,2k XP'), findsOneWidget);
    expect(find.text('WILAYAH'), findsOneWidget);
    expect(find.text('Magelang, Jawa Tengah'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
    expect(
      find.text('Cari destinasi, waypoint, atau event...'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
  });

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

    container.read(explorationViewModelProvider.notifier).applyFilters(
          const ExplorationFilters(
            selectedCategories: {ExplorationCategory.wisataBudaya},
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationHeaderWidget(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wisata Budaya  ✕'), findsOneWidget);

    await tester.tap(find.text('Wisata Budaya  ✕'));
    await tester.pumpAndSettle();

    expect(find.text('Wisata Budaya  ✕'), findsNothing);
    expect(
      container
          .read(explorationViewModelProvider)
          .filters
          .selectedCategories,
      isEmpty,
    );
  });

  testWidgets('T35: ExplorationGpsStatusChip renders active GPS indicator and text',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationGpsStatusChip(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GPS aktif · akurasi 5 m'), findsOneWidget);
  });

  testWidgets('T36: ExplorationMapControls renders My Location and Layers action buttons',
      (WidgetTester tester) async {
    var myLocationTapped = false;
    var layersTapped = false;

    await tester.pumpWidget(
      _createTestWidget(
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
  });

  testWidgets(
      'T37: ExplorationMapView renders user marker and category markers in Nearest tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMapView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byType(ExplorationUserMarker), findsOneWidget);
    expect(find.byType(ExplorationCategoryMarker), findsWidgets);
    expect(find.byType(ExplorationMissionWaypointMarker), findsWidgets);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMapView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .setTab(ExplorationTab.popular);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationTrendingMarker), findsWidgets);
    expect(find.text('#1'), findsOneWidget);
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMapView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationPinPopup), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsWidgets);
    expect(find.text('350 m'), findsWidgets);
  });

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

    final destinations =
        container.read(explorationViewModelProvider).destinations;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ExplorationBottomSheet(
              destinations: destinations,
            ),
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
  });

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

    final destinations =
        container.read(explorationViewModelProvider).destinations;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ExplorationBottomSheet(
              destinations: destinations,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Urutkan: Jarak'), findsNothing);
  });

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
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isFalse,
    );
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isTrue,
    );
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });

  testWidgets(
      'T43: ExplorationMainView renders on 360dp narrow width screen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMapView), findsOneWidget);
    expect(find.byType(ExplorationHeaderWidget), findsOneWidget);
    expect(find.byType(ExplorationGpsStatusChip), findsOneWidget);
    expect(find.byType(ExplorationMapControls), findsOneWidget);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);

    await _openTestListSheet(tester);
    expect(find.byType(ExplorationBottomSheet), findsOneWidget);
  });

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
        child: const MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMainView), findsNothing);

    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMainView), findsOneWidget);
  });

  testWidgets(
      'T45: Tapping sheet card selects destination pin and displays ExplorationPinPopup tooltip',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationPinPopup), findsNothing);

    await _openTestListSheet(tester);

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
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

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
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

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
  });

  testWidgets(
      'T48: Temporary buttons (Layers, Wilayah) trigger sanitized SnackBar feedback',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.layers_rounded));
    await tester.pump();
    expect(find.text('Pengaturan lapisan peta segera hadir.'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Magelang, Jawa Tengah'));
    await tester.pump();
    expect(find.text('Pemilihan wilayah segera hadir.'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final state = container.read(explorationViewModelProvider);
    expect(state.sortBy, ExplorationSortBy.distance);
    expect(find.text('Urutkan: Jarak'), findsOneWidget);
    expect(state.destinations.first.id, 'candi-borobudur');
    expect(state.destinations[1].id, 'candi-pawon');
  });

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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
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

    container.read(explorationViewModelProvider.notifier).applyFilters(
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
  });

  testWidgets(
      'T51: Tab pill position (getTopLeft) does not shift when switching between Terdekat and Populer',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final terdekatBefore = tester.getTopLeft(find.text('Terdekat'));
    final populerBefore = tester.getTopLeft(find.text('Populer'));

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    final terdekatAfter = tester.getTopLeft(find.text('Terdekat'));
    final populerAfter = tester.getTopLeft(find.text('Populer'));

    expect(terdekatAfter, equals(terdekatBefore));
    expect(populerAfter, equals(populerBefore));
  });

  testWidgets(
      'T52: Sheet drags to full snap and its top edge stays at or below header bottom without overlapping header',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -600),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final headerBottom =
        tester.getBottomLeft(find.byType(ExplorationHeaderWidget)).dy;
    final sheetScrollView = find.descendant(
      of: find.byType(ExplorationBottomSheet),
      matching: find.byType(CustomScrollView),
    );
    final sheetTop = tester.getTopLeft(sheetScrollView).dy;

    expect(sheetTop, closeTo(headerBottom, 1.0));
    expect(sheetTop, greaterThanOrEqualTo(headerBottom - 0.5));
  });

  testWidgets(
      'T53: All non-null assetPath entries in ExplorationRepositoryImpl load successfully via rootBundle.load',
      (WidgetTester tester) async {
    const repo = ExplorationRepositoryImpl();
    final destinations = repo.getAllDestinations();
    final withAssets =
        destinations.where((d) => d.assetPath != null && d.assetPath!.isNotEmpty).toList();

    expect(withAssets, isNotEmpty);

    for (final destination in withAssets) {
      final byteData = await rootBundle.load(destination.assetPath!);
      expect(
        byteData.lengthInBytes,
        greaterThan(0),
        reason: 'Asset ${destination.assetPath} for ${destination.id} must load',
      );
    }
  });

  testWidgets(
      'T54: ExplorationPinPopup bubble is positioned above the selected destination pin',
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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMapView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final selectedPinFinder = find.byWidgetPredicate(
      (w) => w is ExplorationCategoryMarker && w.isSelected,
    );
    expect(selectedPinFinder, findsOneWidget);
    expect(find.byType(ExplorationPinPopup), findsOneWidget);

    final pinRect = tester.getRect(selectedPinFinder);
    final popupRect = tester.getRect(find.byType(ExplorationPinPopup));

    expect(popupRect.top, lessThan(pinRect.top));
    expect(popupRect.bottom - 28.0, lessThanOrEqualTo(pinRect.top + 2.0));
  });

  testWidgets(
      'T55: Popular tab tapping a non-trending card (#4+) selects its pin and displays ExplorationPinPopup',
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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -600),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.text('#1 Trending'), findsOneWidget);
    expect(find.text('#2 Trending'), findsOneWidget);
    expect(find.text('#3 Trending'), findsOneWidget);
    expect(find.text('#4'), findsNothing);
    expect(find.text('#4 Trending'), findsNothing);
    expect(find.text('Bukit Dagi'), findsOneWidget);

    await tester.tap(find.text('Bukit Dagi').first);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).selectedDestination?.id,
      'bukit-dagi',
    );
    expect(find.byType(ExplorationPinPopup), findsOneWidget);
  });

  testWidgets(
      'T56: Sub-filter chips (Favorit, Sudah Dikunjungi, Hidden Gems) render in Popular tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Sudah Dikunjungi'), findsOneWidget);
    expect(find.text('Hidden Gems'), findsOneWidget);
  });

  testWidgets(
      'T57: Default tileLayerBuilderProvider produces TileLayer with OpenStreetMap URL, maxZoom 18, and userAgentPackageName com.example.viaja_app',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    late Widget builtTileLayer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final builder = container.read(tileLayerBuilderProvider);
            builtTileLayer = builder(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(builtTileLayer, isA<TileLayer>());
    final tileLayer = builtTileLayer as TileLayer;
    expect(
      tileLayer.urlTemplate,
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );
    expect(tileLayer.urlTemplate!.contains('{s}'), isFalse);
    expect(tileLayer.maxZoom, 18);
    expect(
      tileLayer.tileProvider.headers['User-Agent'],
      'flutter_map (com.example.viaja_app)',
    );
  });

  testWidgets(
      'T60: Favorit sub-filter updates the destination list and re-validates selectedDestination after toggling heart button',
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

    final favNotifier = container.read(explorationFavoritesProvider.notifier);
    favNotifier.toggle('candi-borobudur');
    favNotifier.toggle('candi-pawon');

    final vm = container.read(explorationViewModelProvider.notifier);
    vm.setTab(ExplorationTab.popular);
    vm.toggleSubFilter(ExplorationSubFilter.favorite);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    expect(
      container.read(explorationViewModelProvider).destinations.length,
      equals(2),
    );

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -600),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final heartFinder = find.descendant(
      of: find.byType(ExplorationSheetCardPopular).first,
      matching: find.byIcon(Icons.favorite_rounded),
    );
    await tester.tap(heartFinder);
    await tester.pumpAndSettle();

    var stateAfter = container.read(explorationViewModelProvider);
    expect(stateAfter.tab, equals(ExplorationTab.popular));
    expect(stateAfter.subFilters, contains(ExplorationSubFilter.favorite));
    expect(stateAfter.destinations.length, equals(1));
    expect(stateAfter.destinations.first.id, equals('candi-pawon'));

    final pawon = stateAfter.destinations.first;
    vm.selectDestination(pawon);
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(find.byType(ExplorationPinPopup), findsOneWidget);

    favNotifier.toggle('candi-pawon');
    await tester.pumpAndSettle();

    stateAfter = container.read(explorationViewModelProvider);
    expect(stateAfter.destinations, isEmpty);
    expect(stateAfter.selectedDestination, isNull);
    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationPinPopup), findsNothing);
  });

  testWidgets(
      'T61: ExplorationSheetCardNear and ExplorationSheetCardPopular thumbnails and placeholders have identical size (80x80)',
      (WidgetTester tester) async {
    const repo = ExplorationRepositoryImpl();
    final all = repo.getAllDestinations();
    final withPhoto = all.firstWhere((d) => d.assetPath != null);
    final withoutPhoto = all.firstWhere((d) => d.assetPath == null);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ExplorationSheetCardNear(
                destination: withPhoto,
                onTap: () {},
              ),
              ExplorationSheetCardPopular(
                destination: withPhoto,
                rank: 1,
                isFavorite: false,
                onTap: () {},
                onFavoriteTap: () {},
              ),
              ExplorationSheetCardNear(
                destination: withoutPhoto,
                onTap: () {},
              ),
              ExplorationSheetCardPopular(
                destination: withoutPhoto,
                rank: 4,
                isFavorite: false,
                onTap: () {},
                onFavoriteTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nearImageFinder = find.descendant(
      of: find.byType(ExplorationSheetCardNear).first,
      matching: find.byType(Image),
    );
    final popularImageFinder = find.descendant(
      of: find.byType(ExplorationSheetCardPopular).first,
      matching: find.byType(Image),
    );

    final nearImageSize = tester.getSize(nearImageFinder);
    final popularImageSize = tester.getSize(popularImageFinder);
    expect(
      nearImageSize,
      equals(
        const Size(
          ExplorationSheetCardDimensions.thumbnailSize,
          ExplorationSheetCardDimensions.thumbnailSize,
        ),
      ),
    );
    expect(popularImageSize, equals(nearImageSize));

    final nearPlaceholderClip = find.descendant(
      of: find.byType(ExplorationSheetCardNear).last,
      matching: find.byType(ClipRRect),
    );
    final popularPlaceholderClip = find.descendant(
      of: find.byType(ExplorationSheetCardPopular).last,
      matching: find.byType(ClipRRect),
    );

    final nearPlaceholderSize = tester.getSize(nearPlaceholderClip);
    final popularPlaceholderSize = tester.getSize(popularPlaceholderClip);
    expect(nearPlaceholderSize, equals(const Size(80, 80)));
    expect(popularPlaceholderSize, equals(nearPlaceholderSize));
  });

  testWidgets(
      'T62: My Location button preserves current zoom (set zoom 13.0, tap button, zoom stays 13.0 and center is simulatedUserLocation)',
      (WidgetTester tester) async {
    final mapController = MapController();

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          mapController: mapController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      mapController.camera.zoom,
      closeTo(ExplorationMapView.initialMapZoom, 0.001),
    );

    mapController.move(const LatLng(-7.5900, 110.1800), 13.0);
    await tester.pumpAndSettle();

    expect(mapController.camera.zoom, closeTo(13.0, 0.001));

    await tester.tap(find.byIcon(Icons.my_location_rounded));
    await tester.pumpAndSettle();

    expect(mapController.camera.zoom, closeTo(13.0, 0.001));
    expect(
      mapController.camera.center.latitude,
      closeTo(simulatedUserLocation.latitude, 0.0001),
    );
    expect(
      mapController.camera.center.longitude,
      closeTo(simulatedUserLocation.longitude, 0.0001),
    );
  });

  testWidgets(
      'T63: Tapping a sheet card centers the camera on the destination in the visible map area above compact sheet while preserving current zoom',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mapController = MapController();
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
          home: Scaffold(
            body: ExplorationMainView(
              mapController: mapController,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    mapController.move(simulatedUserLocation, 16.2);
    await tester.pumpAndSettle();
    expect(mapController.camera.zoom, closeTo(16.2, 0.001));

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -300),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final borobudur = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-borobudur');

    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();

    expect(mapController.camera.zoom, closeTo(16.2, 0.001));
    expect(
      mapController.camera.center.longitude,
      closeTo(borobudur.longitude, 0.0001),
    );

    final headerBottom =
        tester.getBottomLeft(find.byType(ExplorationHeaderWidget)).dy;
    final detailSheetScrollView = find.descendant(
      of: find.byType(ExplorationDetailSheet),
      matching: find.byType(SingleChildScrollView),
    ).first;
    final detailSheetTop = tester.getTopLeft(detailSheetScrollView).dy;
    final expectedVisibleCenterY = (headerBottom + detailSheetTop) / 2.0;

    final pinWorld = mapController.camera.crs.latLngToOffset(
      LatLng(borobudur.latitude, borobudur.longitude),
      mapController.camera.zoom,
    );
    final centerWorld = mapController.camera.crs.latLngToOffset(
      mapController.camera.center,
      mapController.camera.zoom,
    );
    final pinScreenY = 500.0 + (pinWorld.dy - centerWorld.dy);
    expect(pinScreenY, closeTo(expectedVisibleCenterY, 1.0));
  });

  testWidgets(
      'T64: Toggling favorite does not move the camera (center and zoom remain unchanged)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mapController = MapController();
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
          home: Scaffold(
            body: ExplorationMainView(
              mapController: mapController,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    const customCenter = LatLng(-7.6012, 110.2034);
    const customZoom = 15.8;
    mapController.move(customCenter, customZoom);
    await tester.pumpAndSettle();

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -400),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final heartFinder = find.descendant(
      of: find.byType(ExplorationSheetCardPopular).first,
      matching: find.byIcon(Icons.favorite_border_rounded),
    );
    await tester.tap(heartFinder);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).tab,
      equals(ExplorationTab.popular),
    );
    expect(mapController.camera.zoom, closeTo(customZoom, 0.001));
    expect(
      mapController.camera.center.latitude,
      closeTo(customCenter.latitude, 0.0001),
    );
    expect(
      mapController.camera.center.longitude,
      closeTo(customCenter.longitude, 0.0001),
    );
  });

  testWidgets(
      'T65: OSM attribution remains visible (follows sheet top edge and does not cross header bottom) at ciut, setengah, and penuh snaps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final sheetScrollView = find.descendant(
      of: find.byType(ExplorationBottomSheet),
      matching: find.byType(CustomScrollView),
    );
    final attributionFinder = find.byType(ExplorationOsmAttribution);

    double getHeaderBottom() =>
        tester.getBottomLeft(find.byType(ExplorationHeaderWidget)).dy;
    double getSheetTop() => tester.getTopLeft(sheetScrollView).dy;
    Rect getAttributionRect() => tester.getRect(attributionFinder);

    expect(attributionFinder, findsOneWidget);
    final setengahAttr = getAttributionRect();
    final setengahSheetTop = getSheetTop();
    final setengahHeaderBottom = getHeaderBottom();
    expect(setengahAttr.bottom, lessThanOrEqualTo(setengahSheetTop));
    expect(setengahAttr.top, greaterThanOrEqualTo(setengahHeaderBottom));

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, 200),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(attributionFinder, findsOneWidget);
    final ciutAttr = getAttributionRect();
    final ciutSheetTop = getSheetTop();
    final ciutHeaderBottom = getHeaderBottom();
    expect(ciutAttr.bottom, lessThanOrEqualTo(ciutSheetTop));
    expect(ciutAttr.top, greaterThanOrEqualTo(ciutHeaderBottom));
    expect(ciutAttr.top, greaterThan(setengahAttr.top));

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -500),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(attributionFinder, findsOneWidget);
    final penuhAttr = getAttributionRect();
    final penuhHeaderBottom = getHeaderBottom();
    expect(penuhAttr.top, greaterThanOrEqualTo(penuhHeaderBottom));
    expect(penuhAttr.bottom, lessThanOrEqualTo(800.0));
  });

  testWidgets(
      'T66: Multi-frame finger drag from handle expands sheet from ciut (0.20) to setengah (0.45) and penuh (maxChildSize) via controller.size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          sheetController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final sheetWidget = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );
    expect(controller.isAttached, isTrue);
    expect(find.byType(ExplorationOsmAttribution), findsOneWidget);
    expect(controller.size, closeTo(0.45, 0.02));

    final handleFinder = find.descendant(
      of: find.byType(ExplorationBottomSheet),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints?.maxWidth == 36 &&
            w.constraints?.maxHeight == 4,
      ),
    );
    expect(handleFinder, findsOneWidget);

    await tester.timedDrag(
      handleFinder,
      const Offset(0, 200),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(controller.size, closeTo(0.20, 0.02));

    await tester.timedDrag(
      handleFinder,
      const Offset(0, -350),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(controller.size, closeTo(sheetWidget.maxChildSize, 0.02));
  });

  testWidgets(
      'T67: Multi-frame finger drag from card list content area expands sheet to setengah (0.45) and penuh (maxChildSize) via controller.size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          sheetController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final sheetWidget = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );
    expect(controller.isAttached, isTrue);
    expect(find.byType(ExplorationOsmAttribution), findsOneWidget);
    expect(controller.size, closeTo(0.45, 0.02));

    final firstCardFinder = find.byType(ExplorationSheetCardNear).first;
    expect(firstCardFinder, findsOneWidget);

    await tester.timedDrag(
      firstCardFinder,
      const Offset(0, -500),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(controller.size, closeTo(sheetWidget.maxChildSize, 0.02));
  });

  testWidgets(
      'T68: Multi-frame finger drag down collapses sheet from penuh back to setengah (0.45) and ciut (0.20) via controller.size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          sheetController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final sheetWidget = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -250),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(sheetWidget.maxChildSize, 0.02));

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, 220),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(0.45, 0.02));

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, 140),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(controller.size, closeTo(0.20, 0.02));
  });

  testWidgets(
      'T69: ExplorationBottomSheet and DraggableScrollableSheet do not rebuild during sheet drag',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          sheetController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final bottomSheetBefore = tester.widget<ExplorationBottomSheet>(
      find.byType(ExplorationBottomSheet),
    );
    final draggableSheetBefore = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );
    final snapSizesBefore = draggableSheetBefore.snapSizes;

    await tester.timedDrag(
      find.text('Destinasi di sekitar'),
      const Offset(0, -250),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(controller.size, closeTo(draggableSheetBefore.maxChildSize, 0.02));

    final bottomSheetAfter = tester.widget<ExplorationBottomSheet>(
      find.byType(ExplorationBottomSheet),
    );
    final draggableSheetAfter = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );

    expect(identical(bottomSheetBefore, bottomSheetAfter), isTrue);
    expect(identical(draggableSheetBefore, draggableSheetAfter), isTrue);
    expect(identical(snapSizesBefore, draggableSheetAfter.snapSizes), isTrue);
  });

  testWidgets(
      'T70: ExplorationOsmAttribution does not absorb tap or drag gestures on the sheet handle area',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _createTestWidget(
        child: ExplorationMainView(
          sheetController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    final attributionFinder = find.byType(ExplorationOsmAttribution);
    expect(attributionFinder, findsOneWidget);

    final outerIgnorePointer = tester.widget<IgnorePointer>(
      find
          .ancestor(
            of: attributionFinder,
            matching: find.byType(IgnorePointer),
          )
          .first,
    );
    final innerIgnorePointer = tester.widget<IgnorePointer>(
      find.descendant(
        of: attributionFinder,
        matching: find.byType(IgnorePointer),
      ),
    );
    expect(outerIgnorePointer.ignoring, isTrue);
    expect(innerIgnorePointer.ignoring, isTrue);

    final positionedAncestor = tester.widget<Positioned>(
      find
          .ancestor(
            of: attributionFinder,
            matching: find.byType(Positioned),
          )
          .first,
    );
    expect(positionedAncestor.left, isNull);
    expect(positionedAncestor.top, isNull);
    expect(positionedAncestor.right, equals(8.0));
    expect(positionedAncestor.bottom, equals(0.0));

    final handleFinder = find.descendant(
      of: find.byType(ExplorationBottomSheet),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints?.maxWidth == 36 &&
            w.constraints?.maxHeight == 4,
      ),
    );
    await tester.timedDrag(
      handleFinder,
      const Offset(0, -200),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final sheetWidget = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );
    expect(controller.size, closeTo(sheetWidget.maxChildSize, 0.02));
  });

  testWidgets(
      'T71: ExplorationOsmAttribution renders safely before DraggableScrollableController is attached',
      (WidgetTester tester) async {
    final unattachedController = DraggableScrollableController();
    addTearDown(unattachedController.dispose);

    expect(unattachedController.isAttached, isFalse);

    final offset = ExplorationOsmAttribution.computeBottomOffset(
      controller: unattachedController,
      screenHeight: 800.0,
      headerHeight: 178.0,
    );
    expect(offset, closeTo(168.0, 0.01));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                bottom: 0,
                right: 8,
                child: ExplorationOsmAttribution(
                  controller: unattachedController,
                  screenHeight: 800.0,
                  headerHeight: 178.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(unattachedController.isAttached, isFalse);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });

  testWidgets(
      'T73: Selecting destination opens ExplorationDetailSheet in compact snap with G4 contents and hides MainNavigationScaffold navbar',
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

    container.read(homeViewModelProvider.notifier).setNavIndex(1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(container.read(isDetailSheetOpenProvider), isFalse);

    final navOpacityBefore = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityBefore.opacity, equals(1.0));

    await _openTestListSheet(tester);

    final navOpacityWithListSheet = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityWithListSheet.opacity, equals(0.0));

    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();

    expect(container.read(isDetailSheetOpenProvider), isTrue);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-candi-borobudur')),
      findsOneWidget,
    );
    expect(find.byType(ExplorationPinPopup), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-verified-badge')),
      findsOneWidget,
    );
    expect(find.text('Buka'), findsOneWidget);
    expect(find.text(' · Tutup 17:00'), findsOneWidget);
    expect(find.text('Jalan kaki ±5 mnt'), findsOneWidget);
    expect(find.byType(ExplorationMissionCard), findsOneWidget);

    final detailThumbnail = find.descendant(
      of: find.byType(ExplorationDetailSheet),
      matching: find.byType(Image),
    );
    expect(tester.getSize(detailThumbnail), equals(const Size(72, 72)));

    final navOpacityAfter = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityAfter.opacity, equals(0.0));
  });

  testWidgets(
      'T74: Closing ExplorationDetailSheet via timedDrag down or system back restores ExplorationBottomSheet at its previous snap and restores navbar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final listSheetController = DraggableScrollableController();
    addTearDown(listSheetController.dispose);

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
          home: ExplorationMainView(
            sheetController: listSheetController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);
    expect(listSheetController.size, closeTo(0.45, 0.02));

    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(container.read(isDetailSheetOpenProvider), isTrue);

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 420),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationBottomSheet), findsOneWidget);
    expect(container.read(isDetailSheetOpenProvider), isFalse);
    expect(listSheetController.size, closeTo(0.45, 0.02));

    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationBottomSheet), findsOneWidget);
    expect(listSheetController.size, closeTo(0.45, 0.02));
  });

  testWidgets(
      'T75: Selecting another pin while ExplorationDetailSheet is open replaces destination content in place without closing to list sheet',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final borobudurPin = find.byWidgetPredicate(
      (w) =>
          w is ExplorationCategoryMarker &&
          w.destination.id == 'candi-borobudur',
    );
    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationPinPopup), findsOneWidget);
    expect(find.byType(ExplorationDetailSheet), findsNothing);

    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('detail-sheet-candi-borobudur')),
      findsOneWidget,
    );
    expect(find.byType(ExplorationBottomSheet), findsNothing);

    final pawonPin = find.byWidgetPredicate(
      (w) =>
          w is ExplorationCategoryMarker && w.destination.id == 'candi-pawon',
    );
    await tester.tap(pawonPin);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('detail-sheet-candi-borobudur')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-candi-pawon')),
      findsOneWidget,
    );
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(find.text('Candi Pawon'), findsWidgets);
  });

  testWidgets(
      'T76: Tapping Lihat detail selengkapnya link expands ExplorationDetailSheet to G5 snap, rendering full G5 header and components',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail-sheet-expand-link')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(find.text('Cagar Budaya'), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-sheet-share-button')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-favorite-button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('detail-sheet-photos-badge')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-g5-verified-badge')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-large-distance-value')),
      findsOneWidget,
    );
    expect(find.text('JARAK'), findsOneWidget);
    expect(find.text('Jalan Kaki'), findsOneWidget);
    expect(find.text('Jam Buka'), findsOneWidget);
    expect(find.text('Tiket Masuk'), findsOneWidget);
    expect(find.text('Rute ke Gerbang Utama'), findsOneWidget);
    expect(find.text('Info Keselamatan & Aturan'), findsOneWidget);
    expect(find.text('Gunakan alas kaki yang disediakan'), findsOneWidget);
    expect(find.text('Tentang Destinasi'), findsOneWidget);
    expect(find.text('Baca Selengkapnya'), findsOneWidget);
    expect(find.text('#Sejarah'), findsOneWidget);
    expect(
      find.text(
        'Aktifkan GPS presisi tinggi untuk check-in dan verifikasi misi saat tiba di lokasi.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-g5-route-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T77: ExplorationDetailSheet mission lock states (locked vs at-location HomeVariation.secondaryV2) and destination without mission',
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

    final destinations =
        container.read(explorationViewModelProvider).destinations;
    final borobudur =
        destinations.firstWhere((d) => d.id == 'candi-borobudur');
    final pawon = destinations.firstWhere((d) => d.id == 'candi-pawon');

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMissionCard), findsOneWidget);
    expect(find.text('MISI TERSEDIA'), findsOneWidget);
    expect(find.text('Terbuka setelah check-in di lokasi'), findsOneWidget);
    expect(
      find.text('Misi terbuka saat kamu tiba di lokasi (350 m lagi)'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pump();
    expect(find.text('Misi dimulai (simulasi)'), findsNothing);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    await tester.pumpAndSettle();

    expect(find.text('MISI TERSEDIA'), findsOneWidget);
    expect(find.text('Terbuka setelah check-in di lokasi'), findsNothing);
    expect(
      find.byKey(const ValueKey('detail-sheet-mission-locked-helper')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pump();
    expect(find.text('Misi dimulai (simulasi)'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(pawon);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMissionCard), findsNothing);
    expect(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-mission-locked-helper')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-route-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T78: Multi-frame timedDrag down from G5 snap collapses to compact snap and then to closed (0.0), restoring ExplorationBottomSheet',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(find.text('Cagar Budaya'), findsOneWidget);

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 80),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-sheet-expand-link')), findsOneWidget);

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 420),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNull,
    );
  });

  testWidgets(
      'T79: ExplorationDetailSheet and DraggableScrollableSheet do not rebuild during drag between compact and G5 snaps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    final detailSheetBefore = tester.widget<ExplorationDetailSheet>(
      find.byType(ExplorationDetailSheet),
    );
    final draggableBefore = tester.widget<DraggableScrollableSheet>(
      find.descendant(
        of: find.byType(ExplorationDetailSheet),
        matching: find.byType(DraggableScrollableSheet),
      ),
    );

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, -180),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    final detailSheetAfter = tester.widget<ExplorationDetailSheet>(
      find.byType(ExplorationDetailSheet),
    );
    final draggableAfter = tester.widget<DraggableScrollableSheet>(
      find.descendant(
        of: find.byType(ExplorationDetailSheet),
        matching: find.byType(DraggableScrollableSheet),
      ),
    );

    expect(identical(detailSheetBefore, detailSheetAfter), isTrue);
    expect(identical(draggableBefore, draggableAfter), isTrue);
  });

  testWidgets(
      'T80: All G5 expanded components render for Borobudur and destination without mission hides appropriate sections',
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

    final pawon = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-pawon');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(pawon);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(find.text('Rute ke lokasi'), findsOneWidget);
    expect(find.text('Info di lokasi'), findsOneWidget);
    expect(find.byType(ExplorationMissionCard), findsNothing);
    expect(
      find.text(
        'Aktifkan GPS presisi tinggi untuk check-in dan verifikasi misi saat tiba di lokasi.',
      ),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-g5-start-mission-button')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-g5-mission-locked-helper')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-g5-route-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T81: Baca Selengkapnya link in Tentang Destinasi card toggles expansion in place',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('detail-sheet-read-more-link')));
    expect(find.text('Baca Selengkapnya'), findsOneWidget);
    expect(find.text('Sembunyikan'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('detail-sheet-read-more-link')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('detail-sheet-read-more-link')));
    expect(find.text('Sembunyikan'), findsOneWidget);
    expect(find.text('Baca Selengkapnya'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('detail-sheet-read-more-link')));
    await tester.pumpAndSettle();

    expect(find.text('Baca Selengkapnya'), findsOneWidget);
    expect(find.text('Sembunyikan'), findsNothing);
  });

  testWidgets(
      'T82: Hero bookmark/heart button toggles favorite without resetting UI state and synchronizes with sheet card favorite state',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(container.read(explorationFavoritesProvider), isEmpty);

    await tester.tap(find.byKey(const ValueKey('detail-sheet-favorite-button')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider),
      contains('candi-borobudur'),
    );
    expect(
      container.read(explorationViewModelProvider).selectedDestination?.id,
      equals('candi-borobudur'),
    );

    await tester.tap(find.byKey(const ValueKey('detail-sheet-favorite-button')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider),
      isNot(contains('candi-borobudur')),
    );
  });

  testWidgets(
      'T83: Hero Share button and photos badge show expected SnackBars',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-share-button')));
    await tester.pump();
    expect(find.text('Fitur bagikan belum tersedia.'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-photos-badge')));
    await tester.pump();
    expect(find.text('Galeri foto belum tersedia.'), findsOneWidget);
  });

  testWidgets(
      'T84: ExplorationRouteLauncher and ExplorationMissionLauncher are called via providers and can be overridden in tests',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockRoute = _TestRouteLauncher();
    final mockMission = _TestMissionLauncher();

    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
        explorationRouteLauncherProvider.overrideWithValue(mockRoute),
        explorationMissionLauncherProvider.overrideWithValue(mockMission),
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    expect(mockRoute.called, isFalse);
    await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
    await tester.pumpAndSettle();
    expect(mockRoute.called, isTrue);
    expect(mockRoute.destination?.id, equals('candi-borobudur'));

    mockRoute.called = false;
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-route-card-link')));
    await tester.pumpAndSettle();
    expect(mockRoute.called, isTrue);

    mockRoute.called = false;
    await tester.tap(find.byKey(const ValueKey('detail-sheet-g5-route-button')));
    await tester.pumpAndSettle();
    expect(mockRoute.called, isTrue);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    await tester.pumpAndSettle();

    expect(mockMission.called, isFalse);
    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-g5-start-mission-button')),
    );
    await tester.pumpAndSettle();
    expect(mockMission.called, isTrue);
    expect(mockMission.mission?.id, equals('mgl-borobudur-challenge'));
  });

  testWidgets(
      'T85: ExplorationDetailSheet renders without RenderFlex overflow on short and narrow screen (360x640) in both compact and expanded snaps',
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

    final destinations =
        container.read(explorationViewModelProvider).destinations;
    final borobudur =
        destinations.firstWhere((d) => d.id == 'candi-borobudur');
    final pawon = destinations.firstWhere((d) => d.id == 'candi-pawon');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(pawon);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T86: Tapping map markers (category pin, trending pin, mission waypoint flag, user location dot) does not trigger MapOptions.onTap to clear selected destination',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(borobudur);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);

    final waypointFinder = find.byType(ExplorationMissionWaypointMarker).first;
    await tester.tap(waypointFinder);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNotNull,
    );
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);

    final userDotFinder = find.byType(ExplorationUserMarker);
    await tester.tap(userDotFinder);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNotNull,
    );
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);

    await tester.tapAt(const Offset(50, 420));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNull,
    );
    expect(find.byType(ExplorationDetailSheet), findsNothing);
  });

  testWidgets(
      'T87: Switching between Map mode and List mode via Daftar, Peta, and floating buttons',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMapView), findsOneWidget);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(find.byType(ExplorationListView), findsNothing);

    await _openTestListSheet(tester);
    expect(find.byType(ExplorationBottomSheet), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bottom-sheet-list-button')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).viewMode,
      equals(ExplorationViewMode.list),
    );
    expect(find.byType(ExplorationListView), findsOneWidget);
    expect(find.byType(ExplorationMapView), findsNothing);
    expect(find.byType(ExplorationBottomSheet), findsNothing);

    await tester.tap(find.byKey(const ValueKey('list-view-map-button')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).viewMode,
      equals(ExplorationViewMode.map),
    );
    expect(find.byType(ExplorationMapView), findsOneWidget);

    await _openTestListSheet(tester);

    await tester.tap(find.byKey(const ValueKey('bottom-sheet-list-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationListView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('list-view-floating-map-button')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).viewMode,
      equals(ExplorationViewMode.map),
    );
    expect(find.byType(ExplorationMapView), findsOneWidget);
  });

  testWidgets(
      'T88: List mode renders tabs, hides sort on Popular tab, and contains no sub-filters',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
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

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terdekat'), findsOneWidget);
    expect(find.text('Populer'), findsOneWidget);
    expect(find.textContaining('Urutkan:'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byType(ExplorationListView),
        matching: find.byType(FilterChip),
      ),
      findsNothing,
    );

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).tab,
      equals(ExplorationTab.popular),
    );
    expect(find.textContaining('Urutkan:'), findsNothing);

    expect(
      find.byKey(const ValueKey('list-card-trending-badge-candi-borobudur')),
      findsOneWidget,
    );
    expect(find.text('#1 Trending'), findsOneWidget);
    expect(find.text('#2 Trending'), findsOneWidget);
    expect(find.text('#3 Trending'), findsOneWidget);
    expect(find.text('#4 Trending'), findsNothing);
  });

  testWidgets(
      'T89: ExplorationListCard displays distance overlay, rating, category, and toggles favorite',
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
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('350 m dari lokasimu'), findsOneWidget);
    expect(find.text('4,9 (1,2k)'), findsOneWidget);
    expect(find.text('Wisata Budaya'), findsWidgets);
    expect(find.text('+350 XP'), findsWidgets);
    expect(find.text('Buka'), findsWidgets);

    expect(
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isFalse,
    );

    final favBtn = find.byKey(
      const ValueKey('list-card-favorite-button-candi-borobudur'),
    );
    await tester.tap(favBtn);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isTrue,
    );
    expect(
      container.read(explorationViewModelProvider).viewMode,
      equals(ExplorationViewMode.list),
    );
  });

  testWidgets(
      'T90: Lihat Detail button in List Mode opens detail sheet at G5 and closing returns to List Mode',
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
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final detailBtn = find.byKey(
      const ValueKey('list-card-detail-button-candi-borobudur'),
    );
    await tester.ensureVisible(detailBtn);
    await tester.pumpAndSettle();
    await tester.tap(detailBtn);
    await tester.pumpAndSettle();

    expect(
      container.read(explorationViewModelProvider).selectedDestination?.id,
      equals('candi-borobudur'),
    );
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(find.text('Tentang Destinasi'), findsOneWidget);

    container
        .read(explorationViewModelProvider.notifier)
        .clearSelectedDestination();
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationListView), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).viewMode,
      equals(ExplorationViewMode.list),
    );
  });

  testWidgets(
      'T91: ExplorationFilterModal updates draft counts, resets, and applies category filters',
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationFilterModal), findsOneWidget);
    expect(find.text('Filter Destinasi'), findsOneWidget);
    expect(find.text('Terapkan Filter (8 Hasil)'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('filter-category-wisataBudaya')),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 Aktif'), findsOneWidget);
    expect(find.text('Terapkan Filter (5 Hasil)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter-modal-reset-button')));
    await tester.pumpAndSettle();

    expect(find.text('1 Aktif'), findsNothing);
    expect(find.text('Terapkan Filter (8 Hasil)'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('filter-category-wisataBudaya')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('filter-modal-apply-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationFilterModal), findsNothing);
    expect(
      container
          .read(explorationViewModelProvider)
          .filters
          .selectedCategories
          .contains(ExplorationCategory.wisataBudaya),
      isTrue,
    );
    expect(find.text('Wisata Budaya  ✕'), findsOneWidget);

    await tester.tap(find.text('Wisata Budaya  ✕'));
    await tester.pumpAndSettle();

    expect(
      container
          .read(explorationViewModelProvider)
          .filters
          .selectedCategories,
      isEmpty,
    );
  });

  testWidgets(
      'T92: List Mode and Filter Modal render on narrow 360x640 screen without overflow',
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

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExplorationListView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExplorationFilterModal), findsOneWidget);
  });

  testWidgets(
      'T93: Pin popup on narrow screen adapts width to avoid overlapping map controls',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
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
    final popupRender = tester.getRect(find.byType(ExplorationPinPopup));
    final controlsRender = tester.getRect(find.byType(ExplorationMapControls));

    expect(
      popupRender.right <= controlsRender.left ||
          popupRender.left >= controlsRender.right,
      isTrue,
    );
  });

  testWidgets(
      'T94: Dragging down gently from G5 expanded snap settles at compact snap before closing',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sheetController = DraggableScrollableController();
    addTearDown(sheetController.dispose);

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
        child: MaterialApp(
          home: ExplorationMainView(
            detailSheetController: sheetController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('detail-sheet-expand-link')),
    );
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(sheetController.size, greaterThan(0.65));

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 80),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();

    expect(sheetController.size, closeTo(0.55, 0.05));
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-expand-link')),
      findsOneWidget,
    );

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 420),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
  });

  testWidgets('T95: Tapping card body in List Mode does nothing (does not select destination)', (tester) async {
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

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationListView), findsOneWidget);
    expect(container.read(explorationViewModelProvider).selectedDestination, isNull);

    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();

    expect(container.read(explorationViewModelProvider).selectedDestination, isNull);
    expect(container.read(explorationViewModelProvider).viewMode, equals(ExplorationViewMode.list));
    expect(find.byType(ExplorationDetailSheet), findsNothing);
  });

  testWidgets('T96: Tapping Lihat Detail button in List Mode opens detail sheet without MapController error', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final detailBtn = find.byKey(
      const ValueKey('list-card-detail-button-candi-borobudur'),
    );
    await tester.ensureVisible(detailBtn);
    await tester.pumpAndSettle();
    await tester.tap(detailBtn);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(container.read(explorationViewModelProvider).selectedDestination?.id, equals('candi-borobudur'));
  });

  testWidgets('T97: High velocity downward flick from G5 drag handle settles at compact snap first before closing on second drag', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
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

    final sheetController = DraggableScrollableController();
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
        child: MaterialApp(
          home: ExplorationMainView(
            detailSheetController: sheetController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('detail-sheet-expand-link')),
    );
    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(sheetController.size, greaterThan(0.65));

    final frameSizes = <double>[];
    sheetController.addListener(() {
      if (sheetController.isAttached) {
        frameSizes.add(sheetController.size);
      }
    });

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 80),
      const Duration(milliseconds: 100),
    );

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();

    expect(frameSizes, isNotEmpty);
    expect(sheetController.size, closeTo(0.55, 0.05));
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-expand-link')),
      findsOneWidget,
    );

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 420),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNull,
    );
  });

  testWidgets('T98: State G3a renders on map when isGpsEnabled is false along with chips and actions', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(homeViewModelProvider.notifier).setVariation(HomeVariation.missingPermission);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exploration-gps-disabled-chip')), findsOneWidget);
    expect(find.text('GPS mati · Menggunakan area default'), findsOneWidget);
    expect(find.byKey(const ValueKey('exploration-radius-chip')), findsOneWidget);
    expect(find.text('Radius: 10 km'), findsOneWidget);
    expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
    expect(find.text('Lokasi Dinonaktifkan'), findsOneWidget);
    expect(find.textContaining('+150 XP'), findsWidgets);
    expect(find.byKey(const ValueKey('gps-disabled-enable-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('gps-disabled-settings-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('recommendation-borobudur-pill')), findsOneWidget);
    expect(find.byKey(const ValueKey('gps-disabled-bottom-pill')), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('gps-disabled-settings-button')),
    );
    await tester.tap(find.byKey(const ValueKey('gps-disabled-settings-button')));
    await tester.pump();
    expect(find.text('Buka pengaturan perangkat untuk mengaktifkan izin lokasi.'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('recommendation-borobudur-pill')),
    );
    await tester.tap(find.byKey(const ValueKey('recommendation-borobudur-pill')));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(container.read(explorationViewModelProvider).selectedDestination?.id, equals('candi-borobudur'));
  });

  testWidgets('T99: State G3b renders for empty filter results (Bahari and Kuliner) with Reset button', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(explorationViewModelProvider.notifier).applyFilters(
      const ExplorationFilters(
        selectedCategories: {ExplorationCategory.bahari},
      ),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
    expect(find.text('Tidak ada destinasi untuk filter ini'), findsOneWidget);
    expect(find.byKey(const ValueKey('empty-filter-reset-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('empty-filter-expand-radius-button')), findsOneWidget);
    expect(find.text('Perluas Radius (+10 km)'), findsOneWidget);
    expect(find.textContaining('+150 XP'), findsWidgets);
    expect(find.byKey(const ValueKey('empty-filter-recommendation-pill')), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('empty-filter-reset-button')),
    );
    await tester.tap(find.byKey(const ValueKey('empty-filter-reset-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationEmptyFilterCard), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(container.read(explorationViewModelProvider).destinations.length, equals(8));
  });

  testWidgets('T100: Perluas Radius button in G3b updates radius to 20 km and is hidden at 20 km', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(explorationViewModelProvider.notifier).applyFilters(
      const ExplorationFilters(
        selectedCategories: {ExplorationCategory.kuliner},
        maxRadiusKm: 10.0,
      ),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('empty-filter-expand-radius-button')), findsOneWidget);
    expect(find.text('Perluas Radius (+10 km)'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('empty-filter-expand-radius-button')));
    await tester.tap(find.byKey(const ValueKey('empty-filter-expand-radius-button')));
    await tester.pumpAndSettle();

    expect(container.read(explorationViewModelProvider).filters.maxRadiusKm, equals(20.0));
    expect(find.byKey(const ValueKey('empty-filter-expand-radius-button')), findsNothing);
  });

  testWidgets('T101: States G3a and G3b render in List Mode when GPS is disabled or destinations empty', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(explorationViewModelProvider.notifier).setViewMode(ExplorationViewMode.list);
    container.read(homeViewModelProvider.notifier).setVariation(HomeVariation.missingPermission);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationListView), findsOneWidget);
    expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
    expect(find.text('Lokasi Dinonaktifkan'), findsOneWidget);

    container.read(homeViewModelProvider.notifier).enableGps();
    container.read(explorationViewModelProvider.notifier).applyFilters(
      const ExplorationFilters(
        selectedCategories: {ExplorationCategory.bahari},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
    expect(find.text('Tidak ada destinasi untuk filter ini'), findsOneWidget);
  });

  testWidgets('T102: Calling enableGps from G3a button switches Home variation to main and restores map without resetting UI state', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(homeViewModelProvider.notifier).setVariation(HomeVariation.missingPermission);
    container.read(explorationViewModelProvider.notifier).setTab(ExplorationTab.popular);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
    expect(container.read(homeViewModelProvider).variation, equals(HomeVariation.missingPermission));

    await tester.tap(find.byKey(const ValueKey('gps-disabled-enable-button')));
    await tester.pumpAndSettle();

    expect(container.read(homeViewModelProvider).variation, equals(HomeVariation.main));
    expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
    expect(container.read(explorationViewModelProvider).isGpsEnabled, isTrue);
    expect(container.read(explorationViewModelProvider).tab, equals(ExplorationTab.popular));
    expect(find.byType(ExplorationGpsDisabledCard), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
  });

  testWidgets('T103: States G3a and G3b do not obscure header and allow touches outside modal card without absorption', (tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(homeViewModelProvider.notifier).setVariation(HomeVariation.missingPermission);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Magelang, Jawa Tengah'));
    await tester.pump();
    expect(find.text('Pemilihan wilayah segera hadir.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationFilterModal), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter-modal-close-button')));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationFilterModal), findsNothing);
  });

  testWidgets('T104: States G3a and G3b render on narrow 360x640 screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );

    container.read(homeViewModelProvider.notifier).setVariation(HomeVariation.missingPermission);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);

    container.read(homeViewModelProvider.notifier).enableGps();
    container.read(explorationViewModelProvider.notifier).applyFilters(
      const ExplorationFilters(
        selectedCategories: {ExplorationCategory.bahari},
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
  });

  testWidgets('T105: Toggling filter tab between Terdekat and Populer preserves exact map zoom level and camera center', (tester) async {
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

    final mapController = MapController();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMainView(
            mapController: mapController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final zoomBefore = mapController.camera.zoom;
    final centerBefore = mapController.camera.center;

    await _openTestListSheet(tester);

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    expect(mapController.camera.zoom, equals(zoomBefore));
    expect(mapController.camera.center.latitude, closeTo(centerBefore.latitude, 0.0001));
    expect(mapController.camera.center.longitude, closeTo(centerBefore.longitude, 0.0001));

    await tester.tap(find.text('Terdekat'));
    await tester.pumpAndSettle();

    expect(mapController.camera.zoom, equals(zoomBefore));
    expect(mapController.camera.center.latitude, closeTo(centerBefore.latitude, 0.0001));
    expect(mapController.camera.center.longitude, closeTo(centerBefore.longitude, 0.0001));
  });

  testWidgets('T106: Single-tap on map marker displays ExplorationPinPopup without opening detail sheet; double-tap on marker or tapping popup label opens detail sheet', (tester) async {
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

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final borobudurPin = find.byWidgetPredicate(
      (w) =>
          w is ExplorationCategoryMarker &&
          w.destination.id == 'candi-borobudur',
    );

    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationPinPopup), findsOneWidget);
    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(container.read(isDetailSheetOpenProvider), isFalse);

    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(container.read(isDetailSheetOpenProvider), isTrue);

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 420),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);

    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationPinPopup), findsOneWidget);
    expect(find.byType(ExplorationDetailSheet), findsNothing);

    await tester.tap(find.byType(ExplorationPinPopup));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(container.read(isDetailSheetOpenProvider), isTrue);
  });

  testWidgets('T107: Tapping map pin while detail sheet is open updates destination and keeps sheet open, tapping empty map area closes sheet and popup, but tapping marker does not close sheet', (tester) async {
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

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final borobudurPin = find.byWidgetPredicate(
      (w) =>
          w is ExplorationCategoryMarker &&
          w.destination.id == 'candi-borobudur',
    );
    final pawonPin = find.byWidgetPredicate(
      (w) =>
          w is ExplorationCategoryMarker &&
          w.destination.id == 'candi-pawon',
    );

    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();
    await tester.tap(borobudurPin);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail-sheet-candi-borobudur')), findsOneWidget);

    await tester.tap(pawonPin);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail-sheet-candi-pawon')), findsOneWidget);
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);

    await tester.tapAt(const Offset(50, 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationPinPopup), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
  });

  testWidgets('T108: Sub-filter empty result displays single-line text without modal card in bottom sheet and list view; GPS disabled takes priority over empty results', (tester) async {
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

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada destinasi favorit'), findsOneWidget);
    expect(find.byType(ExplorationEmptyFilterCard), findsNothing);

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);
    await tester.pumpAndSettle();

    expect(find.text('Belum ada destinasi favorit'), findsOneWidget);
    expect(find.byType(ExplorationEmptyFilterCard), findsNothing);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.missingPermission);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
    expect(find.text('Belum ada destinasi favorit'), findsNothing);
  });

  testWidgets('T109: ExplorationDetailSheet hero favorite button renders favorite_border_rounded when not favorited and favorite_rounded when favorited', (tester) async {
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsNothing);

    await tester.tap(find.byKey(const ValueKey('detail-sheet-favorite-button')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
  });

  testWidgets('T110: Sub-filter chips render in List Mode (ExplorationListView) and filtering updates displayed cards', (tester) async {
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

    container
        .read(explorationViewModelProvider.notifier)
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Sudah Dikunjungi'), findsOneWidget);
    expect(find.text('Hidden Gems'), findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada destinasi favorit'), findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationListCard), findsWidgets);
  });

  testWidgets('T111: Both Near and Popular sheet cards render distance text and open or closed status indicator', (tester) async {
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

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _openTestListSheet(tester);

    expect(find.byType(ExplorationSheetCardNear), findsWidgets);
    expect(find.text('350 m'), findsWidgets);
    expect(find.text('Buka'), findsWidgets);

    await tester.tap(find.text('Populer'));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationSheetCardPopular), findsWidgets);
    expect(find.text('350 m'), findsWidgets);
    expect(find.text('Buka'), findsWidgets);
  });

  testWidgets('T112: Closed destination renders grayscale filter on thumbnail in sheet cards and list card', (tester) async {
    final container = ProviderContainer();
    final destinations = container.read(explorationViewModelProvider).destinations;
    final svargabumi = destinations.firstWhere((d) => d.id == 'svargabumi-borobudur');
    final borobudur = destinations.firstWhere((d) => d.id == 'candi-borobudur');

    expect(svargabumi.isOpen, isFalse);
    expect(borobudur.isOpen, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExplorationSheetCardNear(
            destination: svargabumi,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExplorationSheetCardNear(
            destination: borobudur,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ColorFiltered), findsNothing);
    expect(find.text('Buka'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExplorationSheetCardPopular(
            destination: svargabumi,
            rank: 4,
            isFavorite: false,
            onTap: () {},
            onFavoriteTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExplorationListCard(
            destination: svargabumi,
            isFavorite: false,
            onFavoriteToggle: () {},
            onDetailTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
  });

  testWidgets('T113: ExplorationNearDestinationsPill renders on map above navbar with destination count when list sheet is closed', (tester) async {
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
        child: const MaterialApp(
          home: Scaffold(
            body: ExplorationMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(find.text('Lihat Destinasi terdekat'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
  });

  testWidgets('T114: Tapping ExplorationNearDestinationsPill opens ExplorationBottomSheet and hides MainNavigationScaffold navbar; closing sheet restores navbar and pill', (tester) async {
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

    container.read(homeViewModelProvider.notifier).setNavIndex(1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    final navOpacityBefore = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityBefore.opacity, equals(1.0));

    await tester.tap(find.byType(ExplorationNearDestinationsPill));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationBottomSheet), findsOneWidget);
    expect(find.byType(ExplorationNearDestinationsPill), findsNothing);
    final navOpacityDuring = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityDuring.opacity, equals(0.0));

    await tester.tapAt(const Offset(50, 350));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    final navOpacityAfter = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity).last,
    );
    expect(navOpacityAfter.opacity, equals(1.0));
  });

  testWidgets('T115: In List Mode, closing ExplorationDetailSheet snaps directly to 0.0 and returns cleanly without rendering G4 compact preview sheet', (tester) async {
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
        .setViewMode(ExplorationViewMode.list);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final detailBtn = find.byKey(
      const ValueKey('list-card-detail-button-candi-borobudur'),
    );
    await tester.ensureVisible(detailBtn);
    await tester.pumpAndSettle();
    await tester.tap(detailBtn);
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).selectedDestination?.id,
      equals('candi-borobudur'),
    );

    await tester.timedDrag(
      find.byKey(const ValueKey('detail-sheet-drag-handle')),
      const Offset(0, 500),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(find.byType(ExplorationBottomSheet), findsNothing);
    expect(find.byType(ExplorationListView), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).selectedDestination,
      isNull,
    );
  });

  testWidgets('T116: ExplorationSheetCardNear renders favorite heart button in right column and tapping it toggles favorite', (tester) async {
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
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isFalse,
    );
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isTrue,
    );
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationFavoritesProvider).contains('candi-borobudur'),
      isFalse,
    );
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });
}

class _TestRouteLauncher implements ExplorationRouteLauncher {
  bool called = false;
  ExplorationDestination? destination;

  @override
  void openRoute(BuildContext context, ExplorationDestination destination) {
    called = true;
    this.destination = destination;
  }
}

class _TestMissionLauncher implements ExplorationMissionLauncher {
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
