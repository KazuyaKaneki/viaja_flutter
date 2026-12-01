import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_near_destinations_pill.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_region_empty_card.dart';

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      tileLayerBuilderProvider.overrideWithValue(
        (context) => const SizedBox.shrink(),
      ),
    ],
  );
}

Future<void> _setPhoneViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpExploration(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) {
            final hideNavbar = ref.watch(isExplorationNavbarHiddenProvider);
            return Scaffold(
              extendBody: true,
              body: const ExplorationMainView(),
              bottomNavigationBar: IgnorePointer(
                ignoring: hideNavbar,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 250),
                  offset: hideNavbar ? const Offset(0, 1.5) : Offset.zero,
                  child: const SizedBox(height: 87),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _mouseClick(WidgetTester tester, Finder finder) async {
  final target = tester.getCenter(finder);
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  await gesture.moveTo(target);
  await gesture.down(target);
  await tester.pump(const Duration(milliseconds: 60));
  await gesture.up();
  await gesture.removePointer();
  await tester.pumpAndSettle();
}

Future<void> _openBorobudurFromList(WidgetTester tester) async {
  await _mouseClick(tester, find.byType(ExplorationNearDestinationsPill));
  await _mouseClick(
    tester,
    find
        .descendant(
          of: find.byType(ExplorationBottomSheet),
          matching: find.text('Candi Borobudur'),
        )
        .first,
  );
}

List<String> _mockClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<Object?, Object?>;
        copied.add(args['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

void main() {
  testWidgets(
    'Detail sheet opened from the list on a 375x812 phone: Mulai Rute pushes ExplorationNavigationView',
    (tester) async {
      await _setPhoneViewport(tester);
      final container = _createContainer();
      addTearDown(container.dispose);
      await _pumpExploration(tester, container);

      await _openBorobudurFromList(tester);

      expect(find.byType(ExplorationDetailSheet), findsOneWidget);
      expect(container.read(isExplorationNavbarHiddenProvider), isTrue);

      await _mouseClick(
        tester,
        find.byKey(const ValueKey('detail-sheet-route-button')),
      );

      expect(find.byType(ExplorationNavigationView), findsOneWidget);
      expect(find.text('Menuju Candi Borobudur'), findsOneWidget);
    },
  );

  testWidgets(
    'Detail sheet close button dismisses the sheet and restores the navbar',
    (tester) async {
      await _setPhoneViewport(tester);
      final container = _createContainer();
      addTearDown(container.dispose);
      await _pumpExploration(tester, container);

      await _openBorobudurFromList(tester);
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);

      await _mouseClick(
        tester,
        find.byKey(const ValueKey('detail-sheet-close-button')),
      );

      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(container.read(isDetailSheetOpenProvider), isFalse);
      expect(find.byType(ExplorationBottomSheet), findsOneWidget);

      await tester.tapAt(const Offset(40, 260));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(container.read(isExplorationNavbarHiddenProvider), isFalse);
      expect(find.byType(ExplorationNearDestinationsPill), findsOneWidget);
    },
  );

  testWidgets('Tapping the map above the detail sheet dismisses it', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    await _pumpExploration(tester, container);

    await _openBorobudurFromList(tester);
    final sheetTop = tester
        .getTopLeft(find.byKey(const ValueKey('detail-sheet-drag-handle')))
        .dy;

    await tester.tapAt(Offset(40, sheetTop - 40));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(container.read(isDetailSheetOpenProvider), isFalse);
  });

  testWidgets('Dragging the sheet handle down with a mouse closes the sheet', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    await _pumpExploration(tester, container);

    await _openBorobudurFromList(tester);
    final handle = find.byKey(const ValueKey('detail-sheet-drag-handle'));
    final gesture = await tester.startGesture(
      tester.getCenter(handle),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(ExplorationDetailSheet), findsNothing);
    expect(container.read(isDetailSheetOpenProvider), isFalse);
  });

  testWidgets('Focus request set before mount opens the destination detail', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    container
        .read(explorationFocusDestinationProvider.notifier)
        .focus('candi-borobudur');

    await _pumpExploration(tester, container);

    expect(find.byType(ExplorationDetailSheet), findsOneWidget);
    expect(
      container.read(explorationViewModelProvider).selectedDestination?.id,
      'candi-borobudur',
    );
    expect(container.read(explorationFocusDestinationProvider), isNull);
  });

  testWidgets(
    'Focus request while mounted opens the detail; unknown ids are cleared silently',
    (tester) async {
      await _setPhoneViewport(tester);
      final container = _createContainer();
      addTearDown(container.dispose);
      await _pumpExploration(tester, container);

      container
          .read(explorationFocusDestinationProvider.notifier)
          .focus('tidak-ada');
      await tester.pumpAndSettle();
      expect(container.read(explorationFocusDestinationProvider), isNull);
      expect(find.byType(ExplorationDetailSheet), findsNothing);

      container
          .read(explorationFocusDestinationProvider.notifier)
          .focus('candi-borobudur');
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);
      expect(container.read(explorationFocusDestinationProvider), isNull);
    },
  );

  testWidgets('Wilayah selector shows the destinations of the picked region', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    await _pumpExploration(tester, container);

    await tester.tap(find.byKey(const ValueKey('exploration-header-wilayah')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('exploration-region-dropdown')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('exploration-region-option-semarang')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('exploration-region-dropdown')),
      findsNothing,
    );
    expect(container.read(explorationSelectedRegionProvider).id, 'semarang');
    expect(find.text('Semarang, Jawa Tengah'), findsOneWidget);
    expect(find.byType(ExplorationRegionEmptyCard), findsNothing);
    final semarang = container.read(explorationViewModelProvider).destinations;
    expect(
      semarang.map((d) => d.id),
      containsAll([
        DestinationCatalog.lawangSewu.id,
        DestinationCatalog.kotaLamaSemarang.id,
      ]),
    );
    expect(
      semarang.map((d) => d.id),
      isNot(contains(DestinationCatalog.candiBorobudurId)),
    );
    // Distances stay measured from the user near Borobudur.
    expect(semarang.first.distanceMeters, greaterThan(30000));

    container
        .read(explorationPickedRegionProvider.notifier)
        .selectById('magelang');
    await tester.pumpAndSettle();
    expect(find.text('Magelang, Jawa Tengah'), findsOneWidget);
    expect(
      container
          .read(explorationViewModelProvider)
          .destinations
          .map((d) => d.id),
      contains(DestinationCatalog.candiBorobudurId),
    );
  });

  testWidgets('Layers button switches the map style to satellite tiles', (
    tester,
  ) async {
    await _setPhoneViewport(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    await _pumpExploration(tester, container);

    await tester.tap(find.byIcon(Icons.layers_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorationMapStyleSheet), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('map-style-option-satellite')));
    await tester.pumpAndSettle();

    expect(
      container.read(explorationMapStyleProvider),
      ExplorationMapStyle.satellite,
    );
    expect(find.text('© Esri World Imagery'), findsOneWidget);

    final plainContainer = ProviderContainer();
    addTearDown(plainContainer.dispose);
    plainContainer
        .read(explorationMapStyleProvider.notifier)
        .select(ExplorationMapStyle.satellite);
    late Widget built;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            built = plainContainer.read(tileLayerBuilderProvider)(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(built, isA<TileLayer>());
    expect((built as TileLayer).urlTemplate, explorationSatelliteTileUrl);
  });

  testWidgets(
    'Expanded detail sheet: bagikan copies share text and galeri opens the photo gallery',
    (tester) async {
      await _setPhoneViewport(tester);
      final copied = _mockClipboard(tester);
      final container = _createContainer();
      addTearDown(container.dispose);
      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);
      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == DestinationCatalog.candiBorobudurId);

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
      expect(copied, hasLength(1));
      expect(copied.single, contains('Candi Borobudur'));
      expect(copied.single, contains('di Viaja:'));
      expect(
        find.text('Info destinasi disalin. Tempel untuk membagikan.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('detail-sheet-photos-badge')));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationPhotoGalleryView), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('photo-gallery-close-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationPhotoGalleryView), findsNothing);
    },
  );

  testWidgets('Navigation view copies the Google Maps directions link', (
    tester,
  ) async {
    final copied = _mockClipboard(tester);
    final container = _createContainer();
    addTearDown(container.dispose);
    final borobudur = const ExplorationRepositoryImpl().getDestinationById(
      'candi-borobudur',
    )!;

    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationNavigationView(destination: borobudur),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = find.byKey(const ValueKey('navigation-google-maps-button'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();

    expect(copied, [
      'https://www.google.com/maps/dir/?api=1&destination=${borobudur.latitude},${borobudur.longitude}',
    ]);
    expect(find.text('Tautan Google Maps disalin'), findsOneWidget);
  });
}
