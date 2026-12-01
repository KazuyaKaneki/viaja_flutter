import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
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
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_controls.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_empty_filter_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_disabled_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

void main() {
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
          child: const MaterialApp(home: ExplorationMainView()),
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
    },
  );

  testWidgets(
    'T89: ExplorationListCard displays distance overlay, rating, category, and toggles favorite',
    (WidgetTester tester) async {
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

      expect(find.text('350 m'), findsOneWidget);
      expect(find.text('350 m dari lokasimu'), findsNothing);
      expect(find.text('4,9 (1,2k)'), findsOneWidget);
      expect(find.text('Wisata Budaya'), findsWidgets);
      expect(find.text('+350 XP'), findsWidgets);
      expect(find.text('Buka'), findsWidgets);
      expect(
        find.byKey(const ValueKey('list-card-hours-candi-borobudur')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('list-card-price-candi-borobudur')),
        findsOneWidget,
      );

      expect(
        container
            .read(explorationFavoritesProvider)
            .contains('candi-borobudur'),
        isFalse,
      );

      final favBtn = find.byKey(
        const ValueKey('list-card-favorite-button-candi-borobudur'),
      );
      await tester.tap(favBtn);
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationFavoritesProvider)
            .contains('candi-borobudur'),
        isTrue,
      );
      expect(
        container.read(explorationViewModelProvider).viewMode,
        equals(ExplorationViewMode.list),
      );
    },
  );

  testWidgets(
    'T90: Lihat Detail button in List Mode opens full-screen DestinationDetailView and back returns to List Mode',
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
      expect(find.text('Tentang Destinasi'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pumpAndSettle();

      expect(find.byType(DestinationDetailView), findsNothing);
      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(find.byType(ExplorationListView), findsOneWidget);
      expect(
        container.read(explorationViewModelProvider).viewMode,
        equals(ExplorationViewMode.list),
      );
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationFilterModal), findsOneWidget);
      expect(find.text('Filter Destinasi'), findsOneWidget);
      expect(find.text('Terapkan Filter (8 Hasil)'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('exploration-category-selector')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Budaya & Candi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.text('1 Aktif'), findsOneWidget);
      expect(find.text('Terapkan Filter (5 Hasil)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-modal-reset-button')));
      await tester.pumpAndSettle();

      expect(find.text('1 Aktif'), findsNothing);
      expect(find.text('Terapkan Filter (8 Hasil)'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('exploration-category-selector')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Budaya & Candi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('filter-modal-apply-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationFilterModal), findsNothing);
      expect(
        container
            .read(explorationViewModelProvider)
            .filters
            .selectedCategoryNames
            .contains('Budaya & Candi'),
        isTrue,
      );
      expect(find.text('Budaya & Candi  ✕'), findsOneWidget);

      await tester.tap(find.text('Budaya & Candi  ✕'));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationViewModelProvider)
            .filters
            .selectedCategoryNames,
        isEmpty,
      );
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ExplorationListView), findsOneWidget);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ExplorationFilterModal), findsOneWidget);
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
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
      final controlsRender = tester.getRect(
        find.byType(ExplorationMapControls),
      );

      expect(
        popupRender.right <= controlsRender.left ||
            popupRender.left >= controlsRender.right,
        isTrue,
      );
    },
  );

  testWidgets(
    'T94: Dragging down gently from G5 expanded snap settles at compact snap before closing',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      var visible = true;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => Stack(
                  children: [
                    if (visible)
                      ExplorationDetailSheet(
                        destination: borobudur,
                        isAtLocation: false,
                        headerHeight: 130,
                        sheetController: sheetController,
                        onClose: () => setState(() => visible = false),
                      ),
                  ],
                ),
              ),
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
        const Offset(0, 48),
        const Duration(milliseconds: 400),
      );
      await tester.pumpAndSettle();

      expect(visible, isTrue);
      expect(sheetController.size, closeTo(0.75, 0.08));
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

      expect(visible, isFalse);
      expect(find.byType(ExplorationDetailSheet), findsNothing);
    },
  );

  testWidgets(
    'T95: Tapping card body in List Mode does nothing (does not select destination)',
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

      expect(find.byType(ExplorationListView), findsOneWidget);
      expect(
        container.read(explorationViewModelProvider).selectedDestination,
        isNull,
      );

      await tester.tap(find.text('Candi Borobudur').first);
      await tester.pumpAndSettle();

      expect(
        container.read(explorationViewModelProvider).selectedDestination,
        isNull,
      );
      expect(
        container.read(explorationViewModelProvider).viewMode,
        equals(ExplorationViewMode.list),
      );
      expect(find.byType(ExplorationDetailSheet), findsNothing);
    },
  );

  testWidgets(
    'T96: Tapping Lihat Detail button in List Mode opens DestinationDetailView without MapController error',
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
      final detail = tester.widget<DestinationDetailView>(
        find.byType(DestinationDetailView),
      );
      expect(detail.destinationId, equals('candi-borobudur'));
    },
  );

  testWidgets(
    'T97: High velocity downward flick from G5 drag handle settles at compact snap first before closing on second drag',
    (tester) async {
      tester.view.physicalSize = const Size(390, 800);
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

      var visible = true;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => Stack(
                  children: [
                    if (visible)
                      ExplorationDetailSheet(
                        destination: borobudur,
                        isAtLocation: false,
                        headerHeight: 130,
                        sheetController: sheetController,
                        onClose: () => setState(() => visible = false),
                      ),
                  ],
                ),
              ),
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
      expect(visible, isTrue);
      expect(sheetController.size, closeTo(0.75, 0.08));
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

      expect(visible, isFalse);
      expect(find.byType(ExplorationDetailSheet), findsNothing);
    },
  );

  testWidgets(
    'T98: State G3a renders on map when isGpsEnabled is false along with chips and actions',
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

      expect(
        find.byKey(const ValueKey('exploration-gps-disabled-chip')),
        findsOneWidget,
      );
      expect(find.text('GPS mati · Menggunakan area default'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('exploration-radius-chip')),
        findsOneWidget,
      );
      expect(find.text('Jarak: Bebas'), findsOneWidget);
      expect(find.byType(ExplorationGpsDisabledCard), findsOneWidget);
      expect(find.text('Lokasi Dinonaktifkan'), findsOneWidget);
      expect(find.textContaining('+150 XP'), findsWidgets);
      expect(
        find.byKey(const ValueKey('gps-disabled-enable-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('gps-disabled-settings-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('recommendation-borobudur-pill')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('gps-disabled-bottom-pill')),
        findsOneWidget,
      );
      expect(find.byType(ExplorationBottomSheet), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('gps-disabled-settings-button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('gps-disabled-settings-button')),
      );
      await tester.pump();
      expect(
        find.text('Buka pengaturan perangkat untuk mengaktifkan izin lokasi.'),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('recommendation-borobudur-pill')),
      );
      await tester.tap(
        find.byKey(const ValueKey('recommendation-borobudur-pill')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);
      expect(
        container.read(explorationViewModelProvider).selectedDestination?.id,
        equals('candi-borobudur'),
      );
    },
  );

  testWidgets(
    'T99: State G3b renders for empty filter results (Bahari and Kuliner) with Reset button',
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
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.bahari},
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationEmptyFilterCard), findsOneWidget);
      expect(find.text('Tidak ada destinasi untuk filter ini'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('empty-filter-reset-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('empty-filter-expand-radius-button')),
        findsNothing,
      );
      expect(find.textContaining('+150 XP'), findsWidgets);
      expect(
        find.byKey(const ValueKey('empty-filter-recommendation-pill')),
        findsOneWidget,
      );
      expect(find.byType(ExplorationBottomSheet), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('empty-filter-reset-button')),
      );
      await tester.tap(find.byKey(const ValueKey('empty-filter-reset-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationEmptyFilterCard), findsNothing);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
      expect(
        container.read(explorationViewModelProvider).destinations.length,
        equals(8),
      );
    },
  );

  testWidgets(
    'T100: Perluas Radius button in G3b updates radius to 20 km and is hidden at 20 km',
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
          .applyFilters(
            const ExplorationFilters(
              selectedCategories: {ExplorationCategory.kuliner},
              maxRadiusKm: 10.0,
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('empty-filter-expand-radius-button')),
        findsOneWidget,
      );
      expect(find.text('Perluas Radius (+10 km)'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('empty-filter-expand-radius-button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('empty-filter-expand-radius-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(explorationViewModelProvider).filters.maxRadiusKm,
        equals(20.0),
      );
      expect(
        find.byKey(const ValueKey('empty-filter-expand-radius-button')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'B-008: filter modal dynamicCount matches live user location and daily mission banner reflects dailyMissionProvider',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
          dailyMissionProvider.overrideWith(
            () => _FixedDailyMissionVm(
              const DailyMissionState(
                missions: [
                  DailyMission(
                    id: 'dm-1',
                    title: 'Check-in Lawang Sewu',
                    subtitle: 'Lakukan check-in di destinasi Semarang.',
                    xpReward: 120,
                    type: DailyMissionType.stamp,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Position near Lawang Sewu in Semarang (2 catalog destinations within 10 km).
      container
          .read(userLocationProvider.notifier)
          .simulateAt(-6.9825, 110.4092);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: ExplorationFilterModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final expectedCount = container
          .read(explorationViewModelProvider)
          .destinations
          .length;
      expect(
        find.text('Terapkan Filter ($expectedCount Hasil)'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('filter-daily-mission-banner')),
        findsOneWidget,
      );
      expect(find.text('+120 XP'), findsOneWidget);
      expect(
        find.text('Lakukan check-in di destinasi Semarang.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'B-008: filter modal hides daily mission banner when all missions are completed',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
          dailyMissionProvider.overrideWith(
            () => _FixedDailyMissionVm(
              const DailyMissionState(
                missions: [
                  DailyMission(
                    id: 'dm-1',
                    title: 'Selesai',
                    subtitle: 'Sudah diklaim',
                    xpReward: 50,
                    isCompleted: true,
                    type: DailyMissionType.login,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: ExplorationFilterModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('filter-daily-mission-banner')),
        findsNothing,
      );
      expect(find.text('Misi Harian Tersedia!'), findsNothing);
    },
  );
}

class _FixedDailyMissionVm extends DailyMissionViewModel {
  final DailyMissionState _fixed;
  _FixedDailyMissionVm(this._fixed);

  @override
  DailyMissionState build() => _fixed;
}
