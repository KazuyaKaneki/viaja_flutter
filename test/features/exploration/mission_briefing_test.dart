import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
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
      'Masuk area radius GPS lalu ketuk Konfirmasi Tiba di setiap waypoint',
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
    const destination = ExplorationDestination(
      id: 'srv-16',
      serverId: 16,
      name: 'Candi Borobudur',
      category: 'Budaya & Candi',
      latitude: -7.6079,
      longitude: 110.2038,
      rating: 4.9,
      reviewCount: 100,
      xpReward: 150,
      isOpen: true,
      openingHours: '06:00 - 17:00',
      ticketPrice: 'Gratis',
      address: 'Magelang, Jawa Tengah',
      description: '',
      safetyRules: ['Pakai helm'],
      mission: ExplorationMission(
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
    expect(
      find.text(
        'Masuk area radius GPS lalu ketuk Konfirmasi Tiba di setiap waypoint',
      ),
      findsOneWidget,
    );
    expect(find.text('Pakai helm'), findsOneWidget);
    expect(find.text('Jangan menyentuh relief'), findsNothing);
    expect(find.textContaining('kuis'), findsNothing);
    expect(find.text('Sedang'), findsNothing);
    expect(find.text('Kamera dipakai'), findsNothing);
    expect(find.text('GPS belum akurat'), findsOneWidget);
  });
}
