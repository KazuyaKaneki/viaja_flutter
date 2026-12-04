import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_active_mission_launcher.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';

class _FakeUserLocationNotifier extends UserLocationNotifier {
  final UserLocationState _initialState;

  _FakeUserLocationNotifier(this._initialState);

  @override
  UserLocationState build() => _initialState;
}

class _FakeCheckedInDestinationsNotifier extends CheckedInDestinationsNotifier {
  final Map<String, String> _initialState;

  _FakeCheckedInDestinationsNotifier(this._initialState);

  @override
  Map<String, String> build() => _initialState;
}

class _RecordingActiveMissionLauncher
    implements ExplorationActiveMissionLauncher {
  bool called = false;
  ExplorationDestination? destination;
  ExplorationMissionPlayMode? playMode;

  @override
  Future<void> launchActiveMission(
    BuildContext context,
    ExplorationDestination destination, {
    required ExplorationMissionPlayMode playMode,
  }) async {
    called = true;
    this.destination = destination;
    this.playMode = playMode;
  }
}

ServerMissionRun _sampleRun() => MissionServerMapper.run({
  'mission': {
    'id': 7,
    'title': 'Jejak Puncak Padar',
    'estimated_duration_mins': 30,
    'completion_bonus_xp': 100,
  },
  'progress': {'status': 'not_started'},
  'steps': [
    for (var i = 1; i <= 3; i++)
      {
        'id': i,
        'step_number': i,
        'title': 'Titik $i',
        'verification': 'gps',
        'radius_meters': 30,
        'latitude': -8.65,
        'longitude': 119.58,
        'xp_reward': 50,
        'status': 'pending',
      },
  ],
});

ExplorationDestination _destination({
  String? difficulty = 'Sedang',
  List<String> safetyRules = const [],
}) => ExplorationDestination(
  id: 'srv-21',
  serverId: 21,
  name: 'Puncak Padar',
  category: 'Alam & Pegunungan',
  latitude: -8.65,
  longitude: 119.58,
  rating: 4.9,
  reviewCount: 120,
  xpReward: 200,
  isOpen: true,
  openingHours: '05:00 - 18:00',
  ticketPrice: 'Gratis',
  address: 'Komodo, Nusa Tenggara Timur',
  description: '',
  safetyRules: safetyRules,
  info: difficulty == null ? null : DestinationInfo(difficulty: difficulty),
  mission: const ExplorationMission(
    id: 'srv-mission-7',
    title: 'Jejak Puncak Padar',
    xpReward: 200,
    waypointCount: 3,
    durationMinutes: 30,
    difficulty: 'Sedang',
  ),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> pumpBriefing(
    WidgetTester tester, {
    required Size size,
    required ExplorationDestination destination,
    bool checkedIn = false,
    bool gpsAccurate = false,
    ExplorationActiveMissionLauncher? launcher,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        serverMissionRunProvider(21).overrideWith((ref) async => _sampleRun()),
        checkedInDestinationsProvider.overrideWith(
          () => _FakeCheckedInDestinationsNotifier(
            checkedIn ? const {'srv-21': '09:12'} : const {},
          ),
        ),
        userLocationProvider.overrideWith(
          () => _FakeUserLocationNotifier(
            gpsAccurate
                ? UserLocationState(
                    access: LocationAccess.granted,
                    fix: LocationFix(
                      latitude: -8.65,
                      longitude: 119.58,
                      accuracyMeters: 8,
                      timestamp: DateTime(2026, 12, 2, 9, 41),
                      source: LocationSource.gps,
                    ),
                  )
                : const UserLocationState(),
          ),
        ),
        if (launcher != null)
          explorationActiveMissionLauncherProvider.overrideWithValue(launcher),
      ],
    );
    addTearDown(container.dispose);
    await container.read(serverMissionRunProvider(21).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMissionBriefingView(destination: destination),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  for (final viewport in [
    const Size(360, 640),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets(
      'Briefing B2 renders cleanly without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
      (tester) async {
        await pumpBriefing(
          tester,
          size: viewport,
          destination: _destination(
            difficulty: 'Sedang',
            safetyRules: const ['Bawa air minum secukupnya'],
          ),
          checkedIn: true,
          gpsAccurate: true,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('MISI WAYPOINT · BRIEFING'), findsOneWidget);
        expect(find.text('Jejak Puncak Padar'), findsOneWidget);
        expect(find.text('+250 XP'), findsOneWidget);
        expect(
          find.text('3 Waypoint  ·  ±30m  ·  Tingkat Sedang'),
          findsOneWidget,
        );
        expect(find.text('Check-in Lokasi'), findsOneWidget);
        expect(find.text('GPS Akurat'), findsOneWidget);
        expect(find.text('01'), findsOneWidget);
        expect(find.text('02'), findsOneWidget);
        expect(find.text('03'), findsOneWidget);
        expect(find.text('Aturan & Keselamatan'), findsOneWidget);
        expect(find.text('Bawa air minum secukupnya'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Briefing B2 omits difficulty when unset, hides empty safety rules, and shows unready states',
    (tester) async {
      await pumpBriefing(
        tester,
        size: const Size(390, 844),
        destination: _destination(difficulty: '', safetyRules: const []),
        checkedIn: false,
        gpsAccurate: false,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('3 Waypoint  ·  ±30m'), findsOneWidget);
      expect(find.textContaining('Tingkat'), findsNothing);
      expect(find.text('Belum check-in'), findsOneWidget);
      expect(find.text('GPS belum akurat'), findsOneWidget);
      expect(find.text('Aturan & Keselamatan'), findsNothing);
    },
  );

  testWidgets(
    'Mode segmented switch updates detail strip, subtext, and launches active mission with selected mode',
    (tester) async {
      final launcher = _RecordingActiveMissionLauncher();
      await pumpBriefing(
        tester,
        size: const Size(390, 844),
        destination: _destination(),
        launcher: launcher,
      );

      expect(find.text('Mode Santai · Tanpa batas waktu'), findsOneWidget);
      expect(
        find.text('Jelajahi dengan santai tanpa batas waktu'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('mission-mode-challenge')));
      await tester.pumpAndSettle();

      expect(find.text('Mode Tantangan · Timer 02:00:00'), findsOneWidget);
      expect(
        find.text('Timer 02:00:00 dimulai saat kamu menekan tombol'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('mission-briefing-start-button')));
      await tester.pumpAndSettle();

      expect(launcher.called, isTrue);
      expect(launcher.destination?.id, 'srv-21');
      expect(launcher.playMode, ExplorationMissionPlayMode.challenge);
    },
  );
}
