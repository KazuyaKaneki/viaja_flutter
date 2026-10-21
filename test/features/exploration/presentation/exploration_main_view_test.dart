import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_route_launcher.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_active_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_check_in_record.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_borobudur_schematic_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_waypoint_list_sheet.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_status_chip.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_controls.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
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
      'T48: Layers and Wilayah buttons open the map style and region dropdown',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _createTestWidget(
        child: const ExplorationMainView(),
      ),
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
    expect(find.byKey(const ValueKey('exploration-region-dropdown')), findsOneWidget);
    expect(find.text('Cari lokasi…'), findsOneWidget);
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
    final withoutPhoto = ExplorationDestination.fromJson(
      Map<String, dynamic>.of(all.last.toJson())..remove('assetPath'),
    );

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
    expect(
      find.text('Tiba di lokasi dan check-in dulu untuk membuka misi'),
      findsOneWidget,
    );
    expect(find.text('Misi dimulai (simulasi)'), findsNothing);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
    expect(find.text('Check-in Sekarang'), findsOneWidget);
    expect(find.text('Mulai Misi (check-in dulu)'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pump();
    expect(
      find.text('Tiba di lokasi dan check-in dulu untuk membuka misi'),
      findsOneWidget,
    );
    expect(find.text('Misi dimulai (simulasi)'), findsNothing);
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Check-in Sekarang'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('checkin-success-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('checkin-success-later-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationMissionBriefingView), findsOneWidget);
    Navigator.of(tester.element(find.byType(ExplorationMissionBriefingView)))
        .pop();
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
      'T83: Hero Share button copies share text and photos badge opens the gallery',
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
    expect(
      find.text('Info destinasi disalin. Tempel untuk membagikan.'),
      findsOneWidget,
    );
    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-photos-badge')));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationPhotoGalleryView), findsOneWidget);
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
    expect(mockMission.called, isFalse);

    ScaffoldMessenger.of(tester.element(find.byType(ExplorationMainView)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    container
        .read(checkedInDestinationsProvider.notifier)
        .checkIn('candi-borobudur');
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploration-region-dropdown')), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploration-region-dropdown')), findsNothing);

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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GPS aktif · akurasi 5 m'), findsOneWidget);
    expect(find.text('Di lokasi · akurasi 5 m'), findsNothing);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    await tester.pumpAndSettle();

    expect(find.text('Di lokasi · akurasi 5 m'), findsOneWidget);
    expect(find.text('Radius check-in 100 m'), findsOneWidget);

    final destinations =
        container.read(explorationViewModelProvider).destinations;
    final borobudur = destinations.firstWhere((d) => d.id == 'candi-borobudur');
    expect(
      HaversineDistanceCalculator.formatDistance(borobudur.distanceMeters ?? 0),
      equals('40 m'),
    );
  });

  testWidgets(
      'T118: Tapping locked Mulai Misi button displays dark toast',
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
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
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
  });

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
    expect(find.text('5 mnt'), findsOneWidget);
    expect(find.text('350 m · tiba 09:12'), findsOneWidget);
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

    expect(find.text('5 mnt'), findsOneWidget);
    expect(find.text('350 m · tiba 09:12'), findsOneWidget);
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
  });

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

    expect(find.text('→ 350 m'), findsOneWidget);
    expect(find.text('Kamu sudah tiba!'), findsNothing);

    await tester.tap(find.text('→ 350 m'));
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
  });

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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationNavigationView), findsOneWidget);

    await tester.tap(find.text('→ 350 m'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lanjut ke Check-in'));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNavigationView), findsNothing);
    expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
    expect(find.text('Check-in Sekarang'), findsOneWidget);
    expect(find.text('Mulai Misi (check-in dulu)'), findsOneWidget);
  });

  testWidgets(
      'T123: Tapping Check-in Sekarang records check-in, adds 50 XP, and unlocks Mulai Misi',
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
    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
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
    expect(find.byKey(const ValueKey('checkin-success-sheet')), findsOneWidget);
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
          checkedInIds: container.read(checkedInDestinationsProvider).keys.toSet(),
        );
    expect(
      visitedDestinations.any((d) => d.id == 'candi-borobudur'),
      isTrue,
    );
  });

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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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

    await tester
        .tap(find.byKey(const ValueKey('navigation-stay-on-route-button')));
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba!'), findsNothing);
    final mapFinder = find.byType(FlutterMap);
    expect(mapFinder, findsOneWidget);
    final mapRender = tester.renderObject(mapFinder) as RenderBox;
    final mapSize = mapRender.size;
    final screenSize = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(mapSize.width, equals(screenSize.width));
    expect(mapSize.height, equals(screenSize.height));

    final pillFinder =
        find.byKey(const ValueKey('navigation-floating-checkin-pill'));
    expect(pillFinder, findsOneWidget);
    final pillTopLeft = tester.getTopLeft(pillFinder);
    expect(pillTopLeft.dy, greaterThan(screenSize.height * 0.70));
  });

  testWidgets(
      'T126: Destinations without mission (Candi Pawon, Svargabumi) at isAtLocation == true do not show check-in or 40m arrival',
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
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);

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
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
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
    expect(find.text('Radius check-in 100 m'), findsNothing);
    expect(find.text('Kamu sudah tiba!'), findsNothing);
    expect(
      find.text('Check-in aktif saat kamu berada dalam radius 100 m'),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('navigation-cancel-button')),
      findsOneWidget,
    );
  });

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
  });

  testWidgets(
      'T128: When isAtLocation && !isCheckedIn for Borobudur, compact sheet hides MISI TERSEDIA card and displays arrival check-in buttons',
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
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);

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

    expect(find.text('MISI TERSEDIA'), findsNothing);
    expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('detail-sheet-start-mission-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T129: Tapping Check-in Sekarang opens ExplorationCheckInSuccessSheet modal with all metrics and info',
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
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);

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

    await tester
        .tap(find.byKey(const ValueKey('detail-sheet-checkin-now-button')));
    await tester.pumpAndSettle();

    final modalFinder = find.byKey(const ValueKey('checkin-success-sheet'));
    expect(modalFinder, findsOneWidget);
    expect(
      find.descendant(of: modalFinder, matching: find.text('Check-in Berhasil!')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: modalFinder, matching: find.text('+50 XP')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: modalFinder, matching: find.text('Stempel')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: modalFinder, matching: find.text('550 XP')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: modalFinder,
        matching: find.text('Candi Borobudur · 09:12 WIB'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: modalFinder,
        matching: find.text('Misi tersedia: Tantangan Borobudur'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: modalFinder,
        matching: find.text('Tercatat di Riwayat Check-in'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'T130: Tapping Nanti saja on check-in sheet closes modal and renders Check In Tercatat compact sheet',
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
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);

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

    await tester
        .tap(find.byKey(const ValueKey('detail-sheet-checkin-now-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('checkin-success-later-button')),
      findsOneWidget,
    );
    await tester
        .tap(find.byKey(const ValueKey('checkin-success-later-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('checkin-success-sheet')), findsNothing);
    expect(find.text('Check-in tercatat 09:12'), findsOneWidget);
    expect(find.text('+50 XP'), findsOneWidget);
    expect(
      find.text('5 waypoint · ±1j 20m · hingga +1.200 XP'),
      findsOneWidget,
    );
    expect(find.text('MISI TERSEDIA'), findsNothing);
  });

  testWidgets(
      'T131: Tapping Mulai Misi opens ExplorationMissionBriefingView with all briefing elements',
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
          home: ExplorationMissionBriefingView(
            destination: borobudur,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationMissionBriefingView), findsOneWidget);
    expect(find.text('Briefing Misi'), findsOneWidget);
    expect(find.text('Tantangan Borobudur'), findsOneWidget);
    expect(find.text('Misi Waypoint'), findsOneWidget);
    expect(find.text('+1.200 XP'), findsOneWidget);
    expect(find.text('5 waypoint'), findsOneWidget);
    expect(find.text('±1j 20m'), findsOneWidget);
    expect(find.text('Sedang'), findsOneWidget);
    expect(find.text('Mode Bermain'), findsOneWidget);
    expect(find.text('Santai'), findsOneWidget);
    expect(find.text('Tantangan'), findsOneWidget);
    expect(find.text('Yang akan kamu lakukan'), findsOneWidget);
    expect(
      find.text('Datangi 5 titik waypoint di kompleks candi'),
      findsOneWidget,
    );
    expect(find.text('Scan QR atau ambil foto di tiap titik'), findsOneWidget);
    expect(find.text('Selesaikan kuis sejarah di akhir misi'), findsOneWidget);
    expect(find.text('Aturan & Keselamatan'), findsOneWidget);
    expect(find.text('✓ Check-in'), findsOneWidget);
    expect(find.text('✓ GPS siap'), findsOneWidget);
    expect(find.text('✓ Kamera siap'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('mission-briefing-start-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T132: Default playMode is Tantangan, and tapping Santai switches mode and dynamic subtext',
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
          home: ExplorationMissionBriefingView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Timer 02:00:00 dimulai saat kamu menekan tombol'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('mission-mode-relaxed')));
    await tester.pumpAndSettle();

    expect(
      find.text('Jelajahi dengan santai tanpa batas waktu'),
      findsOneWidget,
    );
  });

  testWidgets(
      'T133: Tapping Mulai Misi in ExplorationMissionBriefingView calls ExplorationActiveMissionLauncher with selected mode',
      (WidgetTester tester) async {
    final activeLauncher = _TestActiveMissionLauncher();
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
        explorationActiveMissionLauncherProvider
            .overrideWithValue(activeLauncher),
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
          home: ExplorationMissionBriefingView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('mission-mode-relaxed')));
    await tester.pumpAndSettle();

    await tester
        .tap(find.byKey(const ValueKey('mission-briefing-start-button')));
    await tester.pumpAndSettle();

    expect(activeLauncher.called, isTrue);
    expect(activeLauncher.destination?.id, equals('candi-borobudur'));
    expect(activeLauncher.playMode, equals(ExplorationMissionPlayMode.relaxed));
  });

  testWidgets(
      'T134: ExplorationCheckInSuccessSheet, Check In Tercatat sheet, and ExplorationMissionBriefingView render on 360x640 screen without overflow',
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
          home: Scaffold(
            body: ExplorationCheckInSuccessSheet(
              destination: borobudur,
              checkInTime: '09:12',
              onStartMission: () {},
              onLater: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMissionBriefingView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T135: Tapping distance pill on destination without mission triggers arrival sheet with Selesai Navigasi and Tetap di Rute',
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

    final svargabumi = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'svargabumi-borobudur');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationNavigationView(destination: svargabumi),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('navigation-distance-pill')), findsOneWidget);
    expect(find.text('Kamu sudah tiba!'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('navigation-arrived-pill')), findsOneWidget);
    expect(find.text('40 m'), findsWidgets);
    expect(find.text('Kamu sudah tiba!'), findsOneWidget);
    expect(
      find.text('Kamu telah sampai di Svargabumi Borobudur'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('navigation-finish-button')),
      findsOneWidget,
    );
    expect(find.text('Selesai Navigasi'), findsOneWidget);
    expect(find.text('Lanjut ke Check-in'), findsNothing);
    expect(find.text('Tetap di Rute'), findsOneWidget);

    await tester.tap(find.text('Tetap di Rute'));
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba!'), findsNothing);
    expect(find.text('Kamu sudah tiba (40 m)'), findsOneWidget);

    await tester.tap(find.text('Kamu sudah tiba (40 m)'));
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba!'), findsOneWidget);
    expect(find.text('Selesai Navigasi'), findsOneWidget);
  });

  testWidgets(
      'T136: Tapping Selesai Navigasi closes ExplorationNavigationView and returns to standard detail sheet without check-in',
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

    final svargabumi = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'svargabumi-borobudur');

    container
        .read(explorationViewModelProvider.notifier)
        .selectDestination(svargabumi);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('detail-sheet-route-button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNavigationView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
    await tester.pumpAndSettle();

    expect(find.text('Selesai Navigasi'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('navigation-finish-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationNavigationView), findsNothing);
    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(find.text('Check-in Sekarang'), findsNothing);
    expect(find.text('Kamu sudah tiba di Svargabumi Borobudur'), findsNothing);
    expect(find.text('Mulai Misi'), findsNothing);
    expect(find.byKey(const ValueKey('detail-sheet-route-button')), findsOneWidget);
  });

  test(
      'T137: ExplorationRoadGraph findPathBfs and findPathDfs return valid paths for all 8 destinations with BFS hop count <= DFS hop count',
      () {
    const destinationIds = [
      'candi-borobudur',
      'candi-pawon',
      'svargabumi-borobudur',
      'bukit-dagi',
      'desa-wisata-candirejo',
      'candi-mendut',
      'punthuk-setumbu',
      'bukit-rhema',
    ];

    for (final id in destinationIds) {
      final bfs = ExplorationRoadGraph.instance.findPathBfs('user-start', id);
      final dfs = ExplorationRoadGraph.instance.findPathDfs('user-start', id);

      expect(bfs, isNotEmpty);
      expect(dfs, isNotEmpty);

      expect(bfs.first.id, equals('user-start'));
      expect(dfs.first.id, equals('user-start'));

      expect(bfs.first.latitude, equals(-7.609500));
      expect(bfs.first.longitude, equals(110.206500));
      expect(dfs.first.latitude, equals(-7.609500));
      expect(dfs.first.longitude, equals(110.206500));

      expect(bfs.last.id, equals(id));
      expect(dfs.last.id, equals(id));

      expect(bfs.length, lessThanOrEqualTo(dfs.length));
      expect(bfs.length, greaterThanOrEqualTo(4));
    }
  });

  testWidgets(
      'T138: ExplorationNavigationView renders multi-node PolylineLayer from BFS and dynamic route steps according to road names',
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
        child: MaterialApp(
          home: ExplorationNavigationView(destination: pawon),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final polylineFinder = find.byType(PolylineLayer);
    expect(polylineFinder, findsOneWidget);
    final polylineLayer = tester.widget<PolylineLayer>(polylineFinder);
    expect(polylineLayer.polylines.first.points.length, greaterThanOrEqualTo(4));

    expect(find.text('Telusuri Jl. Balaputradewa'), findsOneWidget);
    expect(
      find.text('Belok menuju Jl. Brojonalan ke Candi Pawon'),
      findsOneWidget,
    );
  });

  testWidgets(
      'T139: Pressing navigation-step-forward-button advances user marker node by node, reduces distance, and triggers arrival at last node',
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

    final forwardButton =
        find.byKey(const ValueKey('navigation-step-forward-button'));
    expect(forwardButton, findsOneWidget);

    final initialPolylineLayer =
        tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(initialPolylineLayer.polylines.length, equals(1));
    expect(initialPolylineLayer.polylines[0].color, equals(AppColors.brandBlue));

    await tester.tap(forwardButton);
    await tester.pumpAndSettle();

    final steppedPolylineLayer =
        tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(steppedPolylineLayer.polylines.length, equals(2));
    expect(
      steppedPolylineLayer.polylines[0].color,
      equals(AppColors.slateBorder),
    );
    expect(
      steppedPolylineLayer.polylines[1].color,
      equals(AppColors.brandBlue),
    );

    while (find.text('Kamu sudah tiba!').evaluate().isEmpty) {
      await tester.tap(forwardButton);
      await tester.pumpAndSettle();
    }

    expect(find.text('Kamu sudah tiba!'), findsOneWidget);
    expect(find.text('Lanjut ke Check-in'), findsOneWidget);
  });

  test(
      'T140: ExplorationRoadGraph fetchOsrmOrBfsPath returns valid road nodes with fallback to BFS in test environment',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final borobudur = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-borobudur');
    final path =
        await ExplorationRoadGraph.instance.fetchOsrmOrBfsPath(borobudur);
    expect(path, isNotEmpty);
    expect(path.first.id, equals('user-start'));
    expect(path.last.id, equals('candi-borobudur'));
    expect(path.length, greaterThanOrEqualTo(4));
  });

  testWidgets(
      'T141: Inisialisasi misi Borobudur 5 waypoint, stage awal preparingRoute, skip menyiapkan rute menjadi navigating',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Misi dimulai! Menyiapkan rute...'), findsOneWidget);
    expect(find.text('Menuju WP #1 · Gerbang Utama'), findsOneWidget);
    expect(find.byKey(const ValueKey('skip-preparing-route-button')),
        findsOneWidget);

    await tester
        .tap(find.byKey(const ValueKey('skip-preparing-route-button')));
    await tester.pumpAndSettle();

    expect(find.text('Lurus menuju gerbang'), findsOneWidget);
    expect(find.text('35 m di depan'), findsOneWidget);
    expect(find.text('35 m'), findsWidgets);
    expect(find.text('±1 mnt'), findsOneWidget);
  });

  testWidgets(
      'T142: Render header aktif (tombol pause, judul misi Borobudur, avatar), bar progres 5 segmen, pil live, timer, dan XP',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('active-mission-pause-button')),
        findsOneWidget);
    expect(find.text('Misi Borobudur'), findsOneWidget);
    expect(find.text('Mode Tantangan'), findsOneWidget);
    expect(find.text('AP'), findsOneWidget);

    expect(find.text('● LIVE'), findsOneWidget);
    expect(find.byKey(const ValueKey('active-mission-timer-trigger')),
        findsOneWidget);
    expect(find.text('02:00:00'), findsOneWidget);
    expect(find.text('5 waypoint'), findsOneWidget);
    expect(find.text('0/5 Waypoint'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets(
      'T143: Render canvas peta skematik Borobudur, marker 5 waypoint, label orientasi kardinal, kontrol peta, dan skala 50 m',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationBorobudurSchematicMap), findsOneWidget);
    expect(find.text('WP #1'), findsOneWidget);
    expect(find.text('WP #2'), findsOneWidget);
    expect(find.text('WP #3'), findsOneWidget);
    expect(find.text('WP #4'), findsOneWidget);
    expect(find.text('WP #5'), findsOneWidget);

    expect(find.byKey(const ValueKey('active-mission-waypoint-list-button')),
        findsOneWidget);
    expect(find.text('● GPS ±3 m'), findsOneWidget);
    expect(find.text('50 m'), findsOneWidget);
  });

  testWidgets(
      'T144: Tap marker aktif atau kapsul jarak memicu geofence aktif (stage = nearWaypoint), render kartu target identifikasi dan stempel paspor',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('active-waypoint-distance-pill')),
        findsOneWidget);
    await tester
        .tap(find.byKey(const ValueKey('active-waypoint-distance-pill')));
    await tester.pumpAndSettle();

    expect(find.text('● 8 Meter'), findsOneWidget);
    expect(find.text('Dalam jangkauan scan (radius 10 m)'), findsOneWidget);
    expect(
        find.text('Pastikan plakat terbaca jelas di dalam bingkai.'),
        findsOneWidget);
    expect(find.text('TARGET IDENTIFIKASI'), findsOneWidget);
    expect(find.text('Plakat Selamat Datang No. 1'), findsOneWidget);
    expect(find.text('Cari plakat batu di sisi kiri gerbang'), findsOneWidget);
    expect(find.text('STEMPEL PASPOR'), findsOneWidget);
    expect(find.text('1/5 stempel'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('scan-qr-plakat-button')), findsOneWidget);
  });

  testWidgets(
      'T145: Tap tombol Scan QR Plakat menyelesaikan waypoint saat ini, menambah XP (+150 XP ke userProgress), dan memajukan navigasi ke WP #2',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester
        .tap(find.byKey(const ValueKey('active-waypoint-distance-pill')));
    await tester.pumpAndSettle();

    final prevXp = container.read(userProgressProvider).currentXp;
    await tester.tap(find.byKey(const ValueKey('scan-qr-plakat-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationWaypointVerificationView), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('verification-see-result-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationWaypointVerificationView), findsNothing);
    expect(find.text('Waypoint #1 Terverifikasi!'), findsOneWidget);
    expect(container.read(userProgressProvider).currentXp, equals(prevXp + 150));

    await tester.tap(find.byKey(const ValueKey('next-waypoint-button')));
    await tester.pumpAndSettle();

    expect(find.text('Belok kiri di Selasar Barat'), findsOneWidget);
    expect(find.text('150 m'), findsWidgets);
    expect(find.text('±2 mnt'), findsOneWidget);
  });

  testWidgets(
      'T146: Tap tombol daftar waypoint membuka sheet ExplorationWaypointListSheet menampilkan ringkasan 5 waypoint dengan status selesai, aktif, terkunci',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
        find.byKey(const ValueKey('active-mission-waypoint-list-button')));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Waypoint'), findsOneWidget);
    expect(find.text('5 Checkpoint Candi Borobudur'), findsOneWidget);
    expect(find.text('0 Selesai'), findsOneWidget);
    expect(find.text('1 Aktif'), findsOneWidget);
    expect(find.text('4 Terkunci'), findsOneWidget);

    expect(find.text('WP #1 · Gerbang Utama'), findsOneWidget);
    expect(find.text('WP #2 · Relief Barat'), findsOneWidget);
    expect(find.text('WP #3 · Relief Karmawibhangga'), findsOneWidget);
    expect(find.text('WP #4 · Stupa Utama'), findsOneWidget);
    expect(find.text('WP #5 · Taman Aksobya'), findsOneWidget);

    expect(find.byKey(const ValueKey('navigate-to-active-waypoint-button')),
        findsOneWidget);
    await tester
        .tap(find.byKey(const ValueKey('navigate-to-active-waypoint-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationWaypointListSheet), findsNothing);
  });

  testWidgets(
      'T147: Tap tombol jeda di header membuka dialog jeda misi (Jeda Misi?), serta tombol batalkan misi membuka dialog batal misi dengan peringatan reset progres',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester
        .tap(find.byKey(const ValueKey('active-mission-pause-button')));
    await tester.pumpAndSettle();

    expect(find.text('Jeda Misi?'), findsOneWidget);
    expect(
        find.text('Waktu dan progres waypoint kamu akan tersimpan sementara.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('resume-mission-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('save-exit-mission-button')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('cancel-mission-button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cancel-mission-button')));
    await tester.pumpAndSettle();

    expect(find.text('Batalkan Misi?'), findsOneWidget);
    expect(
        find.text(
            'Progres 0/5 waypoint akan direset. XP waypoint yang sudah kamu raih (0 XP) tetap aman.'),
        findsOneWidget);
    expect(
        find.text(
            'Bonus penyelesaian dan Mode Tantangan tidak bisa didapat jika misi dibatalkan.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-cancel-mission-button')),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('back-to-mission-button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('back-to-mission-button')));
    await tester.pumpAndSettle();

    expect(find.text('Batalkan Misi?'), findsNothing);
  });

  testWidgets(
      'T148: Tap trigger waktu habis menampilkan dialog waktu habis (Waktu Habis) dengan opsi lanjutkan tanpa timer atau keluar misi',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester
        .tap(find.byKey(const ValueKey('active-mission-timer-trigger')));
    await tester.pumpAndSettle();

    expect(find.text('Waktu Habis'), findsOneWidget);
    expect(
        find.text(
            'Waktu mode tantangan telah berakhir saat kamu berada di Waypoint #1.'),
        findsOneWidget);
    expect(
        find.text(
            'Kamu masih bisa menyelesaikan waypoint tersisa dalam mode santai tanpa batas waktu.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('continue-without-timer-button')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('exit-mission-button')), findsOneWidget);

    await tester
        .tap(find.byKey(const ValueKey('continue-without-timer-button')));
    await tester.pumpAndSettle();

    expect(find.text('Waktu Habis'), findsNothing);
    expect(find.byKey(const ValueKey('active-mission-timer-trigger')),
        findsNothing);
  });

  testWidgets(
      'T149: Layar verifikasi foto AI Vision status analyzing merender 3 baris checklist, tombol mohon tunggu, dan tombol batalkan',
      (WidgetTester tester) async {
    final waypoint = borobudurWaypointTasks.first;
    await tester.pumpWidget(
      MaterialApp(
        home: ExplorationWaypointVerificationView(waypoint: waypoint),
      ),
    );
    await tester.pump();

    expect(find.text('Verifikasi Foto'), findsOneWidget);
    expect(find.text('WP #1 · Gerbang Utama'), findsOneWidget);
    expect(find.text('Menganalisis'), findsOneWidget);
    expect(find.text('✦ AI Vision · Borobudur'), findsOneWidget);
    expect(
        find.text(
            'Lokasi GPS sesuai radius target (${waypoint.nearDistanceMeters} m)'),
        findsOneWidget);
    expect(find.text(waypoint.aiAnalyzingText), findsOneWidget);
    expect(find.text('Menyelesaikan ekspedisi...'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('verification-wait-button')), findsOneWidget);
    expect(find.text('Batalkan'), findsOneWidget);

    await tester.ensureVisible(find.text('Batalkan'));
    await tester.pump();
    await tester.tap(find.text('Batalkan'));
    await tester.pump();
  });

  testWidgets(
      'T150: Transisi verifikasi analyzing ke matched menampilkan centang hijau Foto Cocok, subtitle cocok, info box, dan tombol Lihat Hasil',
      (WidgetTester tester) async {
    final waypoint = borobudurWaypointTasks.first;
    await tester.pumpWidget(
      MaterialApp(
        home: ExplorationWaypointVerificationView(waypoint: waypoint),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('verification-wait-button')));
    await tester.pumpAndSettle();

    expect(find.text('✓ Akurasi 98,4%'), findsOneWidget);
    expect(find.text('Foto Cocok!'), findsOneWidget);
    expect(find.text(waypoint.aiMatchedSubtitle), findsOneWidget);
    expect(find.text('Foto otomatis tersimpan ke Jurnal Perjalanan.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('verification-see-result-button')),
        findsOneWidget);
  });

  testWidgets(
      'T151: Toggle status verifikasi via trigger AI Vision menampilkan kondisi Foto Belum Cocok, tips perbaikan, tombol ambil ulang, dan tombol kode plakat',
      (WidgetTester tester) async {
    final waypoint = borobudurWaypointTasks.first;
    await tester.pumpWidget(
      MaterialApp(
        home: ExplorationWaypointVerificationView(waypoint: waypoint),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('verification-wait-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('ai-vision-badge-trigger')));
    await tester.pumpAndSettle();

    expect(find.text('✕ Tidak cocok'), findsOneWidget);
    expect(find.text('Foto Belum Cocok'), findsOneWidget);
    expect(find.text('Pastikan sudut pengambilan sejajar dengan objek'),
        findsOneWidget);
    expect(find.text('Hindari pantulan cahaya berlebih atau bayangan tebal'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('verification-retake-button')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('verification-manual-code-button')),
        findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verification-retake-button')));
    await tester.pumpAndSettle();
    expect(find.text('Foto Cocok!'), findsOneWidget);
  });

  testWidgets(
      'T152: Verifikasi via tombol Lihat Hasil menambah XP waypoint, menampilkan sheet Waypoint Terverifikasi dengan 3 metriks dan kartu pratinjau langkah berikutnya',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .arriveAtCurrentWaypoint();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('scan-qr-plakat-button')));
    await tester.pumpAndSettle();

    await tester
        .tap(find.byKey(const ValueKey('verification-see-result-button')));
    await tester.pumpAndSettle();

    expect(find.text('Waypoint #1 Terverifikasi!'), findsOneWidget);
    expect(find.text('QR terverifikasi'), findsOneWidget);
    expect(find.text('Gerbang Utama · Candi Borobudur'), findsOneWidget);
    expect(find.text('+150 XP'), findsWidgets);
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('150 XP'), findsWidgets);
    expect(find.text('Berikutnya: WP #2 Relief Barat'), findsOneWidget);
    expect(find.text('150 m · ±2 mnt'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-waypoint-button')), findsOneWidget);
  });

  testWidgets(
      'T153: Subtitle header aktif menjadi Jejak Nusantara Babak 02 saat waypointVerified, dan tap Lanjut ke Waypoint #2 memajukan ke navigating WP #2',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();
    await tester.pumpAndSettle();

    expect(find.text('Jejak Nusantara · Babak 02'), findsOneWidget);
    expect(find.text('Lanjut ke Waypoint #2 →'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('next-waypoint-button')));
    await tester.pumpAndSettle();

    expect(find.text('Mode Tantangan'), findsOneWidget);
    expect(find.text('Belok kiri di Selasar Barat'), findsOneWidget);
  });

  testWidgets(
      'T154: Verifikasi WP #5 merender sheet selesai dengan label Total waypoint, kartu pratinjau piala emas, dan tombol Selesaikan Misi',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    for (int i = 0; i < 4; i++) {
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .advanceToNextWaypoint();
    }

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Waypoint #5 Terverifikasi!'), findsOneWidget);
    expect(find.text('Taman Aksobya · Candi Borobudur'), findsOneWidget);
    expect(find.text('Total waypoint'), findsOneWidget);
    expect(find.text('Semua waypoint selesai!'), findsOneWidget);
    expect(find.text('Selesaikan misi untuk klaim hadiah'), findsOneWidget);
    expect(find.byKey(const ValueKey('finish-mission-button')), findsOneWidget);
  });

  testWidgets(
      'T155: Layar ExplorationMissionCompletedView menampilkan medali emas, judul tuntas, rincian reward amber, lencana Legendary, dan statistik',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    for (int i = 0; i < 5; i++) {
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      if (i < 4) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .advanceToNextWaypoint();
      }
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMissionCompletedView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Misi Selesai'), findsOneWidget);
    expect(find.text('Tantangan Borobudur Tuntas!'), findsOneWidget);
    expect(find.text('Misi Selesai · 5/5 Waypoint'), findsOneWidget);
    expect(find.text('+1.200 XP'), findsOneWidget);
    expect(find.text('5 Waypoint Terverifikasi'), findsOneWidget);
    expect(find.text('+800 XP'), findsOneWidget);
    expect(find.text('Bonus Penyelesaian'), findsOneWidget);
    expect(find.text('+200 XP'), findsWidgets);
    expect(find.text('Bonus Mode Tantangan'), findsOneWidget);
    expect(find.text('Lencana'), findsOneWidget);
    expect(find.text('Borobudur · 5/5'), findsOneWidget);
    expect(find.text('Legendary'), findsOneWidget);
    expect(find.text('01:40:30'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    expect(find.byKey(const ValueKey('claim-mission-reward-button')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('back-to-home-button')), findsOneWidget);
  });

  testWidgets(
      'T156: Bagikan ke Feeds membuka buat postingan berlencana, +50 XP hanya setelah publikasi sekali, lalu klaim hadiah',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    for (int i = 0; i < 5; i++) {
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      if (i < 4) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .advanceToNextWaypoint();
      }
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMissionCompletedView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final prevXp = container.read(userProgressProvider).weeklyXp;
    await tester.ensureVisible(find.byKey(const ValueKey('share-to-feeds-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
    await tester.pumpAndSettle();

    expect(find.byType(FeedCreatePostView), findsOneWidget);
    expect(
        find.byKey(const ValueKey('feed-badge-attachment-borobudur-master-kuil')),
        findsOneWidget);
    expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(FeedCreatePostView), findsNothing);
    expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));
    expect(find.text('Berhasil dibagikan ke Feeds! +50 XP'), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('share-to-feeds-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Publikasikan Postingan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publikasikan Postingan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    expect(find.byType(FeedCreatePostView), findsNothing);
    expect(container.read(userProgressProvider).weeklyXp,
        equals(prevXp + 50));
    expect(find.text('Berhasil dibagikan ke Feeds! +50 XP'), findsOneWidget);
    expect(find.text('Dibagikan'), findsOneWidget);
    final sharedPost = container.read(feedsViewModelProvider).posts.first;
    expect(sharedPost.badge?.id, equals('borobudur-master-kuil'));
    expect(sharedPost.caption,
        'Baru saja menuntaskan Tantangan Borobudur dan meraih lencana Borobudur!');

    await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
    await tester.pumpAndSettle();
    expect(find.byType(FeedCreatePostView), findsNothing);
    expect(container.read(userProgressProvider).weeklyXp,
        equals(prevXp + 50));

    await tester.tap(find.byKey(const ValueKey('claim-mission-reward-button')));
    await tester.pumpAndSettle();

    expect(
        container
            .read(explorationActiveMissionViewModelProvider)
            .isFinalRewardClaimed,
        isTrue);
  });

  testWidgets(
      'T157: Cancel confirmation dialog flow cancels active mission and resets state',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const ValueKey('open-active-mission'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ExplorationActiveMissionView(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-active-mission')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('active-mission-pause-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('pause-mission-dialog')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cancel-mission-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('cancel-mission-dialog')), findsOneWidget);
    expect(find.text('Batalkan Misi?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-cancel-mission-button')));
    await tester.pumpAndSettle();

    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.isMissionActive, isFalse);
    expect(state.completedCount, equals(0));
  });

  testWidgets(
      'T158: Save and exit temporarily preserves waypoint progress and briefing shows resume button',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .advanceToNextWaypoint();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const ValueKey('open-active-mission-save'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ExplorationActiveMissionView(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-active-mission-save')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('active-mission-pause-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-exit-mission-button')));
    await tester.pumpAndSettle();

    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.isMissionActive, isFalse);
    expect(state.isSessionPaused, isTrue);
    expect(state.completedCount, equals(1));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMissionBriefingView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lanjutkan Misi (1/5 Waypoint)'), findsOneWidget);
  });

  testWidgets(
      'T159: XP duplicate exploit prevention across mission reset/cancel',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    final initialXp = container.read(userProgressProvider).currentXp;

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();

    final xpAfterFirst = container.read(userProgressProvider).currentXp;
    expect(xpAfterFirst, equals(initialXp + 150));

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .cancelMission();

    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .markCurrentWaypointVerified();

    final xpAfterRestart = container.read(userProgressProvider).currentXp;
    expect(xpAfterRestart, equals(initialXp + 150));
  });

  testWidgets(
      'T160: Completed mission sets isMissionCompleted true and displays green badge and repeat mission button',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);

    for (int i = 0; i < 5; i++) {
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      if (i < 4) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .advanceToNextWaypoint();
      }
    }
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();

    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.isMissionCompleted, isTrue);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMissionBriefingView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ulangi Misi'), findsOneWidget);

    final controller = DraggableScrollableController();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ExplorationDetailSheet(
              destination: borobudur,
              isAtLocation: true,
              sheetController: controller,
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('✓ Misi Tuntas (+1.200 XP)'), findsWidgets);
    expect(find.text('Ulangi Misi'), findsWidgets);
  });

  test('T161: DB-ready serialization toJson and fromJson round-trip across domain models', () {
    const geo = ExplorationGeoPoint(latitude: -7.607874, longitude: 110.203751);
    final geoJson = geo.toJson();
    final geoParsed = ExplorationGeoPoint.fromJson(geoJson);
    expect(geoParsed.latitude, equals(geo.latitude));
    expect(geoParsed.longitude, equals(geo.longitude));

    final record = ExplorationCheckInRecord(
      id: 'chk-1',
      destinationId: 'dest-1',
      destinationName: 'Candi Borobudur',
      checkedInAt: DateTime.parse('2026-10-15T00:00:00Z'),
      xpEarned: 150,
      latitude: -7.607874,
      longitude: 110.203751,
    );
    final recordJson = record.toJson();
    final recordParsed = ExplorationCheckInRecord.fromJson(recordJson);
    expect(recordParsed.id, equals(record.id));
    expect(recordParsed.xpEarned, equals(record.xpEarned));

    final repo = const ExplorationRepositoryImpl();
    final dest = repo.getAllDestinations().first;
    final destJson = dest.toJson();
    final destParsed = ExplorationDestination.fromJson(destJson);
    expect(destParsed.id, equals(dest.id));
    expect(destParsed.name, equals(dest.name));

    final mission = dest.mission!;
    final missionJson = mission.toJson();
    final missionParsed = ExplorationMission.fromJson(missionJson);
    expect(missionParsed.id, equals(mission.id));
    expect(missionParsed.title, equals(mission.title));

    final waypoints = repo.getMissionWaypoints('m-borobudur');
    expect(waypoints.length, equals(5));

    final wp = waypoints.first;
    final wpJson = wp.toJson();
    final wpParsed = ExplorationWaypointTask.fromJson(wpJson);
    expect(wpParsed.id, equals(wp.id));
    expect(wpParsed.title, equals(wp.title));
    expect(wpParsed.missionId, equals('mgl-borobudur-challenge'));
  });

  testWidgets(
      'T162: 360x640 narrow mobile screen renders without RenderFlex overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    final borobudur =
        const ExplorationRepositoryImpl().getAllDestinations().first;
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .arriveAtCurrentWaypoint();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final err = tester.takeException();
    if (err is FlutterError) {
      fail(err.toStringDeep());
    }

    final wp = container.read(explorationActiveMissionViewModelProvider).currentWaypoint;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationWaypointVerificationView(waypoint: wp),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (int i = 0; i < 5; i++) {
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      if (i < 4) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .advanceToNextWaypoint();
      }
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMissionCompletedView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'T163: Bottom sheet Misi Berjalan dapat diciutkan/ditutup via gestur drag ke bawah atau tap peta, dan reopened via pil melayang',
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
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(
          borobudur,
          playMode: ExplorationMissionPlayMode.challenge,
        );
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .skipPreparingRoute();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('active-mission-draggable-sheet')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('active-mission-drag-handle')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('collapse-mission-sheet-button')),
      findsNothing,
    );

    await tester.timedDrag(
      find.byKey(const ValueKey('active-mission-draggable-sheet')),
      const Offset(0, 450),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('active-mission-draggable-sheet')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reopen-mission-sheet-pill')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Lihat Waypoint #1: Gerbang Utama'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reopen-mission-sheet-pill')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('active-mission-draggable-sheet')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reopen-mission-sheet-pill')),
      findsNothing,
    );

    await tester.tapAt(const Offset(50, 250));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('reopen-mission-sheet-pill')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T164: Kanvas peta Misi Berjalan menggunakan FlutterMap dengan tile layer dan 5 marker waypoint di koordinat Borobudur',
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
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(
          borobudur,
          playMode: ExplorationMissionPlayMode.challenge,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationActiveMissionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final flutterMapFinder = find.byType(FlutterMap);
    expect(flutterMapFinder, findsOneWidget);

    for (int i = 1; i <= 5; i++) {
      expect(
        find.byKey(ValueKey('mission-schematic-waypoint-marker-$i')),
        findsOneWidget,
      );
    }

    final polylineFinder = find.byType(PolylineLayer);
    expect(polylineFinder, findsOneWidget);

    expect(
      find.byKey(const ValueKey('schematic-my-location-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('schematic-layers-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('active-mission-waypoint-list-button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'T165: Kapsul radius check-in 100 m dan kapsul jarak pada pin destinasi ter-anchor pixel-based dalam satu marker terpadu',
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

    expect(
      find.byKey(const ValueKey('navigation-distance-pill')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('navigation-radius-capsule')),
      findsOneWidget,
    );
    expect(find.text('Radius check-in 100 m'), findsOneWidget);

    final distancePillCenter =
        tester.getCenter(find.byKey(const ValueKey('navigation-distance-pill')));
    final radiusCapsuleCenter =
        tester.getCenter(find.byKey(const ValueKey('navigation-radius-capsule')));

    expect(distancePillCenter.dx, equals(radiusCapsuleCenter.dx));
    expect(distancePillCenter.dy, greaterThan(radiusCapsuleCenter.dy));
  });

  testWidgets(
      'T166: Transisi activeArrivedDestinationId saat tiba di destinasi lain mengatur HomeVariation.main dan menyembunyikan banner tiba Borobudur',
      (WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final viewModel = container.read(explorationViewModelProvider.notifier);
    final borobudur = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-borobudur');

    viewModel.markArrivedAtDestination('candi-pawon');
    expect(
      container.read(explorationViewModelProvider).activeArrivedDestinationId,
      equals('candi-pawon'),
    );
    expect(
      container.read(homeViewModelProvider).variation,
      equals(HomeVariation.main),
    );

    viewModel.selectDestination(borobudur);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ExplorationMainView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsNothing);
    expect(find.text('Mulai Rute'), findsWidgets);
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

class _TestActiveMissionLauncher implements ExplorationActiveMissionLauncher {
  bool called = false;
  ExplorationDestination? destination;
  ExplorationMissionPlayMode? playMode;

  @override
  void launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  }) {
    called = true;
    this.destination = destination;
    this.playMode = playMode;
  }
}
