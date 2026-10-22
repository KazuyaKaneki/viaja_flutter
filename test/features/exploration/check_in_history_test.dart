import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/check_in_repository.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

const _pawonServer = RemoteDestination(
  id: 16,
  name: 'Candi Pawon',
  categoryName: 'Budaya & Candi',
  latitude: -7.606128,
  longitude: 110.219560,
);

const _prambananServer = RemoteDestination(
  id: 3,
  name: 'Candi Prambanan',
  categoryName: 'Budaya & Candi',
  latitude: -7.752,
  longitude: 110.4915,
);

Map<String, dynamic> _historyBody() => {
  'data': {
    'date': '2026-10-22',
    'check_ins': [
      {
        'destination_id': 16,
        'destination_name': 'Candi Pawon',
        'first_checked_in_at': '2026-10-22T06:42:34+00:00',
        'check_in_count': 2,
        'xp_awarded': 200,
      },
      {
        'destination_id': 3,
        'destination_name': 'Candi Prambanan',
        'first_checked_in_at': '2026-10-22T01:05:00+00:00',
        'check_in_count': 1,
        'xp_awarded': 0,
      },
      {
        'destination_id': 999,
        'destination_name': 'Tidak dikenal',
        'first_checked_in_at': '2026-10-22T02:00:00+00:00',
        'check_in_count': 1,
        'xp_awarded': 150,
      },
    ],
  },
  'message': 'Check-ins retrieved successfully',
};

void main() {
  test('CheckInHistoryEntry parses the server row and shows WIB time', () {
    final entry = CheckInHistoryEntry.fromJson(
      (_historyBody()['data']['check_ins'] as List).first,
    );
    expect(entry.destinationServerId, 16);
    expect(entry.checkInCount, 2);
    expect(entry.xpAwarded, 200);
    expect(entry.wibTimeLabel, '13:42');
  });

  test('CheckInRepository.fetchToday reads the check-ins list', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/gamification/check-ins');
      return http.Response(jsonEncode(_historyBody()), 200);
    });
    final entries = await CheckInRepository(
      ApiClient(client: client, baseUrl: 'http://fake.local'),
    ).fetchToday();
    expect(entries.map((e) => e.destinationServerId), [16, 3, 999]);
  });

  test('DestinationOverlay.localIdForServerId', () {
    final overlay = DestinationOverlay.build([_pawonServer, _prambananServer]);
    expect(overlay.localIdForServerId(16), DestinationCatalog.candiPawonId);
    expect(overlay.localIdForServerId(3), 'srv-3');
    expect(overlay.localIdForServerId(999), isNull);
  });

  group('CheckedInDestinationsNotifier', () {
    test('restoreFromServer replaces local state with server rows', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(checkedInDestinationsProvider.notifier);
      notifier.checkIn('lawang-sewu', time: '08:00');

      final entries = [
        for (final row in _historyBody()['data']['check_ins'] as List)
          CheckInHistoryEntry.fromJson(row as Map<String, dynamic>),
      ];
      notifier.restoreFromServer(
        entries,
        DestinationOverlay.build([_pawonServer, _prambananServer]),
      );

      expect(container.read(checkedInDestinationsProvider), {
        DestinationCatalog.candiPawonId: '13:42',
        'srv-3': '08:05',
      });
      expect(container.read(checkInXpAwardedProvider), {
        DestinationCatalog.candiPawonId: 200,
        'srv-3': 0,
      });
    });

    test('logout forgets the check-ins', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
      final notifier = container.read(checkedInDestinationsProvider.notifier);
      notifier.checkIn(DestinationCatalog.candiPawonId, time: '13:42');
      container
          .read(checkInXpAwardedProvider.notifier)
          .record(DestinationCatalog.candiPawonId, 200);

      await container.read(sessionProvider.notifier).signOut();

      expect(container.read(checkedInDestinationsProvider), isEmpty);
      expect(container.read(checkInXpAwardedProvider), isEmpty);
    });
  });

  test('account sync restores today\'s check-ins after sign in', () async {
    SharedPreferences.setMockInitialValues({});
    final client = MockClient((request) async {
      switch (request.url.path) {
        case '/api/me/profile':
          return http.Response(
            jsonEncode({
              'data': {
                'id': '3',
                'name': 'Viaja Explorer',
                'username': 'viajaexplorer',
                'email': 'user@viaja.com',
                'xp': 3600,
              },
            }),
            200,
          );
        case '/api/gamification/progress':
          return http.Response(
            jsonEncode({
              'data': {'total_xp': 3600, 'weekly_xp': 200},
            }),
            200,
          );
        case '/api/destinations':
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 16,
                  'name': 'Candi Pawon',
                  'category': {'name': 'Budaya & Candi'},
                  'latitude': -7.606128,
                  'longitude': 110.21956,
                },
              ],
              'last_page': 1,
            }),
            200,
          );
        case '/api/gamification/check-ins':
          return http.Response(jsonEncode(_historyBody()), 200);
      }
      return http.Response('{}', 404);
    });
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        apiClientProvider.overrideWithValue(
          ApiClient(client: client, baseUrl: 'http://fake.local'),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(sessionProvider.future);
    container.read(accountSyncProvider);

    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    expect(container.read(checkedInDestinationsProvider), {
      DestinationCatalog.candiPawonId: '13:42',
    });
    expect(
      container.read(checkInXpAwardedProvider)[DestinationCatalog.candiPawonId],
      200,
    );
  });
}
