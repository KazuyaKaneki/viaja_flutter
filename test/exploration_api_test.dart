import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_remote_repository.dart';
import 'package:viaja_app/features/exploration/data/services/exploration_api_service.dart';

class MockHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) _handler;

  MockHttpClient(this._handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  group('ExplorationApiService Tests', () {
    test(
        'getCurrentWaypoint successfully calls GET /api/missions/{mission}/steps/current and parses response',
        () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.method, equals('GET'));
        expect(
          request.url.path,
          equals('/api/missions/mgl-borobudur-challenge/steps/current'),
        );
        expect(request.url.queryParameters['user_id'], equals('1'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseBody = jsonEncode({
          'success': true,
          'message': 'Waypoint aktif ditemukan',
          'data': {
            'mission': {
              'id': 1,
              'badge_title': 'Tantangan Borobudur',
              'difficulty': 'Tingkat Sedang',
              'estimated_duration_mins': 80,
              'completed_steps': 0,
              'total_steps': 5,
              'accumulated_xp': 0,
              'status': 'in_progress',
            },
            'current_step': {
              'id': 101,
              'step_number': 1,
              'title': 'Gerbang Utama',
              'location_description': 'Pintu gerbang masuk kompleks Borobudur',
              'type': 'ar_scan',
              'geofence': {
                'target_latitude': -7.607874,
                'target_longitude': 110.205500,
                'radius_meters': 50.0,
              },
              'target_identification': 'Plakat Gerbang Utama',
              'xp_reward': 240,
              'instruction_text': 'Arahkan kamera ke plakat QR gerbang utama',
            },
          },
        });

        return http.Response(
          responseBody,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final apiService = ExplorationApiService(apiClient);

      final result = await apiService.getCurrentWaypoint(
        'mgl-borobudur-challenge',
        userId: 1,
      );

      expect(result.success, isTrue);
      expect(result.message, equals('Waypoint aktif ditemukan'));
      expect(result.mission, isNotNull);
      expect(result.mission?.badgeTitle, equals('Tantangan Borobudur'));
      expect(result.mission?.totalSteps, equals(5));
      expect(result.mission?.completedSteps, equals(0));

      expect(result.currentStep, isNotNull);
      expect(result.currentStep?.id, equals(101));
      expect(result.currentStep?.stepNumber, equals(1));
      expect(result.currentStep?.title, equals('Gerbang Utama'));
      expect(result.currentStep?.xpReward, equals(240));
      expect(result.currentStep?.geofence, isNotNull);
      expect(result.currentStep?.geofence?.targetLatitude, equals(-7.607874));
      expect(result.currentStep?.geofence?.targetLongitude, equals(110.205500));
      expect(result.currentStep?.geofence?.radiusMeters, equals(50.0));

      final domainTask = result.toDomainTask(missionId: 'mgl-borobudur-challenge');
      expect(domainTask.number, equals(1));
      expect(domainTask.title, equals('Gerbang Utama'));
      expect(domainTask.xpReward, equals(240));
      expect(domainTask.latitude, equals(-7.607874));
      expect(domainTask.longitude, equals(110.205500));
      expect(domainTask.isLastWaypoint, isFalse);
    });

    test(
        'verifyWaypoint successfully calls POST /api/missions/{mission}/steps/verify with correct payload and parses response',
        () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.method, equals('POST'));
        expect(
          request.url.path,
          equals('/api/missions/mgl-borobudur-challenge/steps/verify'),
        );
        expect(request.headers['Content-Type'], contains('application/json'));

        final body = jsonDecode((request as http.Request).body) as Map<String, dynamic>;
        expect(body['user_id'], equals(1));
        expect(body['step_id'], equals(101));
        expect(body['qr_payload_hash'], equals('hash_borobudur_01'));
        expect(body['user_latitude'], equals(-7.607874));
        expect(body['user_longitude'], equals(110.205500));

        final responseBody = jsonEncode({
          'success': true,
          'message': 'Waypoint berhasil diverifikasi!',
          'data': {
            'step_id': 101,
            'completed': true,
            'accumulated_xp': 240,
            'xp_earned': 240,
            'is_mission_completed': false,
            'badge_unlocked': null,
            'next_step': {
              'step_number': 2,
              'title': 'Relief Barat',
            },
          },
        });

        return http.Response(
          responseBody,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final apiService = ExplorationApiService(apiClient);

      final result = await apiService.verifyWaypoint(
        'mgl-borobudur-challenge',
        userId: 1,
        stepId: 101,
        qrHash: 'hash_borobudur_01',
        latitude: -7.607874,
        longitude: 110.205500,
      );

      expect(result.success, isTrue);
      expect(result.message, equals('Waypoint berhasil diverifikasi!'));
      expect(result.stepId, equals(101));
      expect(result.isCompleted, isTrue);
      expect(result.accumulatedXp, equals(240));
      expect(result.xpEarned, equals(240));
      expect(result.isMissionCompleted, isFalse);
    });

    test(
        'verifyWaypoint handles HTTP 422 geofence radius mismatch and throws ApiException with descriptive message',
        () async {
      final mockClient = MockHttpClient((request) async {
        final errorBody = jsonEncode({
          'message':
              'Anda berada di luar radius geofence waypoint (jarak saat ini: 185m, batas maksimal: 50m).',
          'errors': {
            'location': [
              'Koordinat pengguna berada di luar radius validasi geofence.'
            ]
          }
        });

        return http.Response(
          errorBody,
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final apiService = ExplorationApiService(apiClient);

      expect(
        () => apiService.verifyWaypoint(
          'mgl-borobudur-challenge',
          userId: 1,
          stepId: 101,
          qrHash: 'hash_borobudur_01',
          latitude: -7.615000,
          longitude: 110.210000,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having(
                (e) => e.message,
                'message',
                contains('luar radius geofence'),
              ),
        ),
      );
    });

    test('getDestinations calls GET /api/destinations with pagination params',
        () async {
      final mockClient = MockHttpClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/destinations'));
        expect(request.url.queryParameters['page'], equals('2'));
        expect(request.url.queryParameters['per_page'], equals('10'));

        final responseBody = jsonEncode({
          'data': [
            {'id': 1, 'name': 'Candi Borobudur'},
            {'id': 2, 'name': 'Candi Pawon'},
          ],
          'meta': {
            'current_page': 2,
            'per_page': 10,
            'total': 25,
          }
        });

        return http.Response(
          responseBody,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final apiService = ExplorationApiService(apiClient);

      final response = await apiService.getDestinations(page: 2, perPage: 10);
      expect(response, isA<Map<String, dynamic>>());
      final map = response as Map<String, dynamic>;
      expect(map['data'], isA<List>());
      expect((map['data'] as List).length, equals(2));
    });
  });

  group('ExplorationRemoteRepository Tests', () {
    test(
        'ExplorationRemoteRepository delegates remote calls and fallback queries correctly',
        () async {
      final mockClient = MockHttpClient((request) async {
        final responseBody = jsonEncode({
          'success': true,
          'message': 'OK',
          'data': {
            'step_id': 101,
            'completed': true,
            'accumulated_xp': 500,
            'xp_earned': 100,
            'is_mission_completed': true,
            'badge_unlocked': 'Penakluk Borobudur',
          }
        });

        return http.Response(
          responseBody,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final apiService = ExplorationApiService(apiClient);
      final repository = ExplorationRemoteRepository(apiService: apiService);

      final verifyResult = await repository.verifyWaypoint(
        'mgl-borobudur-challenge',
        userId: 1,
        stepId: 101,
        qrHash: 'test_hash',
        latitude: -7.607874,
        longitude: 110.205500,
      );

      expect(verifyResult.isCompleted, isTrue);
      expect(verifyResult.isMissionCompleted, isTrue);
      expect(verifyResult.badgeUnlocked, equals('Penakluk Borobudur'));

      final destinations = repository.getAllDestinations();
      expect(destinations.length, equals(8));
      expect(destinations.first.name, equals('Candi Borobudur'));

      final waypoints = repository.getMissionWaypoints('mgl-borobudur-challenge');
      expect(waypoints.length, equals(5));
      expect(waypoints.first.title, equals('Gerbang Utama'));
    });
  });
}
