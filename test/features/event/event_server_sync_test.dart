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
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel event endpoints: one running event with two checkpoints.
class _FakeEventServer {
  static final DateTime _startUtc = DateTime.now().toUtc().subtract(
    const Duration(days: 1),
  );
  static final DateTime _endUtc = DateTime.now().toUtc().add(
    const Duration(days: 3),
  );

  int totalXp = 3600;
  bool pawonClaimed = false;
  bool hasEnded = false;
  final List<http.Request> requests = [];

  Map<String, dynamic> _location(int id, String name, double lat, double lng) =>
      {
        'id': '$id',
        'destination_id': id + 100,
        'name': name,
        'region': 'Magelang, Jawa Tengah',
        'hint': 'Relief di dinding timur.',
        'photo_url': null,
        'latitude': lat,
        'longitude': lng,
        'radius_m': 100,
        'points': 120,
        'status': id == 11 && pawonClaimed ? 'claimed' : 'available',
        'claimed_at': id == 11 && pawonClaimed ? '2026-10-22T03:00:00Z' : null,
        'order_index': id - 10,
        'total_locations': 2,
        'clues': [
          {'number': 1, 'title': 'Petunjuk Kunci', 'description': 'Relief.'},
        ],
      };

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/events/active') {
      return json({
        'data': {
          'id': 8,
          'title': 'Festival Candi',
          'description': 'Kumpulkan kunci.',
          'start_time': _startUtc.toIso8601String(),
          'end_time': _endUtc.toIso8601String(),
          'grand_prize_name': 'Tiket Komodo',
          'has_ended': hasEnded,
          'is_joined': true,
          'total_points': 240,
          'total_participants': 5,
          'bonus_xp': {'winner': 500, 'key_holder': 300, 'participant': 100},
          'locations': [
            _location(11, 'Candi Pawon', -7.606128, 110.219560),
            _location(12, 'Candi Mendut', -7.6047, 110.2292),
          ],
          'my_progress': {
            'role': pawonClaimed ? 'keyHolder' : 'nonParticipant',
            'bonus_claimed': false,
          },
        },
      });
    }
    if (path == '/api/events/8/leaderboard') {
      return json({
        'data': {
          'leaderboard': [
            {
              'rank': 1,
              'user_id': 15,
              'name': 'Ana Putri',
              'collected_count': 2,
              'total_points': 240,
            },
            if (pawonClaimed)
              {
                'rank': 2,
                'user_id': 42,
                'name': 'Viaja Explorer',
                'collected_count': 1,
                'total_points': 120,
              },
          ],
          'my_rank': pawonClaimed
              ? {
                  'rank': 2,
                  'user_id': 42,
                  'name': 'Viaja Explorer',
                  'collected_count': 1,
                  'total_points': 120,
                }
              : null,
        },
      });
    }
    if (path == '/api/events/validate-code') {
      pawonClaimed = true;
      totalXp += 120;
      return json({
        'data': {
          'is_success': true,
          'status': 'success',
          'message':
              'Selamat! Kamu berhasil memperoleh 1 kunci di Candi Pawon.',
          'location_name': 'Candi Pawon',
          'xp_awarded': 120,
        },
      });
    }
    if (path == '/api/events/8/claim-bonus') {
      totalXp += 300;
      return json({
        'data': {
          'is_success': true,
          'message': 'Selamat! Kamu mendapatkan bonus +300 XP.',
          'xp_awarded': 300,
          'role': 'keyHolder',
        },
      });
    }
    if (path == '/api/gamification/progress') {
      return json({
        'data': {'total_xp': totalXp, 'weekly_xp': 200},
      });
    }
    return json({'message': 'not found'}, 404);
  });
}

Future<(ProviderContainer, _FakeEventServer)> _signedIn() async {
  SharedPreferences.setMockInitialValues({});
  final server = _FakeEventServer();
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: server.client, baseUrl: 'http://fake.local'),
      ),
    ],
  );
  addTearDown(container.dispose);
  final sub = container.listen(eventViewModelProvider, (_, _) {});
  addTearDown(sub.close);
  await container.read(sessionProvider.future);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
  await container.read(eventViewModelProvider.notifier).refreshFromServer();
  return (container, server);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signed in, the running event comes from the server', () async {
    final (container, _) = await _signedIn();
    final state = container.read(eventViewModelProvider);

    expect(state.isServerBacked, isTrue);
    expect(state.serverEventId, '8');
    expect(state.activeBabak.title, 'Festival Candi');
    expect(state.activeBabak.rewardXp, 240);
    expect(state.activeBabak.keyHolderBonusXp, 300);
    expect(state.activeBabak.grandPrize.title, 'Tiket Komodo');
    expect(state.locations.map((l) => l.name), ['Candi Pawon', 'Candi Mendut']);
    expect(state.locations.first.latitude, -7.606128);
    expect(state.totalDestinations, 2);
    expect(state.userProgressText, '0/2 kunci');
    expect(state.eventEndsAt, _FakeEventServer._endUtc.toLocal());
    expect(state.leaderboard.single.name, 'Ana Putri');
  });

  test(
    'claimKey sends the code with the position and shows server XP',
    () async {
      final (container, server) = await _signedIn();
      container
          .read(userProgressProvider.notifier)
          .applyCheckInXp(awarded: 0, newTotalXp: 3600);
      container
          .read(userLocationProvider.notifier)
          .simulateAt(-7.606200, 110.219600);

      final result = await container
          .read(eventViewModelProvider.notifier)
          .claimKey('11', 'ck01a');

      expect(result.status, EventValidationStatus.success);
      expect(result.xpAwarded, 120);
      final body = jsonDecode(
        server.requests
            .singleWhere((r) => r.url.path == '/api/events/validate-code')
            .body,
      ) as Map<String, dynamic>;
      expect(body['location_id'], 11);
      expect(body['code'], 'ck01a');
      expect(body['latitude'], -7.6062);
      expect(body['accuracy_m'], UserLocationState.demoAccuracyMeters);

      final state = container.read(eventViewModelProvider);
      expect(state.locations.first.status, EventKeyStatus.claimed);
      expect(state.userKeysCount, 1);
      expect(state.leaderboard.last.isCurrentUser, isTrue);
      expect(state.leaderboard.last.name, 'Kamu');
      expect(container.read(userProgressProvider).totalXp, 3720);
      expect(
        container.read(eventViewModelProvider.notifier).getUserRole(),
        EventParticipantRole.keyHolder,
      );
    },
  );

  test('claimBonus asks the server and adds no local XP of its own', () async {
    final (container, server) = await _signedIn();
    container
        .read(userProgressProvider.notifier)
        .applyCheckInXp(awarded: 0, newTotalXp: 3600);

    final result = await container
        .read(eventViewModelProvider.notifier)
        .claimBonus();

    expect(result.isSuccess, isTrue);
    expect(result.xpAwarded, 300);
    expect(result.role, EventParticipantRole.keyHolder);
    // 3600 + 300 comes from the server progress, not a local addXp.
    expect(container.read(userProgressProvider).totalXp, 3900);
    expect(
      server.requests.any((r) => r.url.path == '/api/events/8/claim-bonus'),
      isTrue,
    );
  });

  test('signed out, no offline demo event is shown', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(sessionProvider.future);

    final state = container.read(eventViewModelProvider);
    expect(state.isServerBacked, isFalse);
    expect(state.locations, isEmpty);
  });
}
