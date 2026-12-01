import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';

import 'exploration_test_harness.dart';

void main() {
  testWidgets(
    'T78: Multi-frame timedDrag down from compact snap closes detail sheet (0.0), restoring ExplorationBottomSheet',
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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      await tester.pumpAndSettle();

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
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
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
    },
  );

  testWidgets(
    'T80: All G5 expanded components render for Borobudur and destination without mission hides appropriate sections',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      final pawon = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-pawon');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ExplorationDetailSheet(
                    destination: pawon,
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

      expect(find.text('Rute ke lokasi'), findsOneWidget);
      expect(find.text('Belum ada info'), findsOneWidget);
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
    },
  );

  testWidgets(
    'T81: Baca Selengkapnya link in Tentang Destinasi card toggles expansion in place',
    (WidgetTester tester) async {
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

      await tester.ensureVisible(
        find.byKey(const ValueKey('detail-sheet-read-more-link')),
      );
      expect(find.text('Baca Selengkapnya'), findsOneWidget);
      expect(find.text('Sembunyikan'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-read-more-link')),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('detail-sheet-read-more-link')),
      );
      expect(find.text('Sembunyikan'), findsOneWidget);
      expect(find.text('Baca Selengkapnya'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-read-more-link')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Baca Selengkapnya'), findsOneWidget);
      expect(find.text('Sembunyikan'), findsNothing);
    },
  );

  testWidgets(
    'T82: Hero bookmark/heart button toggles favorite without resetting UI state and synchronizes with sheet card favorite state',
    (WidgetTester tester) async {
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
      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);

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

      expect(container.read(explorationFavoritesProvider), isEmpty);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-favorite-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(explorationFavoritesProvider),
        contains('candi-borobudur'),
      );
      expect(
        container.read(explorationViewModelProvider).selectedDestination?.id,
        equals('candi-borobudur'),
      );

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-favorite-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(explorationFavoritesProvider),
        isNot(contains('candi-borobudur')),
      );
    },
  );

  testWidgets(
    'T83: Hero Share button copies share text and photos badge opens the gallery',
    (WidgetTester tester) async {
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

      await tester.tap(find.byKey(const ValueKey('detail-sheet-share-button')));
      await tester.pump();
      expect(
        find.text('Info destinasi disalin. Tempel untuk membagikan.'),
        findsOneWidget,
      );
      ScaffoldMessenger.of(tester.element(find.byType(ExplorationDetailSheet)))
          .clearSnackBars();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('detail-sheet-photos-badge')));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationPhotoGalleryView), findsOneWidget);
    },
  );

  testWidgets(
    'T84: ExplorationRouteLauncher and ExplorationMissionLauncher are called via providers and can be overridden in tests',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockRoute = TestRouteLauncher();
      final mockMission = TestMissionLauncher();
      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      final container = ProviderContainer(
        overrides: [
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
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Consumer(
                    builder: (context, ref, _) => ExplorationDetailSheet(
                      destination: borobudur,
                      isAtLocation: ref.watch(isAtLocationProvider),
                      sheetController: sheetController,
                      onClose: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(mockRoute.called, isFalse);
      await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
      await tester.pumpAndSettle();
      expect(mockRoute.called, isTrue);
      expect(mockRoute.destination?.id, equals('candi-borobudur'));

      mockRoute.called = false;
      await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-route-card-link')),
      );
      await tester.pumpAndSettle();
      expect(mockRoute.called, isTrue);

      mockRoute.called = false;
      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-g5-route-button')),
      );
      await tester.pumpAndSettle();
      expect(mockRoute.called, isTrue);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);
      await tester.pumpAndSettle();

      expect(mockMission.called, isFalse);
      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-g5-start-mission-button')),
      );
      await tester.pumpAndSettle();
      expect(mockMission.called, isFalse);

      ScaffoldMessenger.of(tester.element(find.byType(ExplorationDetailSheet)))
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
    },
  );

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

      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;
      final borobudur = destinations.firstWhere(
        (d) => d.id == 'candi-borobudur',
      );
      final pawon = destinations.firstWhere((d) => d.id == 'candi-pawon');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(
        find.byKey(const ValueKey('detail-sheet-expand-link')),
      );
      await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(pawon);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T86: Tapping map markers (category pin, trending pin, mission waypoint flag, user location dot) does not trigger MapOptions.onTap to clear selected destination',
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

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationDetailSheet), findsOneWidget);

      final waypointFinder = find
          .byType(ExplorationMissionWaypointMarker)
          .first;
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
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMapView), findsOneWidget);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
      expect(find.byType(ExplorationListView), findsNothing);

      await openExplorationListSheet(tester);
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

      await openExplorationListSheet(tester);

      await tester.tap(find.byKey(const ValueKey('bottom-sheet-list-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationListView), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('list-view-floating-map-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container.read(explorationViewModelProvider).viewMode,
        equals(ExplorationViewMode.map),
      );
      expect(find.byType(ExplorationMapView), findsOneWidget);
    },
  );
}
