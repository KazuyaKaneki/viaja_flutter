import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const borobudur = ExplorationDestination(
    id: 'candi-borobudur',
    name: 'Candi Borobudur',
    latitude: -7.6079,
    longitude: 110.2038,
    rating: 4.9,
    reviewCount: 100,
    xpReward: 150,
    isOpen: true,
    openingHours: '06.00 - 17.00',
    ticketPrice: 'Rp 50.000',
    address: 'Magelang, Jawa Tengah',
    description: 'Candi Buddha terbesar di dunia.',
    mission: ExplorationMission(
      id: 'm-borobudur',
      title: 'Tantangan Borobudur',
      xpReward: 150,
      waypointCount: 3,
      durationMinutes: 45,
      difficulty: 'Mudah',
    ),
  );

  group('region label', () {
    test('server city and province name the region', () {
      final gedongSongo = borobudur.copyWith(
        id: 'srv-23',
        address: 'Darum, Sumowono, Kabupaten Semarang',
        regionLabel: 'Kabupaten Semarang, Jawa Tengah',
      );
      final dieng = borobudur.copyWith(
        id: 'srv-14',
        address: 'Dieng Kulon, Batur, Banjarnegara',
        regionLabel: 'Banjarnegara',
      );

      final regions = ExplorationRegions.build([gedongSongo, dieng]);

      expect(regions.map((r) => r.name), [
        'Banjarnegara',
        'Semarang, Jawa Tengah',
      ]);
      expect(ExplorationRegions.regionIdOf(dieng), 'banjarnegara');
    });

    test('without a label the region comes from the address', () {
      expect(ExplorationRegions.regionIdOf(borobudur), 'magelang');
    });
  });

  group('challenge timer', () {
    final start = DateTime(2026, 10, 23, 9);

    test('counts down two hours from the start', () {
      final state = ExplorationActiveMissionState(startedAt: start);
      expect(
        ExplorationActiveMissionState.formatClock(state.remainingAt(start)),
        '02:00:00',
      );
      expect(
        ExplorationActiveMissionState.formatClock(
          state.remainingAt(
            start.add(const Duration(minutes: 19, seconds: 30)),
          ),
        ),
        '01:40:30',
      );
      expect(
        state.remainingAt(start.add(const Duration(hours: 3))),
        Duration.zero,
      );
    });

    test('stops counting when the run is finished', () {
      final state = ExplorationActiveMissionState(
        startedAt: start,
        finishedAt: start.add(const Duration(minutes: 30)),
      );
      expect(
        ExplorationActiveMissionState.formatClock(
          state.remainingAt(start.add(const Duration(hours: 1))),
        ),
        '01:30:00',
      );
    });
  });

  group('destination mission', () {
    Map<String, dynamic> step(int id, int xp) => {
      'id': id,
      'step_number': id,
      'title': 'Titik $id',
      'latitude': -7.6,
      'longitude': 110.2,
      'radius_meters': 30,
      'xp_reward': xp,
      'status': 'locked',
    };

    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              baseUrl: 'http://fake.local',
              client: MockClient((request) async {
                if (request.url.path == '/api/missions') {
                  return http.Response(
                    jsonEncode({
                      'data': [
                        {'id': 2},
                      ],
                    }),
                    200,
                  );
                }
                return http.Response(
                  jsonEncode({
                    'data': {
                      'mission': {
                        'id': 2,
                        'title': 'Ekspedisi Borobudur',
                        'estimated_duration_mins': 45,
                        'completion_bonus_xp': 100,
                      },
                      'progress': {'status': 'not_started'},
                      'steps': [step(1, 50), step(2, 50), step(3, 75)],
                    },
                  }),
                  200,
                );
              }),
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('signed in, the card uses the server mission', () async {
      final c = container();
      await c.read(sessionProvider.future);
      await c
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
      final destination = borobudur.copyWith(serverId: 2);
      final sub = c.listen(destinationMissionProvider(destination), (_, _) {});
      addTearDown(sub.close);

      await c.read(serverMissionRunProvider(2).future);

      final mission = c.read(destinationMissionProvider(destination))!;
      expect(mission.waypointCount, 3);
      expect(mission.durationMinutes, 45);
      expect(mission.xpReward, 275);
      expect(mission.title, borobudur.mission!.title);
    });

    test('signed out, the card has no server mission', () async {
      final c = container();
      await c.read(sessionProvider.future);
      final destination = borobudur.copyWith(serverId: 2);

      expect(await c.read(serverMissionRunProvider(2).future), isNull);
      expect(c.read(destinationMissionProvider(destination)), isNull);
    });
  });
}
