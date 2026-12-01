import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel mission endpoints: mission 2 at destination 2 with one
/// waypoint whose plaque text is VIAJA_STEP_2.
class _FakeMissionServer {
  int totalXp = 3600;
  final List<http.Request> requests = [];

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/missions' && request.method == 'GET') {
      return json({
        'data': [
          {'id': 2, 'destination_id': 2, 'title': 'Ekspedisi Borobudur'},
        ],
      });
    }
    if (path == '/api/missions/2/progress') {
      return json({
        'data': {
          'mission': {
            'id': 2,
            'title': 'Ekspedisi Borobudur',
            'completion_bonus_xp': 175,
          },
          'progress': {
            'status': 'not_started',
            'accumulated_xp': 0,
            'completion_bonus_awarded': false,
          },
          'steps': [
            {
              'id': 2,
              'step_number': 1,
              'title': 'Waypoint #2 di Candi Borobudur',
              'location_description': 'Gerbang Utama',
              'latitude': -7.6079,
              'longitude': 110.2038,
              'radius_meters': 50,
              'target_title': 'Plakat Batu Selamat Datang #2',
              'target_hint': 'Sisi kiri gerbang masuk',
              'xp_reward': 110,
              'status': 'current',
            },
          ],
        },
      });
    }
    if (path == '/api/missions/2/steps/verify') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['code'] != 'VIAJA_STEP_2') {
        return json({'status': 422, 'error': 'QR code tidak valid.'}, 422);
      }
      totalXp += 285;
      return json({
        'data': {
          'verified': true,
          'rewards': {
            'xp_earned': 110,
            'accumulated_xp': 110,
            'completion_bonus_xp': 175,
            'total_xp_awarded': 285,
          },
          'progress': {
            'completed_steps': 1,
            'total_steps': 1,
            'mission_complete': true,
          },
        },
      });
    }
    if (path == '/api/missions/2/steps/2/check-code') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final lat = (body['latitude'] as num?)?.toDouble();
      if (lat != null && (lat - -7.6079).abs() > 0.01) {
        return json({
          'valid': false,
          'message': 'Kamu berada di luar radius waypoint.',
        });
      }
      if (body['code'] != 'VIAJA_STEP_2') {
        return json({
          'valid': false,
          'message': 'Kode plakat latihan tidak cocok.',
        });
      }
      return json({
        'valid': true,
        'message': 'Kode plakat cocok.',
      });
    }
    if (path == '/api/gamification/progress') {
      return json({
        'data': {'total_xp': totalXp, 'weekly_xp': 300},
      });
    }
    return json({'message': 'not found'}, 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _FakeMissionServer server;
  late ExplorationDestination borobudur;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = _FakeMissionServer();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        apiClientProvider.overrideWithValue(
          ApiClient(client: server.client, baseUrl: 'http://fake.local'),
        ),
      ],
    );
    final sub = container.listen(
      explorationActiveMissionViewModelProvider,
      (_, _) {},
    );
    addTearDown(() {
      sub.close();
      container.dispose();
    });
    await container.read(sessionProvider.future);
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
    container
        .read(userProgressProvider.notifier)
        .applyCheckInXp(awarded: 0, newTotalXp: 3600);
    borobudur = const ExplorationDestination(
      id: 'srv-2',
      serverId: 2,
      name: 'Candi Borobudur',
      category: 'Wisata Budaya',
      latitude: -7.607874,
      longitude: 110.203751,
      rating: 0,
      reviewCount: 0,
      xpReward: 150,
      isOpen: true,
      openingHours: '07:00 - 17:00',
      ticketPrice: 'Gratis',
      address: 'Magelang, Jawa Tengah',
      description: '',
    );
  });

  Future<void> startAndLoad() async {
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(borobudur);
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('signed in, the destination mission comes from the server', () async {
    await startAndLoad();
    final state = container.read(explorationActiveMissionViewModelProvider);

    expect(state.isServerBacked, isTrue);
    expect(state.serverMissionId, 2);
    expect(state.totalWaypoints, 1);
    expect(state.currentWaypoint.title, 'Waypoint #2 di Candi Borobudur');
    expect(state.currentWaypoint.targetTitle, 'Plakat Batu Selamat Datang #2');
    expect(state.currentWaypoint.latitude, -7.6079);
    expect(state.currentWaypoint.scanRadiusMeters, 50);
  });

  test('a wrong plaque code returns the server message', () async {
    await startAndLoad();
    container
        .read(userLocationProvider.notifier)
        .simulateAt(-7.60792, 110.20382);

    final error = await container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .verifyCurrentWaypointOnServer('SALAH-1');

    expect(error, 'QR code tidak valid.');
    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.completedCount, 0);
    expect(container.read(userProgressProvider).totalXp, 3600);
  });

  test(
    'the plaque code verifies the waypoint and server XP is shown',
    () async {
      await startAndLoad();
      container
          .read(userLocationProvider.notifier)
          .simulateAt(-7.60792, 110.20382);

      final error = await container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .verifyCurrentWaypointOnServer('VIAJA_STEP_2');

      expect(error, isNull);
      final body = jsonDecode(
        server.requests
            .singleWhere((r) => r.url.path == '/api/missions/2/steps/verify')
            .body,
      ) as Map<String, dynamic>;
      expect(body['step_id'], 2);
      expect(body['code'], 'VIAJA_STEP_2');
      expect(body['user_latitude'], -7.60792);

      final state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.isMissionCompleted, isTrue);
      expect(state.earnedWaypointXp, 110);
      expect(state.completionBonusXp, 175);
      expect(state.challengeBonusXp, 0);
      expect(state.totalMissionXp, 285);
      expect(container.read(userProgressProvider).totalXp, 3885);
      expect(state.missionTitle, 'Ekspedisi Borobudur');

      // The Hub quests are loaded again after the server verified the step.
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(
        server.requests
            .where((r) => r.url.path == '/api/gamification/quests')
            .length,
        greaterThanOrEqualTo(2),
      );

      // Claiming the rewards adds nothing locally.
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .claimFinalMissionRewards();
      expect(container.read(userProgressProvider).totalXp, 3885);
    },
  );

  group('D26 practice replay code check', () {
    test(
      'practice replay preserves serverMissionId, calls check-code, rejects wrong code, and awards no XP on valid code',
      () async {
        final notifier = container.read(
          explorationActiveMissionViewModelProvider.notifier,
        );
        final started = await notifier.startPracticeReplay(borobudur);
        expect(started, isTrue);

        var state = container.read(explorationActiveMissionViewModelProvider);
        expect(state.isPracticeReplay, isTrue);
        expect(state.serverMissionId, 2);
        expect(state.currentWaypoint.id, 'srv-step-2');

        container
            .read(userLocationProvider.notifier)
            .simulateAt(-7.60792, 110.20382);

        final wrongError = await notifier.verifyCurrentWaypointOnServer(
          'KODE-SALAH',
        );
        expect(wrongError, 'Kode plakat latihan tidak cocok.');
        state = container.read(explorationActiveMissionViewModelProvider);
        expect(state.completedCount, 0);

        final okError = await notifier.verifyCurrentWaypointOnServer(
          'VIAJA_STEP_2',
        );
        expect(okError, isNull);
        state = container.read(explorationActiveMissionViewModelProvider);
        expect(state.completedCount, 1);
        expect(state.isMissionCompleted, isTrue);
        expect(state.earnedWaypointXp, 0);
        expect(state.completionBonusXp, 0);
        expect(state.totalMissionXp, 0);
        expect(container.read(userProgressProvider).totalXp, 3600);

        final checkRequests = server.requests
            .where((r) => r.url.path == '/api/missions/2/steps/2/check-code')
            .toList();
        expect(checkRequests.length, 2);
        final lastBody = jsonDecode(checkRequests.last.body) as Map<String, dynamic>;
        expect(lastBody['code'], 'VIAJA_STEP_2');
        expect(lastBody['latitude'], -7.60792);
        expect(lastBody['longitude'], 110.20382);
        expect(lastBody.containsKey('accuracy_m'), isTrue);
        expect(
          server.requests.where(
            (r) => r.url.path == '/api/missions/2/steps/verify',
          ),
          isEmpty,
        );
      },
    );

    test(
      'practice replay rejects out-of-geofence check-code with server message',
      () async {
        final notifier = container.read(
          explorationActiveMissionViewModelProvider.notifier,
        );
        await notifier.startPracticeReplay(borobudur);

        container.read(userLocationProvider.notifier).simulateAt(-7.0, 110.4);
        final error = await notifier.verifyCurrentWaypointOnServer(
          'VIAJA_STEP_2',
        );

        expect(error, 'Kamu berada di luar radius waypoint.');
        expect(
          container
              .read(explorationActiveMissionViewModelProvider)
              .completedCount,
          0,
        );
      },
    );

    test(
      'practice replay skips check-code for GPS-only waypoints',
      () async {
        final notifier = container.read(
          explorationActiveMissionViewModelProvider.notifier,
        );
        const gpsWaypoint = ExplorationWaypointTask(
          id: 'srv-step-9',
          number: 1,
          title: 'Pos GPS',
          subtitle: '',
          listDescription: '',
          xpReward: 50,
          instructionTitle: '',
          instructionSubtitle: '',
          distanceText: '10 m',
          durationText: '1 mnt',
          autoOpenHint: '',
          nearDistanceMeters: 30,
          verificationType: 'gps',
          targetTitle: 'Pos GPS',
          targetSubtitle: '',
          aiAnalyzingText: '',
          aiMatchedSubtitle: '',
          verifiedLocationSubtitle: '',
          isQrVerifiedBadge: false,
          nextPreviewText: '',
          nextDistanceDurationText: '',
        );

        await notifier.startPracticeReplay(
          borobudur,
          waypoints: const [gpsWaypoint],
          serverMissionId: 2,
        );

        final error = await notifier.verifyCurrentWaypointOnServer('CHECKIN');
        expect(error, isNull);
        expect(
          container
              .read(explorationActiveMissionViewModelProvider)
              .completedCount,
          1,
        );
        expect(
          server.requests.where(
            (r) => r.url.path.contains('/check-code'),
          ),
          isEmpty,
        );
      },
    );
  });
}
