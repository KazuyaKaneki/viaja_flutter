import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_borobudur_schematic_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';

class _FixedUserLocationNotifier extends UserLocationNotifier {
  _FixedUserLocationNotifier(this._state);

  final UserLocationState _state;

  @override
  UserLocationState build() => _state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpMissionMap(
    WidgetTester tester,
    UserLocationState location,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userLocationProvider.overrideWith(
            () => _FixedUserLocationNotifier(location),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 600,
              child: ExplorationBorobudurSchematicMap(
                waypoints: [],
                currentWaypointIndex: 0,
                completedWaypointIds: {},
                onArriveWaypoint: _noop,
                onOpenWaypointList: _noop,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('does not show a location marker for the fallback position', (
    tester,
  ) async {
    await pumpMissionMap(tester, const UserLocationState());

    expect(find.byType(ExplorationUserMarker), findsNothing);
  });

  testWidgets('shows a location marker for a fresh live GPS fix', (
    tester,
  ) async {
    await pumpMissionMap(
      tester,
      UserLocationState(
        access: LocationAccess.granted,
        fix: LocationFix(
          latitude: -7.607874,
          longitude: 110.203751,
          accuracyMeters: 8,
          timestamp: DateTime.now(),
          source: LocationSource.gps,
        ),
      ),
    );

    expect(find.byType(ExplorationUserMarker), findsOneWidget);
  });

  ExplorationWaypointTask wp(int number, double lat, double lng) =>
      ExplorationWaypointTask(
        id: 'wp-$number',
        number: number,
        title: 'Pos $number',
        subtitle: '',
        listDescription: '',
        xpReward: 50,
        instructionTitle: '',
        instructionSubtitle: '',
        distanceText: '100 m',
        durationText: '2 mnt',
        autoOpenHint: '',
        nearDistanceMeters: 30,
        latitude: lat,
        longitude: lng,
        targetTitle: '',
        targetSubtitle: '',
        aiAnalyzingText: '',
        aiMatchedSubtitle: '',
        verifiedLocationSubtitle: '',
        isQrVerifiedBadge: false,
        nextPreviewText: '',
        nextDistanceDurationText: '',
      );

  testWidgets(
    'centers on active waypoint instead of Borobudur when outside Borobudur',
    (tester) async {
      final waypoints = [wp(1, -6.984722, 110.410833)]; // Lawang Sewu
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userLocationProvider.overrideWith(
              () => _FixedUserLocationNotifier(const UserLocationState()),
            ),
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 390,
                height: 600,
                child: ExplorationBorobudurSchematicMap(
                  waypoints: waypoints,
                  currentWaypointIndex: 0,
                  completedWaypointIds: const {},
                  onArriveWaypoint: _noop,
                  onOpenWaypointList: _noop,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.initialCenter.latitude, closeTo(-6.984722, 0.0001));
      expect(map.options.initialCenter.longitude, closeTo(110.410833, 0.0001));
      expect(map.options.initialCameraFit, isNull);
    },
  );

  testWidgets(
    'fits bounds between active waypoint and user location and updates on waypoint change',
    (tester) async {
      final waypoints = [
        wp(1, -6.984722, 110.410833),
        wp(2, -6.968056, 110.427778),
      ];
      final userLocation = UserLocationState(
        access: LocationAccess.granted,
        fix: LocationFix(
          latitude: -6.990000,
          longitude: 110.415000,
          accuracyMeters: 8,
          timestamp: DateTime.now(),
          source: LocationSource.gps,
        ),
      );

      Widget buildForIndex(int index) => ProviderScope(
        overrides: [
          userLocationProvider.overrideWith(
            () => _FixedUserLocationNotifier(userLocation),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 600,
              child: ExplorationBorobudurSchematicMap(
                waypoints: waypoints,
                currentWaypointIndex: index,
                completedWaypointIds: const {},
                onArriveWaypoint: _noop,
                onOpenWaypointList: _noop,
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildForIndex(0));
      await tester.pumpAndSettle();

      final initialMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(initialMap.options.initialCameraFit, isNotNull);
      final controller = initialMap.mapController!;
      expect(controller.camera.center.latitude, inInclusiveRange(-6.995, -6.980));

      await tester.pumpWidget(buildForIndex(1));
      await tester.pumpAndSettle();

      final updatedCenter = controller.camera.center;
      expect(updatedCenter.latitude, closeTo((-6.968056 + -6.990000) / 2, 0.01));
      expect(updatedCenter.longitude, closeTo((110.427778 + 110.415000) / 2, 0.01));
    },
  );
}

void _noop() {}
