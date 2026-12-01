import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_empty_filter_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_disabled_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

import 'exploration_test_harness.dart';

void main() {
  testWidgets(
    'T101: States G3a and G3b render in List Mode when GPS is disabled or destinations empty',
    (tester) async {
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
      container
          .read(homeViewModelProvider.notifier)
          .setVariation(HomeVariation.missingPermission);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationListView), findsOneWidget);
      expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
      expect(find.text('Lokasi Dinonaktifkan'), findsOneWidget);

      container.read(homeViewModelProvider.notifier).enableGps();
      container
          .read(explorationViewModelProvider.notifier)
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.bahari},
            ),
          );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
      expect(find.text('Tidak ada destinasi untuk filter ini'), findsOneWidget);
    },
  );

  testWidgets(
    'T102: Calling enableGps from G3a button switches Home variation to main and restores map without resetting UI state',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );

      container
          .read(homeViewModelProvider.notifier)
          .setVariation(HomeVariation.missingPermission);
      container
          .read(explorationViewModelProvider.notifier)
          .setTab(ExplorationTab.popular);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
      expect(
        container.read(homeViewModelProvider).variation,
        equals(HomeVariation.missingPermission),
      );

      await tester.tap(
        find.byKey(const ValueKey('gps-disabled-enable-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(homeViewModelProvider).variation,
        equals(HomeVariation.main),
      );
      expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
      expect(container.read(explorationViewModelProvider).isGpsEnabled, isTrue);
      expect(
        container.read(explorationViewModelProvider).tab,
        equals(ExplorationTab.popular),
      );
      expect(find.byType(ExplorationGpsDisabledCard), findsNothing);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    },
  );

  testWidgets(
    'T103: States G3a and G3b do not obscure header and allow touches outside modal card without absorption',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );

      container
          .read(homeViewModelProvider.notifier)
          .setVariation(HomeVariation.missingPermission);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Magelang, Jawa Tengah'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exploration-region-dropdown')),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exploration-region-dropdown')),
        findsNothing,
      );

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationFilterModal), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-modal-close-button')));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationFilterModal), findsNothing);
    },
  );

  testWidgets(
    'T104: States G3a and G3b render on narrow 360x640 screen without overflow',
    (tester) async {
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

      container
          .read(homeViewModelProvider.notifier)
          .setVariation(HomeVariation.missingPermission);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);

      container.read(homeViewModelProvider.notifier).enableGps();
      container
          .read(explorationViewModelProvider.notifier)
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.bahari},
            ),
          );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
    },
  );

  testWidgets(
    'T105: Toggling filter tab between Terdekat and Populer preserves exact map zoom level and camera center',
    (tester) async {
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
            home: ExplorationMainView(mapController: mapController),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final zoomBefore = mapController.camera.zoom;
      final centerBefore = mapController.camera.center;

      await openExplorationListSheet(tester);

      await tester.tap(find.text('Populer'));
      await tester.pumpAndSettle();

      expect(mapController.camera.zoom, equals(zoomBefore));
      expect(
        mapController.camera.center.latitude,
        closeTo(centerBefore.latitude, 0.0001),
      );
      expect(
        mapController.camera.center.longitude,
        closeTo(centerBefore.longitude, 0.0001),
      );

      await tester.tap(find.text('Terdekat'));
      await tester.pumpAndSettle();

      expect(mapController.camera.zoom, equals(zoomBefore));
      expect(
        mapController.camera.center.latitude,
        closeTo(centerBefore.latitude, 0.0001),
      );
      expect(
        mapController.camera.center.longitude,
        closeTo(centerBefore.longitude, 0.0001),
      );
    },
  );

  testWidgets(
    'T106: Single-tap on map marker displays ExplorationPinPopup without opening detail sheet; double-tap on marker or tapping popup label opens detail sheet',
    (tester) async {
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
          child: const MaterialApp(home: ExplorationMainView()),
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
    },
  );

  testWidgets(
    'T107: Tapping map pin while detail sheet is open updates destination and keeps sheet open, tapping empty map area closes sheet and popup, but tapping marker does not close sheet',
    (tester) async {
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
          child: const MaterialApp(home: ExplorationMainView()),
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
            w is ExplorationCategoryMarker && w.destination.id == 'candi-pawon',
      );

      await tester.tap(borobudurPin);
      await tester.pumpAndSettle();
      await tester.tap(borobudurPin);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('detail-sheet-candi-borobudur')),
        findsOneWidget,
      );

      await tester.tap(pawonPin);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('detail-sheet-candi-pawon')),
        findsOneWidget,
      );
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);

      await tester.tapAt(const Offset(50, 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(find.byType(ExplorationPinPopup), findsNothing);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    },
  );

  testWidgets(
    'T108: Sub-filter empty result displays single-line text without modal card in bottom sheet and list view; GPS disabled takes priority over empty results',
    (tester) async {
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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

  testWidgets(
    'T109: ExplorationDetailSheet hero favorite button renders favorite_border_rounded when not favorited and favorite_rounded when favorited',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ExplorationDetailSheet(
                    destination: borobudur,
                    isAtLocation: false,
                    sheetController: sheetController,
                    initialExpanded: true,
                    onClose: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-favorite-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    },
  );

  testWidgets(
    'T110: Sub-filter chips render in List Mode (ExplorationListView) and filtering updates displayed cards',
    (tester) async {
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
          child: const MaterialApp(home: ExplorationMainView()),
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
    },
  );

  testWidgets(
    'T111: Both Near and Popular sheet cards render distance text and open or closed status indicator',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          currentTimeProvider.overrideWithValue(
            () => DateTime(2026, 10, 13, 10),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      expect(find.byType(ExplorationSheetCardNear), findsWidgets);
      expect(find.text('350 m'), findsWidgets);
      expect(find.text('Buka'), findsWidgets);

      await tester.tap(find.text('Populer'));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationSheetCardPopular), findsWidgets);
      expect(find.text('350 m'), findsWidgets);
      expect(find.text('Buka'), findsWidgets);
    },
  );

  testWidgets(
    'T112: Closed destination renders grayscale filter on thumbnail in sheet cards and list card',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          currentTimeProvider.overrideWithValue(
            () => DateTime(2026, 10, 13, 10),
          ),
        ],
      );
      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;
      final svargabumi = destinations.firstWhere(
        (d) => d.id == 'svargabumi-borobudur',
      );
      final borobudur = destinations.firstWhere(
        (d) => d.id == 'candi-borobudur',
      );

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
    },
  );

  testWidgets(
    'T113: ExplorationNearDestinationsPill renders on map above navbar with destination count when list sheet is closed',
    (tester) async {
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

      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
      expect(find.text('Lihat Destinasi terdekat'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.byType(ExplorationBottomSheet), findsNothing);
    },
  );

  testWidgets(
    'T114: Tapping ExplorationNearDestinationsPill opens ExplorationBottomSheet and hides MainNavigationScaffold navbar; closing sheet restores navbar and pill',
    (tester) async {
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
          child: const MaterialApp(home: MainNavigationScaffold()),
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
    },
  );

  testWidgets(
    'T115: In List Mode, tapping Lihat Detail opens DestinationDetailView and popping returns cleanly without rendering ExplorationDetailSheet',
    (tester) async {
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
          child: const MaterialApp(home: ExplorationMainView()),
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

      expect(find.byType(DestinationDetailView), findsOneWidget);
      expect(find.byType(ExplorationDetailSheet), findsNothing);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pumpAndSettle();

      expect(find.byType(DestinationDetailView), findsNothing);
      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(find.byType(ExplorationBottomSheet), findsNothing);
      expect(find.byType(ExplorationListView), findsOneWidget);
      expect(
        container.read(explorationViewModelProvider).selectedDestination,
        isNull,
      );
    },
  );
}
