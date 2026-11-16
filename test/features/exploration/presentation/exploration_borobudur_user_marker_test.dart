import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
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
}

void _noop() {}
