import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';

ProviderContainer _createContainer() {
  return ProviderContainer(
    overrides: [
      tileLayerBuilderProvider.overrideWithValue(
        (context) => const SizedBox.shrink(),
      ),
    ],
  );
}

Future<ProviderContainer> _pumpVerifiedMission(WidgetTester tester) async {
  final container = _createContainer();
  addTearDown(container.dispose);

  final borobudur = container
      .read(explorationViewModelProvider)
      .destinations
      .firstWhere((d) => d.id == 'candi-borobudur');
  final notifier = container.read(
    explorationActiveMissionViewModelProvider.notifier,
  );
  notifier.startMission(borobudur);
  notifier.skipPreparingRoute();
  notifier.arriveAtCurrentWaypoint();
  notifier.markCurrentWaypointVerified();

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ExplorationActiveMissionView()),
    ),
  );
  await tester.pumpAndSettle();

  expect(
    container.read(explorationActiveMissionViewModelProvider).stage,
    ExplorationActiveMissionStage.waypointVerified,
  );
  return container;
}

double _handleTop(WidgetTester tester) {
  return tester
      .getTopLeft(find.byKey(const ValueKey('active-mission-drag-handle')))
      .dy;
}

double _sheetHeight(WidgetTester tester) {
  return tester
      .getSize(find.byKey(const ValueKey('active-mission-draggable-sheet')))
      .height;
}

Future<void> _dragHandle(
  WidgetTester tester,
  double dy, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final start = tester.getCenter(
    find.byKey(const ValueKey('active-mission-drag-handle')),
  );
  final gesture = await tester.startGesture(start, kind: kind);
  const steps = 20;
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(0, dy / steps));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  group('Waypoint terverifikasi sheet handle drag', () {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets(
        'drag handle collapses and expands the sheet (${kind.name})',
        (tester) async {
          await _pumpVerifiedMission(tester);
          final height = _sheetHeight(tester);

          final expandedTop = _handleTop(tester);
          expect(find.text('Terverifikasi (+150 XP)'), findsNothing);

          await _dragHandle(tester, height * 0.52, kind: kind);

          expect(find.text('WP #1 · Gerbang Utama'), findsOneWidget);
          expect(find.text('Terverifikasi (+150 XP)'), findsOneWidget);
          final minimizedTop = _handleTop(tester);
          expect(minimizedTop, greaterThan(expandedTop + height * 0.4));
          expect(
            find.byKey(const ValueKey('active-mission-draggable-sheet')),
            findsOneWidget,
          );

          await _dragHandle(tester, -height * 0.5, kind: kind);

          expect(find.text('Terverifikasi (+150 XP)'), findsNothing);
          final reExpandedTop = _handleTop(tester);
          expect(reExpandedTop, lessThan(minimizedTop - height * 0.3));
        },
      );
    }

    testWidgets('chevron row tap still expands the minimized sheet', (
      tester,
    ) async {
      await _pumpVerifiedMission(tester);
      final height = _sheetHeight(tester);
      await _dragHandle(tester, height * 0.52);
      expect(find.text('Terverifikasi (+150 XP)'), findsOneWidget);
      final minimizedTop = _handleTop(tester);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await tester.pumpAndSettle();

      expect(find.text('Terverifikasi (+150 XP)'), findsNothing);
      expect(_handleTop(tester), lessThan(minimizedTop - height * 0.3));
    });
  });

  group('ExplorationSheetDragRegion.resolveSnapTarget', () {
    const sizes = [0.0, 0.16, 0.50, 0.72, 0.92];

    test('snaps to nearest size below start when dragged down', () {
      expect(
        ExplorationSheetDragRegion.resolveSnapTarget(
          snapSizes: sizes,
          startSize: 0.72,
          currentSize: 0.2,
        ),
        0.16,
      );
    });

    test('snaps to nearest size above start when dragged up', () {
      expect(
        ExplorationSheetDragRegion.resolveSnapTarget(
          snapSizes: sizes,
          startSize: 0.16,
          currentSize: 0.66,
        ),
        0.72,
      );
    });

    test('fling picks the next size in the fling direction', () {
      expect(
        ExplorationSheetDragRegion.resolveSnapTarget(
          snapSizes: sizes,
          startSize: 0.16,
          currentSize: 0.2,
          velocity: -1500,
        ),
        0.50,
      );
      expect(
        ExplorationSheetDragRegion.resolveSnapTarget(
          snapSizes: sizes,
          startSize: 0.72,
          currentSize: 0.7,
          velocity: 1500,
        ),
        0.50,
      );
    });

    test('small movement returns to nearest size', () {
      expect(
        ExplorationSheetDragRegion.resolveSnapTarget(
          snapSizes: sizes,
          startSize: 0.50,
          currentSize: 0.51,
        ),
        0.50,
      );
    });
  });

  group('Check-in radius circle', () {
    test('circle is a 100 m CircleMarker in real-world meters', () {
      const center = LatLng(-7.607874, 110.203751);
      final circle = ExplorationCheckInRadius.circle(center);
      expect(circle, isA<CircleMarker>());
      expect(circle.radius, 100);
      expect(circle.useRadiusInMeter, isTrue);
      expect(circle.point, center);
    });

    test('top edge is 100 m north of the center', () {
      const center = LatLng(-7.607874, 110.203751);
      final edge = ExplorationCheckInRadius.topEdge(center);
      final meters = const Distance(roundResult: false)(center, edge);
      expect(meters, closeTo(100, 0.5));
      expect(edge.latitude, greaterThan(center.latitude));
    });

    testWidgets(
      'navigation map draws the radius with CircleLayer and hides the label when zoomed out',
      (tester) async {
        final container = _createContainer();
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

        final layer = tester.widget<CircleLayer>(find.byType(CircleLayer));
        expect(layer.circles, hasLength(1));
        final circle = layer.circles.single;
        expect(circle.radius, 100);
        expect(circle.useRadiusInMeter, isTrue);
        expect(circle.point, LatLng(borobudur.latitude, borobudur.longitude));
        expect(find.text('Radius check-in 100 m'), findsOneWidget);

        final controller = MapController.of(
          tester.element(find.byType(CircleLayer)),
        );
        controller.move(controller.camera.center, 12);
        await tester.pumpAndSettle();

        expect(find.byType(CircleLayer), findsOneWidget);
        expect(find.text('Radius check-in 100 m'), findsNothing);

        controller.move(controller.camera.center, 17);
        await tester.pumpAndSettle();

        expect(find.text('Radius check-in 100 m'), findsOneWidget);
      },
    );
  });
}
