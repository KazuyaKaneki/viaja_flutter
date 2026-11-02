import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

import '../../helpers/fake_location_service.dart';

const _gps = LatLng(-7.0527, 110.4354);

List<Override> _overrides(FakeLocationService service) => [
  locationServiceProvider.overrideWithValue(service),
  tileLayerBuilderProvider.overrideWithValue((_) => const SizedBox.shrink()),
];

FakeLocationService _withGps() => FakeLocationService(
  lastKnown: FakeLocationService.gpsFix(
    latitude: _gps.latitude,
    longitude: _gps.longitude,
  ),
);

FakeLocationService _withoutGps() =>
    FakeLocationService(access: LocationAccess.denied);

Future<void> _pump(
  WidgetTester tester, {
  required FakeLocationService service,
  LatLng? selected,
  LatLng? initialCenter,
  ValueChanged<LatLng>? onPicked,
  Widget? around,
}) async {
  final picker = ContributorLocationPicker(
    selected: selected,
    initialCenter: initialCenter,
    onPicked: onPicked ?? (_) {},
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(service),
      child: MaterialApp(
        home: Scaffold(body: around ?? Center(child: picker)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

LatLng _previewCenter(WidgetTester tester) =>
    tester.widget<FlutterMap>(find.byType(FlutterMap)).options.initialCenter;

void main() {
  group('ContributorLocationPicker preview', () {
    testWidgets('starts at the user GPS position when no point is chosen', (
      tester,
    ) async {
      await _pump(tester, service: _withGps());

      expect(_previewCenter(tester), _gps);
      expect(find.text('Ketuk untuk memilih titik di peta'), findsOneWidget);
      expect(find.byKey(const ValueKey('contributor-picker-marker')), findsNothing);
    });

    testWidgets('falls back to Semarang when there is no GPS', (tester) async {
      await _pump(tester, service: _withoutGps());

      expect(_previewCenter(tester), contributorMapFallbackCenter);
    });

    testWidgets('the form context beats GPS, the chosen point beats both', (
      tester,
    ) async {
      const destination = LatLng(-6.984, 110.4108);
      await _pump(
        tester,
        service: _withGps(),
        initialCenter: destination,
      );
      expect(_previewCenter(tester), destination);

      const point = LatLng(-6.9, 110.5);
      await _pump(
        tester,
        service: _withGps(),
        initialCenter: destination,
        selected: point,
      );
      expect(_previewCenter(tester), point);
    });

    testWidgets('a chosen point shows its marker and coordinates', (
      tester,
    ) async {
      await _pump(
        tester,
        service: _withGps(),
        selected: const LatLng(-6.98412, 110.41083),
      );

      expect(
        find.byKey(const ValueKey('contributor-picker-marker')),
        findsOneWidget,
      );
      expect(find.text('Titik: -6.98412, 110.41083'), findsOneWidget);
    });

    testWidgets('dragging the preview scrolls the page instead of the map', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        service: _withGps(),
        around: ListView(
          controller: controller,
          children: [
            const SizedBox(height: 300),
            ContributorLocationPicker(selected: null, onPicked: (_) {}),
            const SizedBox(height: 1500),
          ],
        ),
      );

      await tester.drag(find.byType(ContributorLocationPicker), const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(controller.offset, greaterThan(100));
    });
  });

  group('full-screen picker', () {
    Future<void> openPicker(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('contributor-picker-open')));
      await tester.pumpAndSettle();
    }

    testWidgets('opens from the preview with map controls', (tester) async {
      await _pump(tester, service: _withGps());
      await openPicker(tester);

      expect(
        find.byKey(const ValueKey('contributor-map-picker-map')),
        findsOneWidget,
      );
      for (final key in ['picker-my-location', 'picker-zoom-in', 'picker-zoom-out']) {
        expect(find.byKey(ValueKey(key)), findsOneWidget);
      }
      // The map starts at the GPS position.
      expect(_previewCenter(tester), _gps);
      final useButton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('picker-use-point')),
      );
      expect(useButton.onPressed, isNull);
    });

    testWidgets('a tap places the point and "Pakai titik ini" returns it', (
      tester,
    ) async {
      LatLng? picked;
      await _pump(
        tester,
        service: _withGps(),
        onPicked: (point) => picked = point,
      );
      await openPicker(tester);

      final map = find.byKey(const ValueKey('contributor-map-picker-map'));
      await tester.tapAt(tester.getCenter(map));
      // flutter_map waits out a possible double tap before reporting onTap.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('contributor-map-picker-marker')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('picker-use-point')));
      await tester.pumpAndSettle();

      expect(picked, isNotNull);
      expect(picked!.latitude, closeTo(_gps.latitude, 0.01));
      expect(picked!.longitude, closeTo(_gps.longitude, 0.01));
      // Back on the form, the preview now shows the chosen point.
      expect(find.byType(ContributorLocationPicker), findsOneWidget);
    });

    testWidgets('an already chosen point is shown and can be kept', (
      tester,
    ) async {
      LatLng? picked;
      const point = LatLng(-6.984, 110.4108);
      await _pump(
        tester,
        service: _withGps(),
        selected: point,
        onPicked: (value) => picked = value,
      );
      await openPicker(tester);

      expect(
        find.byKey(const ValueKey('contributor-map-picker-marker')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('picker-use-point')));
      await tester.pumpAndSettle();

      expect(picked, point);
    });

    testWidgets('"Lokasi saya" moves the map to the GPS position', (
      tester,
    ) async {
      LatLng? picked;
      const destination = LatLng(-6.9, 110.5);
      await _pump(
        tester,
        service: _withGps(),
        initialCenter: destination,
        onPicked: (value) => picked = value,
      );
      await openPicker(tester);

      await tester.tap(find.byKey(const ValueKey('picker-my-location')));
      await tester.pumpAndSettle();
      final map = find.byKey(const ValueKey('contributor-map-picker-map'));
      await tester.tapAt(tester.getCenter(map));
      // flutter_map waits out a possible double tap before reporting onTap.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-use-point')));
      await tester.pumpAndSettle();

      // The tap at the screen centre lands where the camera went: the GPS
      // position, not the destination the map started on.
      expect(picked!.latitude, closeTo(_gps.latitude, 0.01));
      expect(picked!.longitude, closeTo(_gps.longitude, 0.01));
    });

    testWidgets('zoom buttons keep the map usable', (tester) async {
      await _pump(tester, service: _withGps());
      await openPicker(tester);

      await tester.tap(find.byKey(const ValueKey('picker-zoom-in')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-zoom-out')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('contributor-map-picker-map')),
        findsOneWidget,
      );
    });
  });
}
