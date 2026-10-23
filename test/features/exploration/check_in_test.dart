import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/check_in_repository.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_check_in_gateway.dart';
import '../../helpers/fake_location_service.dart';

const _serverId = 16;

final ExplorationDestination _pawon = const ExplorationRepositoryImpl()
    .getDestinationById(DestinationCatalog.candiPawonId)!
    .copyWith(serverId: _serverId, checkInRadiusMeters: 100);

LocationFix _fixAtPawon({double accuracy = 8, bool isMocked = false}) {
  return FakeLocationService.gpsFix(
    latitude: _pawon.latitude,
    longitude: _pawon.longitude,
    accuracy: accuracy,
    isMocked: isMocked,
  );
}

Map<String, dynamic> _successBody({int xp = 200, int total = 3750}) => {
  'data': {
    'destination_name': 'Candi Pawon',
    'xp_awarded': xp,
    'new_total_xp': total,
    'check_in_time': '2026-10-22T02:12:30+00:00',
    'distance_m': 12,
    'accuracy_m': 8,
    'already_awarded_today': false,
  },
  'message': 'Check-in berhasil di Candi Pawon! +200 XP.',
};

void main() {
  group('CheckInResult', () {
    test('parses the server response and shows the time in WIB', () {
      final result = CheckInResult.fromJson(_successBody()['data']);
      expect(result.xpAwarded, 200);
      expect(result.newTotalXp, 3750);
      expect(result.distanceMeters, 12);
      expect(result.wibTimeLabel, '09:12');
    });
  });

  group('CheckInRepository', () {
    test('posts the GPS fix and returns the result', () async {
      late Map<String, dynamic> sent;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/gamification/check-in');
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode(_successBody()), 200);
      });
      final repository = CheckInRepository(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      );

      final result = await repository.checkIn(
        destinationServerId: _serverId,
        fix: _fixAtPawon(),
      );

      expect(sent['destination_id'], _serverId);
      expect(sent['latitude'], _pawon.latitude);
      expect(sent['accuracy_m'], 8);
      expect(sent['is_mocked'], isFalse);
      expect(sent['method'], 'gps');
      expect(result.newTotalXp, 3750);
    });

    test('shows the server refusal message', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'message':
                'Kamu 347 m dari titik check-in Candi Pawon (maks 100 m).',
          }),
          422,
        ),
      );
      final repository = CheckInRepository(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      );

      expect(
        () => repository.checkIn(destinationServerId: 1, fix: _fixAtPawon()),
        throwsA(
          isA<CheckInFailure>().having(
            (f) => f.message,
            'message',
            contains('347 m'),
          ),
        ),
      );
    });

    test('maps network errors to a friendly message', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('offline'),
      );
      final repository = CheckInRepository(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      );

      expect(
        () => repository.checkIn(destinationServerId: 1, fix: _fixAtPawon()),
        throwsA(
          isA<CheckInFailure>().having(
            (f) => f.message,
            'message',
            CheckInRepository.networkErrorMessage,
          ),
        ),
      );
    });
  });

  group('ServerCheckInGateway', () {
    late List<http.Request> requests;

    Future<ProviderContainer> containerWith({
      required FakeLocationService location,
      bool signedIn = true,
    }) async {
      SharedPreferences.setMockInitialValues({});
      requests = [];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode(_successBody()), 200);
      });
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          locationServiceProvider.overrideWithValue(location),
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      if (signedIn) {
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
      }
      container.read(userLocationProvider);
      await Future<void>.delayed(Duration.zero);
      return container;
    }

    Future<String?> refusal(
      ProviderContainer container,
      ExplorationDestination d,
    ) async {
      try {
        await container.read(checkInGatewayProvider).submit(d);
        return null;
      } on CheckInFailure catch (failure) {
        return failure.message;
      }
    }

    test('requires a signed-in user', () async {
      final container = await containerWith(
        location: FakeLocationService(current: _fixAtPawon()),
        signedIn: false,
      );
      expect(
        await refusal(container, _pawon),
        ServerCheckInGateway.signInRequiredMessage,
      );
      expect(requests, isEmpty);
    });

    test('requires a destination known by the server', () async {
      final container = await containerWith(
        location: FakeLocationService(current: _fixAtPawon()),
      );
      final noServerId = const ExplorationRepositoryImpl().getDestinationById(
        DestinationCatalog.candiPawonId,
      )!;
      expect(
        await refusal(container, noServerId),
        ServerCheckInGateway.notOnServerMessage('Candi Pawon'),
      );
    });

    test(
      'refuses mocked and inaccurate locations before calling the server',
      () async {
        var container = await containerWith(
          location: FakeLocationService(current: _fixAtPawon(isMocked: true)),
        );
        expect(
          await refusal(container, _pawon),
          CheckInLocationIssue.mocked.message,
        );

        container = await containerWith(
          location: FakeLocationService(current: _fixAtPawon(accuracy: 120)),
        );
        expect(
          await refusal(container, _pawon),
          CheckInLocationIssue.inaccurate.message,
        );
        expect(requests, isEmpty);
      },
    );

    test('refuses when the user is outside the radius', () async {
      final far = FakeLocationService.gpsFix(
        latitude: _pawon.latitude + 0.003,
        longitude: _pawon.longitude,
      );
      final container = await containerWith(
        location: FakeLocationService(current: far),
      );
      final message = await refusal(container, _pawon);
      expect(
        message,
        contains('m dari titik check-in Candi Pawon (maks 100 m)'),
      );
      expect(requests, isEmpty);
    });

    test('sends the check-in when everything is valid', () async {
      final container = await containerWith(
        location: FakeLocationService(current: _fixAtPawon()),
      );
      final result = await container
          .read(checkInGatewayProvider)
          .submit(_pawon);
      expect(result.xpAwarded, 200);
      expect(requests, hasLength(1));
      expect(requests.single.headers['Authorization'], startsWith('Bearer '));
    });
  });

  group('CheckedInDestinationsNotifier.submit', () {
    test('records the WIB time and applies the server XP total', () async {
      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(_TotalXpGateway()),
        ],
      );
      addTearDown(container.dispose);

      final outcome = await container
          .read(checkedInDestinationsProvider.notifier)
          .submit(_pawon);

      expect(outcome.isSuccess, isTrue);
      expect(container.read(checkedInDestinationsProvider)[_pawon.id], '09:12');
      expect(container.read(checkInXpAwardedProvider)[_pawon.id], 200);
      final progress = container.read(userProgressProvider);
      expect(progress.totalXp, 3750);
      expect(progress.isFromServer, isTrue);
    });

    test('a refusal records nothing', () async {
      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(
            FakeCheckInGateway(failure: 'Terlalu jauh'),
          ),
        ],
      );
      addTearDown(container.dispose);
      final before = container.read(userProgressProvider).totalXp;

      final outcome = await container
          .read(checkedInDestinationsProvider.notifier)
          .submit(_pawon);

      expect(outcome.error, 'Terlalu jauh');
      expect(container.read(checkedInDestinationsProvider), isEmpty);
      expect(container.read(userProgressProvider).totalXp, before);
    });
  });
}

class _TotalXpGateway implements CheckInGateway {
  @override
  Future<CheckInResult> submit(
    ExplorationDestination destination, {
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  }) async {
    return CheckInResult.fromJson(_successBody()['data']);
  }
}
