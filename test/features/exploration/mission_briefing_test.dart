import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';

Map<String, dynamic> _step(int id, String verification) => {
  'id': id,
  'step_number': id,
  'title': 'Titik $id',
  'verification': verification,
  'radius_meters': 30,
  'latitude': -7.6,
  'longitude': 110.2,
  'xp_reward': 50,
  'status': 'pending',
};

ServerMissionRun _run(List<String> verifications) => MissionServerMapper.run({
  'mission': {
    'id': 7,
    'title': 'Misi Uji',
    'estimated_duration_mins': 45,
    'completion_bonus_xp': 200,
  },
  'progress': {'status': 'not_started'},
  'steps': [
    for (var i = 0; i < verifications.length; i++)
      _step(i + 1, verifications[i]),
  ],
});

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = false;
  });
  tearDown(SampleData.reset);

  test('briefingSteps counts waypoints per verification type', () {
    final run = _run(['code', 'code', 'photo', 'gps']);

    final steps = briefingSteps('Candi Uji', run.waypoints, bonusXp: 200);

    expect(steps, [
      'Datangi 4 titik waypoint di Candi Uji',
      'Masukkan kode plakat di 2 titik',
      'Ambil foto objek yang diminta di 1 titik',
      'Cukup tiba di lokasi untuk 1 titik',
      'Selesaikan semua titik untuk bonus +200 XP',
    ]);
  });

  test('briefingSteps says so when the mission has no waypoints', () {
    expect(briefingSteps('Candi Uji', const []), [
      'Misi ini belum punya waypoint.',
    ]);
  });

  testWidgets('briefing shows the server mission, not Borobudur text', (
    tester,
  ) async {
    SampleData.enabled = true;
    final destination = const ExplorationRepositoryImpl()
        .getDestinationById(DestinationCatalog.candiBorobudurId)!
        .copyWith(
          serverId: 16,
          safetyRules: const ['Pakai helm'],
          mission: const ExplorationMission(
            id: 'srv-mission-7',
            title: 'Misi Uji',
            xpReward: 500,
            waypointCount: 3,
            durationMinutes: 45,
            difficulty: '',
          ),
        );
    final container = ProviderContainer(
      overrides: [
        serverMissionRunProvider(16)
            .overrideWith((ref) async => _run(['code', 'photo', 'gps'])),
      ],
    );
    addTearDown(container.dispose);
    await container.read(serverMissionRunProvider(16).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ExplorationMissionBriefingView(destination: destination),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Datangi 3 titik waypoint di Candi Borobudur'),
      findsOneWidget,
    );
    expect(find.text('Masukkan kode plakat di 1 titik'), findsOneWidget);
    expect(
      find.text('Ambil foto objek yang diminta di 1 titik'),
      findsOneWidget,
    );
    expect(find.text('Cukup tiba di lokasi untuk 1 titik'), findsOneWidget);
    expect(find.text('Pakai helm'), findsOneWidget);
    expect(find.text('Jangan menyentuh relief'), findsNothing);
    expect(find.textContaining('kuis'), findsNothing);
    expect(find.text('Sedang'), findsNothing);
    expect(find.text('Kamera dipakai'), findsOneWidget);
    expect(find.text('GPS belum akurat'), findsOneWidget);
  });
}
