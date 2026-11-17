import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

http.Response _json(int status, Map<String, dynamic> body) =>
    http.Response(jsonEncode(body), status);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Deduplicated 401 verification policy (C-003 / D16)', () {
    test(
      'concurrent 401 responses probe /api/me/profile only once and keep session when probe returns 200',
      () async {
        var profileProbes = 0;
        final client = ApiClient(
          baseUrl: 'http://api.test',
          client: MockClient((request) async {
            if (request.url.path == '/api/me/profile') {
              profileProbes++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              return _json(200, {'data': {'id': 1}});
            }
            return _json(401, {'message': 'Unauthorized'});
          }),
        );

        final container = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(client),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

        await Future.wait([
          expectLater(client.get('/api/posts'), throwsA(isA<ApiException>())),
          expectLater(client.get('/api/events'), throwsA(isA<ApiException>())),
          expectLater(client.get('/api/stories'), throwsA(isA<ApiException>())),
        ]);

        expect(profileProbes, 1);
        final session = container.read(sessionProvider).value!;
        expect(session.isLoggedIn, isTrue);
        expect(session.wasExpired, isFalse);
        expect(client.authToken, 'token-budi@viaja.id');
      },
    );

    test(
      'concurrent 401 responses probe /api/me/profile once and expire session when probe returns 401',
      () async {
        var profileProbes = 0;
        final client = ApiClient(
          baseUrl: 'http://api.test',
          client: MockClient((request) async {
            if (request.url.path == '/api/me/profile') {
              profileProbes++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              return _json(401, {'message': 'Unauthenticated.'});
            }
            return _json(401, {'message': 'Unauthenticated.'});
          }),
        );

        final container = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(client),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

        await Future.wait([
          expectLater(client.get('/api/posts'), throwsA(isA<ApiException>())),
          expectLater(client.get('/api/events'), throwsA(isA<ApiException>())),
        ]);

        expect(profileProbes, 1);
        final session = container.read(sessionProvider).value!;
        expect(session.isLoggedIn, isFalse);
        expect(session.wasExpired, isTrue);
        expect(client.authToken, isNull);
      },
    );

    test(
      '401 directly on /api/me/profile expires session without sending a second probe',
      () async {
        var profileCalls = 0;
        final client = ApiClient(
          baseUrl: 'http://api.test',
          client: MockClient((request) async {
            if (request.url.path == '/api/me/profile') {
              profileCalls++;
            }
            return _json(401, {'message': 'Unauthenticated.'});
          }),
        );

        final container = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(client),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

        await expectLater(
          client.get('/api/me/profile'),
          throwsA(isA<ApiException>()),
        );

        expect(profileCalls, 1);
        final session = container.read(sessionProvider).value!;
        expect(session.isLoggedIn, isFalse);
        expect(session.wasExpired, isTrue);
      },
    );

    test('401 on /api/auth/login never probes /api/me/profile or expires session', () async {
      var profileProbes = 0;
      final client = ApiClient(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          if (request.url.path == '/api/me/profile') {
            profileProbes++;
          }
          return _json(401, {'message': 'Invalid credentials'});
        }),
      );

      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(client),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

      await expectLater(
        client.post('/api/auth/login', body: {'email': 'a', 'password': 'b'}),
        throwsA(isA<ApiException>()),
      );

      expect(profileProbes, 0);
      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isTrue);
      expect(session.wasExpired, isFalse);
    });

    test('network failure during /api/me/profile probe does not expire session', () async {
      final client = ApiClient(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          if (request.url.path == '/api/me/profile') {
            throw http.ClientException('offline');
          }
          return _json(401, {'message': 'Unauthenticated.'});
        }),
      );

      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(client),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

      await expectLater(
        client.get('/api/posts'),
        throwsA(isA<ApiException>()),
      );

      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isTrue);
      expect(session.wasExpired, isFalse);
    });
  });
}
