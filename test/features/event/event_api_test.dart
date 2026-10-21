import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/event/data/repositories/event_remote_repository.dart';
import 'package:viaja_app/features/event/data/repositories/event_repository.dart';
import 'package:viaja_app/features/event/data/services/event_api_service.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

class MockHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;

  MockHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }
}

void main() {
  group('EventApiService', () {
    test('getEvents sends GET request with status parameter', () async {
      late Uri capturedUri;
      late String capturedMethod;

      final mockClient = MockHttpClient((request) async {
        capturedUri = request.url;
        capturedMethod = request.method;
        return http.Response(
          jsonEncode({
            'message': 'Success',
            'data': [
              {
                'id': 1,
                'title': 'Festival Candi Nusantara',
                'description': 'Event berburu kode di candi-candi bersejarah',
                'start_time': '2026-10-14 08:00:00',
                'end_time': '2026-10-20 20:00:00',
                'time_limit_seconds': 561600,
                'code': 'EVT1A2',
                'grand_prize_name': 'Tiket Liburan ke Raja Ampat',
                'event_destinations': [
                  {
                    'id': 1,
                    'event_id': 1,
                    'destination_id': 1,
                    'points': 100,
                    'key_clue': 'Cari plakat di stupa utama',
                    'code': 'BORO01',
                  },
                ],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);

      final events = await service.getEvents(status: 'active');

      expect(capturedMethod, equals('GET'));
      expect(capturedUri.path, equals('/api/events'));
      expect(capturedUri.queryParameters['status'], equals('active'));
      expect(events.length, equals(1));
      expect(events.first.title, equals('Festival Candi Nusantara'));
      expect(events.first.roundTitle, equals('EVT1A2'));
      expect(
        events.first.grandPrize.title,
        equals('Tiket Liburan ke Raja Ampat'),
      );
    });

    test(
      'getActiveEvent sends GET to active endpoint and parses EventBabak',
      () async {
        late Uri capturedUri;
        late String capturedMethod;

        final mockClient = MockHttpClient((request) async {
          capturedUri = request.url;
          capturedMethod = request.method;
          return http.Response(
            jsonEncode({
              'message': 'Success',
              'data': {
                'id': 1,
                'title': 'Festival Candi Nusantara',
                'is_active': true,
                'start_time': '2026-10-14 08:00:00',
                'end_time': '2026-10-20 20:00:00',
                'code': 'EVT1A2',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        final event = await service.getActiveEvent();

        expect(capturedMethod, equals('GET'));
        expect(capturedUri.path, equals('/api/events/active'));
        expect(event.title, equals('Festival Candi Nusantara'));
        expect(event.roundTitle, equals('EVT1A2'));
        expect(event.status, equals(EventStatus.active));
      },
    );

    test('getEventDetail sends GET to event detail endpoint', () async {
      late Uri capturedUri;

      final mockClient = MockHttpClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'message': 'Success',
            'data': {
              'id': 1,
              'title': 'Festival Candi Nusantara',
              'is_active': true,
              'my_progress': {
                'claimed_count': 1,
                'total_checkpoints': 3,
                'total_points': 100,
                'claimed_destination_ids': [1],
                'is_completed': false,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);

      final detail = await service.getEventDetail('1');

      expect(capturedUri.path, equals('/api/events/1'));
      expect(detail['id'], equals(1));
      expect(detail['title'], equals('Festival Candi Nusantara'));
      expect(detail['my_progress']['claimed_count'], equals(1));
    });

    test(
      'collectCheckpointCode sends POST with body and parses response',
      () async {
        late Uri capturedUri;
        late String capturedMethod;
        late String capturedBody;

        final mockClient = MockHttpClient((request) async {
          capturedUri = request.url;
          capturedMethod = request.method;
          if (request is http.Request) {
            capturedBody = request.body;
          }
          return http.Response(
            jsonEncode({
              'message': 'Berhasil mengklaim checkpoint event!',
              'data': {
                'claim_id': 1,
                'event_id': 1,
                'event_title': 'Festival Candi Nusantara',
                'destination': {
                  'id': 1,
                  'name': 'Candi Borobudur',
                  'city': 'Magelang',
                },
                'points_earned': 100,
                'total_user_points': 100,
                'collected_count': 1,
                'total_checkpoints': 2,
                'claimed_at': '2026-10-14T09:15:00.000000Z',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        final result = await service.collectCheckpointCode('1', 'BORO01');

        expect(capturedMethod, equals('POST'));
        expect(capturedUri.path, equals('/api/events/1/collect'));
        expect(jsonDecode(capturedBody), equals({'code': 'BORO01'}));
        expect(result.claimId, equals(1));
        expect(result.destinationName, equals('Candi Borobudur'));
        expect(result.pointsEarned, equals(100));
        expect(result.collectedCount, equals(1));
      },
    );

    test(
      'collectCheckpointCode throws ApiException on 422 already claimed error',
      () async {
        final mockClient = MockHttpClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 422,
              'error': 'Event checkpoint ini sudah pernah Anda klaim. Setiap kode hanya dapat digunakan satu kali.',
            }),
            422,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        expect(
          () => service.collectCheckpointCode('1', 'BORO01'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.message,
              'message',
              contains('sudah pernah Anda klaim'),
            ),
          ),
        );
      },
    );

    test(
      'collectCheckpointCode throws ApiException on 422 event ended',
      () async {
        final mockClient = MockHttpClient((request) async {
          return http.Response(
            jsonEncode({'status': 422, 'error': 'Event sudah berakhir.'}),
            422,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        expect(
          () => service.collectCheckpointCode('1', 'BORO01'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.statusCode,
              'statusCode',
              equals(422),
            ),
          ),
        );
      },
    );

    test(
      'getEventLeaderboard sends GET to event leaderboard endpoint',
      () async {
        late Uri capturedUri;

        final mockClient = MockHttpClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'message': 'Leaderboard event berhasil dimuat.',
              'data': {
                'event': {
                  'id': 1,
                  'title': 'Festival Candi Nusantara',
                  'start_time': '2026-10-14 08:00:00',
                  'end_time': '2026-10-20 20:00:00',
                  'is_active': true,
                  'grand_prize_name': 'Tiket Liburan ke Labuan Bajo',
                  'total_checkpoints': 2,
                },
                'total_participants': 2,
                'leaderboard': [
                  {
                    'rank': 1,
                    'user_id': 5,
                    'name': 'Champion User',
                    'email': 'champion@example.com',
                    'total_points': 180,
                    'collected_count': 2,
                    'last_collected_at': '2026-10-14 10:20:00',
                  },
                  {
                    'rank': 2,
                    'user_id': 3,
                    'name': 'Runner-up User',
                    'email': 'runnerup@example.com',
                    'total_points': 100,
                    'collected_count': 1,
                    'last_collected_at': '2026-10-14 09:40:00',
                  },
                ],
                'my_rank': {
                  'rank': 2,
                  'user_id': 3,
                  'name': 'Runner-up User',
                  'email': 'runnerup@example.com',
                  'total_points': 100,
                  'collected_count': 1,
                  'last_collected_at': '2026-10-14 09:40:00',
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        final response = await service.getEventLeaderboard('1', limit: 20);

        expect(capturedUri.path, equals('/api/events/1/leaderboard'));
        expect(capturedUri.queryParameters['limit'], equals('20'));
        expect(response.totalParticipants, equals(2));
        expect(response.leaderboard.length, equals(2));
        expect(response.leaderboard[0].name, equals('Champion User'));
        expect(response.leaderboard[0].initials, equals('CU'));
        expect(response.leaderboard[0].keysCount, equals(2));
        expect(response.myRank?.name, equals('Runner-up User'));
        expect(response.myRank?.isCurrentUser, isTrue);
      },
    );

    test(
      'getActiveEventLeaderboard sends GET to active leaderboard endpoint',
      () async {
        late Uri capturedUri;

        final mockClient = MockHttpClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'message': 'Leaderboard event berhasil dimuat.',
              'data': {
                'event': {'id': 1, 'title': 'Festival Candi Nusantara'},
                'total_participants': 0,
                'leaderboard': [],
                'my_rank': null,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        final response = await service.getActiveEventLeaderboard(limit: 10);

        expect(capturedUri.path, equals('/api/events/leaderboard'));
        expect(capturedUri.queryParameters['limit'], equals('10'));
        expect(response.leaderboard, isEmpty);
        expect(response.myRank, isNull);
      },
    );

    test(
      'submitCode translates API responses and errors to EventValidationResult',
      () async {
        var callCount = 0;
        final mockClient = MockHttpClient((request) async {
          callCount++;
          if (callCount == 1) {
            return http.Response(
              jsonEncode({
                'message': 'Berhasil mengklaim checkpoint event!',
                'data': {
                  'destination': {'name': 'Candi Borobudur'},
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          } else if (callCount == 2) {
            return http.Response(
              jsonEncode({
                'status': 422,
                'error': 'Event checkpoint ini sudah pernah Anda klaim.',
              }),
              422,
              headers: {'content-type': 'application/json'},
            );
          } else if (callCount == 3) {
            return http.Response(
              jsonEncode({'status': 422, 'error': 'Event sudah berakhir.'}),
              422,
              headers: {'content-type': 'application/json'},
            );
          } else {
            return http.Response(
              jsonEncode({
                'status': 422,
                'error': 'Kode event harus 6 karakter.',
              }),
              422,
              headers: {'content-type': 'application/json'},
            );
          }
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);

        final res1 = await service.submitCode('1', 'BORO01');
        expect(res1.status, equals(EventValidationStatus.success));
        expect(res1.locationName, equals('Candi Borobudur'));

        final res2 = await service.submitCode('1', 'BORO01');
        expect(res2.status, equals(EventValidationStatus.alreadyClaimed));

        final res3 = await service.submitCode('1', 'BORO01');
        expect(res3.status, equals(EventValidationStatus.eventEnded));

        final res4 = await service.submitCode('1', 'INV');
        expect(res4.status, equals(EventValidationStatus.invalidCode));
      },
    );
  });

  group('EventRemoteRepository', () {
    test('initializes with fallback and provides synchronous data', () {
      final mockClient = MockHttpClient((request) async {
        return http.Response('{}', 200);
      });
      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      expect(repo.getActiveEvent().title, isNotEmpty);
      expect(repo.getLocations().length, equals(3));
      expect(repo.getLeaderboard(), isNotEmpty);
      expect(repo.getCurrentUserEntry().name, equals('Kamu'));
      expect(repo.getLocationById('kawah_ijen'), isNotNull);
    });

    test(
      'fetchActiveEvent updates cache from API and falls back on error',
      () async {
        var shouldFail = false;
        final mockClient = MockHttpClient((request) async {
          if (shouldFail) {
            return http.Response('Internal Error', 500);
          }
          return http.Response(
            jsonEncode({
              'message': 'Success',
              'data': {
                'id': 2,
                'title': 'Jelajah Puncak Semeru',
                'is_active': true,
                'code': 'SMR002',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);
        final repo = EventRemoteRepository(service);

        final updated = await repo.fetchActiveEvent();
        expect(updated.title, equals('Jelajah Puncak Semeru'));
        expect(repo.getActiveEvent().title, equals('Jelajah Puncak Semeru'));

        shouldFail = true;
        final fallbackEvent = await repo.fetchActiveEvent();
        expect(fallbackEvent.title, equals('Jelajah Puncak Semeru'));
      },
    );

    test('fetchLeaderboard updates cache and current user entry', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'Success',
            'data': {
              'total_participants': 1,
              'leaderboard': [
                {
                  'rank': 1,
                  'user_id': 99,
                  'name': 'Pendaki Sejati',
                  'collected_count': 3,
                },
              ],
              'my_rank': {
                'rank': 1,
                'user_id': 99,
                'name': 'Pendaki Sejati',
                'collected_count': 3,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      final leaderboard = await repo.fetchLeaderboard(eventId: '1');
      expect(leaderboard.length, equals(1));
      expect(leaderboard.first.name, equals('Pendaki Sejati'));
      expect(repo.getCurrentUserEntry().name, equals('Pendaki Sejati'));
      expect(repo.getCurrentUserEntry().keysCount, equals(3));
    });

    test('fetchEventDetail retrieves event detail map', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'Success',
            'data': {
              'id': 1,
              'title': 'Festival Candi Nusantara',
              'is_active': true,
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      final detail = await repo.fetchEventDetail('1');
      expect(detail['title'], equals('Festival Candi Nusantara'));
    });

    test(
      'submitCode marks checkpoint claimed and updates current user in cache',
      () async {
        final mockClient = MockHttpClient((request) async {
          return http.Response(
            jsonEncode({
              'message': 'Berhasil mengklaim checkpoint event!',
              'data': {
                'claim_id': 10,
                'event_id': 1,
                'destination': {'id': 1, 'name': 'Candi Borobudur'},
                'points_earned': 100,
                'collected_count': 1,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);
        final repo = EventRemoteRepository(service);

        final initialKeys = repo.getCurrentUserEntry().keysCount;
        final result = await repo.submitCode(
          code: 'BORO01',
          locationId: 'candi_borobudur',
        );

        expect(result.status, equals(EventValidationStatus.success));
        expect(repo.getCurrentUserEntry().keysCount, equals(initialKeys + 1));
        final location = repo.getLocationById('candi_borobudur');
        expect(location?.status, equals(EventKeyStatus.claimed));
      },
    );

    test(
      'submitCode falls back gracefully to local validation on network error',
      () async {
        final mockClient = MockHttpClient((request) async {
          throw http.ClientException('Network unreachable');
        });

        final apiClient = ApiClient(client: mockClient);
        final service = EventApiService(apiClient);
        final repo = EventRemoteRepository(service);

        final result = await repo.submitCode(
          code: 'BORO03',
          locationId: 'candi_borobudur',
        );

        expect(result.status, equals(EventValidationStatus.success));
      },
    );

    test('validateCode and simulateQrScan delegate and update local cache', () {
      final mockClient = MockHttpClient((request) async {
        return http.Response('{}', 200);
      });
      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      final res1 = repo.validateCode('candi_borobudur', 'BORO03');
      expect(res1.status, equals(EventValidationStatus.success));
      expect(
        repo.getLocationById('candi_borobudur')?.status,
        equals(EventKeyStatus.claimed),
      );

      final res2 = repo.simulateQrScan('kawah_ijen');
      expect(res2.status, equals(EventValidationStatus.success));
      expect(
        repo.getLocationById('kawah_ijen')?.status,
        equals(EventKeyStatus.claimed),
      );
    });

    test('applyScenario and resetEvent update cached states properly', () {
      final mockClient = MockHttpClient((request) async {
        return http.Response('{}', 200);
      });
      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      repo.applyScenario(EventDemoScenario.tigaKunci);
      expect(repo.currentScenario, equals(EventDemoScenario.tigaKunci));
      expect(repo.getCurrentUserEntry().keysCount, equals(3));

      repo.resetEvent();
      expect(repo.currentScenario, equals(EventDemoScenario.awal));
      expect(repo.getCurrentUserEntry().keysCount, equals(0));
    });

    test('testing setters modify test state', () {
      final mockClient = MockHttpClient((request) async {
        return http.Response('{}', 200);
      });
      final apiClient = ApiClient(client: mockClient);
      final service = EventApiService(apiClient);
      final repo = EventRemoteRepository(service);

      repo.setEventStatusForTesting(EventStatus.completed);
      expect(repo.getActiveEvent().status, equals(EventStatus.completed));

      final testDate = DateTime(2026, 12, 1);
      repo.setDemoNow(testDate);
      expect(repo.demoNow, equals(testDate));

      repo.setLeaderboardForTesting(const []);
      expect(repo.getLeaderboard(), isEmpty);
    });
  });

  group('Riverpod Providers', () {
    test(
      'eventApiServiceProvider and eventRemoteRepositoryProvider resolve',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final apiService = container.read(eventApiServiceProvider);
        expect(apiService, isA<EventApiService>());

        final remoteRepo = container.read(eventRemoteRepositoryProvider);
        expect(remoteRepo, isA<EventRemoteRepository>());
        expect(remoteRepo, isA<EventRepository>());
      },
    );
  });
}
