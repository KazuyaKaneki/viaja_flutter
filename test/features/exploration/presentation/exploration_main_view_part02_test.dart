import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_popup.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';

import 'exploration_test_harness.dart';

void main() {
  testWidgets(
    'T52: Sheet drags to full snap and its top edge stays at or below header bottom without overlapping header',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      await tester.timedDrag(
        find.text('Destinasi di sekitar'),
        const Offset(0, -600),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      final headerBottom = tester
          .getBottomLeft(find.byType(ExplorationHeaderWidget))
          .dy;
      final sheetSurface = find.descendant(
        of: find.byType(ExplorationBottomSheet),
        matching: find.byType(ClippedSheetSurface),
      );
      final sheetTop = tester.getTopLeft(sheetSurface).dy;

      expect(sheetTop, closeTo(headerBottom, 1.0));
      expect(sheetTop, greaterThanOrEqualTo(headerBottom - 0.5));
    },
  );

  testWidgets(
    'T53: All non-null assetPath entries in ExplorationRepositoryImpl load successfully via rootBundle.load',
    (WidgetTester tester) async {
      const repo = ExplorationRepositoryImpl();
      final destinations = repo.getAllDestinations();
      final withAssets = destinations
          .where((d) => d.assetPath != null && d.assetPath!.isNotEmpty)
          .toList();

      expect(withAssets, isNotEmpty);

      for (final destination in withAssets) {
        if (destination.assetPath!.startsWith('assets/')) {
          final byteData = await rootBundle.load(destination.assetPath!);
          expect(
            byteData.lengthInBytes,
            greaterThan(0),
            reason:
                'Asset ${destination.assetPath} for ${destination.id} must load',
          );
        } else {
          expect(destination.assetPath, startsWith('/storage/'));
        }
      }
    },
  );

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
          child: const MaterialApp(home: Scaffold(body: ExplorationMapView())),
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
    },
  );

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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

  testWidgets(
    'T56: Sub-filter chips (Favorit, Sudah Dikunjungi, Hidden Gems) render in Popular tab',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

      await tester.tap(find.text('Populer'));
      await tester.pumpAndSettle();

      expect(find.text('Favorit'), findsOneWidget);
      expect(find.text('Sudah Dikunjungi'), findsOneWidget);
      expect(find.text('Hidden Gems'), findsOneWidget);
    },
  );

  testWidgets(
    'T57: Default tileLayerBuilderProvider produces TileLayer with OpenStreetMap URL, maxZoom 18, and userAgentPackageName com.vivid.viaja',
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
        'flutter_map (com.vivid.viaja)',
      );
    },
  );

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
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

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
                ExplorationSheetCardNear(destination: withPhoto, onTap: () {}),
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
    },
  );

  testWidgets(
    'T62: My Location button preserves current zoom (set zoom 13.0, tap button, zoom stays 13.0 and center is simulatedUserLocation)',
    (WidgetTester tester) async {
      final mapController = MapController();

      await tester.pumpWidget(
        createExplorationTestWidget(
          child: ExplorationMainView(mapController: mapController),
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
    },
  );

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
              body: ExplorationMainView(mapController: mapController),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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

      final headerBottom = tester
          .getBottomLeft(find.byType(ExplorationHeaderWidget))
          .dy;
      final detailSheetScrollView = find
          .descendant(
            of: find.byType(ExplorationDetailSheet),
            matching: find.byType(SingleChildScrollView),
          )
          .first;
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
    },
  );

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
              body: ExplorationMainView(mapController: mapController),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

  testWidgets(
    'T65: OSM attribution remains visible (follows sheet top edge and does not cross header bottom) at ciut, setengah, and penuh snaps',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExplorationTestWidget(child: const ExplorationMainView()),
      );
      await tester.pumpAndSettle();

      await openExplorationListSheet(tester);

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
    },
  );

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
    },
  );
}
