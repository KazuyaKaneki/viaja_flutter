import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

import 'exploration_test_harness.dart';

import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

import '../../../helpers/fake_check_in_gateway.dart';

void main() {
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
        createExplorationTestWidget(
          child: ExplorationMainView(sheetController: controller),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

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
        createExplorationTestWidget(
          child: ExplorationMainView(sheetController: controller),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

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
        createExplorationTestWidget(
          child: ExplorationMainView(sheetController: controller),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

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
        createExplorationTestWidget(
          child: ExplorationMainView(sheetController: controller),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
            .ancestor(of: attributionFinder, matching: find.byType(Positioned))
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
    },
  );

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
    },
  );

  testWidgets(
    'T73: Selecting destination opens ExplorationDetailSheet in compact snap with G4 contents and hides MainNavigationScaffold navbar',
    (WidgetTester tester) async {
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
      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(container.read(isDetailSheetOpenProvider), isFalse);

      final navOpacityBefore = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity).last,
      );
      expect(navOpacityBefore.opacity, equals(1.0));

      await openExplorationListSheet(tester);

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
      expect(find.text(' · Tutup 17.00'), findsOneWidget);
      expect(find.text('Jalan kaki ±5 mnt'), findsOneWidget);
      expect(find.byType(ExplorationMissionCard), findsOneWidget);

      // The compact sheet leads with a full-width banner, not a thumbnail.
      final banner = find.byKey(const ValueKey('detail-sheet-compact-banner'));
      expect(banner, findsOneWidget);
      expect(tester.getSize(banner).height, lessThanOrEqualTo(120));
      expect(tester.getSize(banner).width, greaterThan(300));

      final navOpacityAfter = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity).last,
      );
      expect(navOpacityAfter.opacity, equals(0.0));
    },
  );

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
            home: ExplorationMainView(sheetController: listSheetController),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);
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
    },
  );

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
    },
  );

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
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('detail-sheet-expand-link')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('detail-sheet-expand-link')));
      await tester.pumpAndSettle();

      expect(find.text('Cagar Budaya'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('detail-sheet-share-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('detail-sheet-favorite-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('detail-sheet-photos-badge')),
        findsOneWidget,
      );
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
    },
  );

  testWidgets(
    'T77: ExplorationDetailSheet mission lock states (locked vs at-location arrival) and destination without mission',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          currentTimeProvider.overrideWithValue(
            () => DateTime(2026, 10, 13, 10),
          ),
          checkInGatewayProvider.overrideWithValue(FakeCheckInGateway()),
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
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);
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

      expect(
        find.byKey(const ValueKey('checkin-success-sheet')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('checkin-success-later-button')),
      );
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
    },
  );
}
