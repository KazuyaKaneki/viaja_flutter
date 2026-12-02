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
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel mission endpoints for GPS-only arrival confirmation.
class _FakeMissionServer {
  int totalXp = 3600;
  bool withLinkedBadge = false;
  final List<http.Request> requests = [];

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/missions' && request.method == 'GET') {
      return json({
        'data': [
          {
            'id': 2,
            'destination_id': 2,
            'title': 'Ekspedisi Borobudur',
            if (withLinkedBadge)
              'badge': {
                'id': 77,
                'name': 'Penjaga Relief',
                'description': 'Lencana khusus Borobudur',
                'xp_reward': 250,
                'category': 'mission',
                'icon_key': 'star',
              },
          },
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
            if (withLinkedBadge)
              'badge': {
                'id': 77,
                'name': 'Penjaga Relief',
                'description': 'Lencana khusus Borobudur',
                'xp_reward': 250,
                'category': 'mission',
                'icon_key': 'star',
              },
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
              'target_title': 'Gerbang Selatan',
              'target_hint': 'Sisi kiri gerbang masuk',
              'verification': 'photo',
              'xp_reward': 110,
              'status': 'current',
            },
          ],
        },
      });
    }
    if (path == '/api/missions/2/steps/verify') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final lat = (body['user_latitude'] as num?)?.toDouble() ?? 0;
      if ((lat - -7.6079).abs() > 0.01) {
        return json({
          'status': 422,
          'error': 'Kamu masih berada di luar radius waypoint.',
        }, 422);
      }
      final badgeXp = withLinkedBadge ? 250 : 0;
      totalXp += 285 + badgeXp;
      return json({
        'data': {
          'verified': true,
          'rewards': {
            'xp_earned': 110,
            'accumulated_xp': 110,
            'completion_bonus_xp': 175,
            'badge_xp_awarded': badgeXp,
            'total_xp_awarded': 285 + badgeXp,
          },
          'unlocked_badge': withLinkedBadge
              ? {
                  'id': 77,
                  'name': 'Penjaga Relief',
                  'description': 'Lencana khusus Borobudur',
                  'xp_reward': 250,
                  'category': 'mission',
                  'icon_key': 'star',
                }
              : null,
          'progress': {
            'completed_steps': 1,
            'total_steps': 1,
            'mission_complete': true,
          },
        },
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

  test('signed in, mission loads in navigating stage as GPS-only even if backend sent photo', () async {
    await startAndLoad();
    final state = container.read(explorationActiveMissionViewModelProvider);

    expect(state.stage, ExplorationActiveMissionStage.navigating);
    expect(state.isServerBacked, isTrue);
    expect(state.serverMissionId, 2);
    expect(state.totalWaypoints, 1);
    expect(state.currentWaypoint.title, 'Waypoint #2 di Candi Borobudur');
    expect(state.currentWaypoint.verificationType, 'gps');
    expect(state.currentWaypoint.isGpsOnly, isTrue);
    expect(state.currentWaypoint.scanRadiusMeters, 50);
  });

  test('confirmCurrentWaypointArrival rejects out-of-range coordinates with server message', () async {
    await startAndLoad();
    container.read(userLocationProvider.notifier).simulateAt(-7.0, 110.4);

    final error = await container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .confirmCurrentWaypointArrival();

    expect(error, 'Kamu masih berada di luar radius waypoint.');
    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.completedCount, 0);
    expect(container.read(userProgressProvider).totalXp, 3600);
  });

  test('confirmCurrentWaypointArrival verifies step on server with no default badge', () async {
    await startAndLoad();
    container
        .read(userLocationProvider.notifier)
        .simulateAt(-7.60792, 110.20382);

    final error = await container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .confirmCurrentWaypointArrival();

    expect(error, isNull);
    final body = jsonDecode(
      server.requests
          .singleWhere((r) => r.url.path == '/api/missions/2/steps/verify')
          .body,
    ) as Map<String, dynamic>;
    expect(body['step_id'], 2);
    expect(body['user_latitude'], -7.60792);

    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.isMissionCompleted, isTrue);
    expect(state.earnedWaypointXp, 110);
    expect(state.completionBonusXp, 175);
    expect(state.awardedBadgeXp, 0);
    expect(state.unlockedBadge, isNull);
    expect(state.totalMissionXp, 285);
    expect(container.read(userProgressProvider).totalXp, 3885);

    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(
      server.requests
          .where((r) => r.url.path == '/api/gamification/quests')
          .length,
      greaterThanOrEqualTo(2),
    );
  });

  test('confirmCurrentWaypointArrival unlocks admin-linked badge and awards badge XP', () async {
    server.withLinkedBadge = true;
    await startAndLoad();
    container
        .read(userLocationProvider.notifier)
        .simulateAt(-7.60792, 110.20382);

    final error = await container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .confirmCurrentWaypointArrival();

    expect(error, isNull);
    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.isMissionCompleted, isTrue);
    expect(state.unlockedBadge, isNotNull);
    expect(state.unlockedBadge!.name, 'Penjaga Relief');
    expect(state.unlockedBadge!.isNew, isTrue);
    expect(state.awardedBadgeXp, 250);
    expect(state.totalMissionXp, 535);
    expect(container.read(userProgressProvider).totalXp, 4135);
  });

  group('Practice replay GPS geofence confirmation', () {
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
      latitude: -7.6079,
      longitude: 110.2038,
      targetTitle: 'Pos GPS',
      targetSubtitle: '',
      aiAnalyzingText: '',
      aiMatchedSubtitle: '',
      verifiedLocationSubtitle: '',
      isQrVerifiedBadge: false,
      nextPreviewText: '',
      nextDistanceDurationText: '',
    );

    test('rejects outside radius and completes with 0 XP when inside radius', () async {
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );
      await notifier.startPracticeReplay(
        borobudur,
        waypoints: const [gpsWaypoint],
        serverMissionId: 2,
      );

      container.read(userLocationProvider.notifier).simulateAt(-7.0, 110.4);
      final outError = await notifier.confirmCurrentWaypointArrival();
      expect(outError, contains('Kamu masih berjarak'));
      expect(
        container
            .read(explorationActiveMissionViewModelProvider)
            .completedCount,
        0,
      );

      container
          .read(userLocationProvider.notifier)
          .simulateAt(-7.60791, 110.20381);
      final okError = await notifier.confirmCurrentWaypointArrival();
      expect(okError, isNull);

      final state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.completedCount, 1);
      expect(state.isMissionCompleted, isTrue);
      expect(state.earnedWaypointXp, 0);
      expect(state.completionBonusXp, 0);
      expect(state.totalMissionXp, 0);
      expect(container.read(userProgressProvider).totalXp, 3600);
      expect(
        server.requests.where((r) => r.url.path.contains('/steps/verify')),
        isEmpty,
      );
    });
  });
}
