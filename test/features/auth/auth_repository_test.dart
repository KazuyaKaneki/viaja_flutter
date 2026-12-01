import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

http.Response _json(int status, Map<String, dynamic> body) =>
    http.Response(jsonEncode(body), status);

ApiClient _client(MockClientHandler handler) =>
    ApiClient(client: MockClient(handler), baseUrl: 'http://api.test');

void main() {
  group('AuthRepository', () {
    test('login posts credentials and parses the token response', () async {
      late http.Request captured;
      final repository = AuthRepository(
        _client((request) async {
          captured = request;
          return _json(200, {
            'data': {
              'access_token': 'abc123',
              'token_type': 'Bearer',
              'user': {
                'id': '7',
                'name': 'Viaja Explorer',
                'email': 'user@viaja.com',
                'role': 'user',
              },
            },
            'message': 'Authenticated successfully.',
          });
        }),
      );

      final result = await repository.login(
        email: ' user@viaja.com ',
        password: 'password123',
      );

      expect(captured.url.toString(), 'http://api.test/api/auth/login');
      expect(jsonDecode(captured.body), {
        'email': 'user@viaja.com',
        'password': 'password123',
        'device_name': AuthRepository.deviceName,
      });
      expect(result.accessToken, 'abc123');
      expect(result.userId, '7');
      expect(result.name, 'Viaja Explorer');
      expect(result.role, 'user');
    });

    test('register without a token waits for email verification', () async {
      final repository = AuthRepository(
        _client(
          (_) async => _json(201, {
            'data': {
              'email': 'budi@viaja.id',
              'requires_verification': true,
              'expires_in_minutes': 10,
              'user': {'id': '9', 'name': 'Budi', 'email': 'budi@viaja.id'},
            },
            'message': 'Pendaftaran berhasil!',
          }),
        ),
      );

      final result = await repository.register(
        name: 'Budi',
        email: 'budi@viaja.id',
        password: 'Rahasia123',
        passwordConfirmation: 'Rahasia123',
      );

      expect(result.requiresVerification, isTrue);
      expect(result.accessToken, isEmpty);
      expect(result.email, 'budi@viaja.id');
    });

    test(
      'verify otp sends the register purpose and returns the token',
      () async {
        late http.Request captured;
        final repository = AuthRepository(
          _client((request) async {
            captured = request;
            return _json(200, {
              'data': {
                'access_token': 'tok',
                'token_type': 'Bearer',
                'is_verified': true,
                'user': {'id': '9', 'email': 'budi@viaja.id', 'role': 'user'},
              },
            });
          }),
        );

        final result = await repository.verifyOtp(
          email: 'budi@viaja.id',
          otp: '482913',
        );

        expect(captured.url.path, '/api/auth/verify-otp');
        expect(jsonDecode(captured.body), {
          'email': 'budi@viaja.id',
          'otp': '482913',
          'purpose': 'register',
          'device_name': AuthRepository.deviceName,
        });
        expect(result.accessToken, 'tok');
      },
    );

    test('reset password posts the email code and new password', () async {
      late http.Request captured;
      final repository = AuthRepository(
        _client((request) async {
          captured = request;
          return _json(200, {'data': null, 'message': 'ok'});
        }),
      );

      await repository.resetPassword(
        email: ' lupa@viaja.id ',
        otp: '482913',
        password: 'Baru12345',
        passwordConfirmation: 'Baru12345',
      );

      expect(captured.url.path, '/api/auth/reset-password');
      expect(jsonDecode(captured.body), {
        'email': 'lupa@viaja.id',
        'otp': '482913',
        'password': 'Baru12345',
        'password_confirmation': 'Baru12345',
      });
    });

    test(
      'maps a wrong otp to a validation failure with the server text',
      () async {
        final repository = AuthRepository(
          _client(
            (_) async => _json(422, {
              'status': 422,
              'error': 'Kode OTP salah atau sudah kedaluwarsa.',
            }),
          ),
        );

        await expectLater(
          repository.verifyResetOtp(email: 'lupa@viaja.id', otp: '000000'),
          throwsA(
            isA<AuthFailure>()
                .having((f) => f.kind, 'kind', AuthFailureKind.validation)
                .having(
                  (f) => f.message,
                  'message',
                  'Kode OTP salah atau sudah kedaluwarsa.',
                ),
          ),
        );
      },
    );

    test('maps 401 to an invalid credentials failure', () async {
      final repository = AuthRepository(
        _client(
          (_) async => _json(401, {
            'status': 401,
            'error': 'The provided credentials are incorrect.',
          }),
        ),
      );

      await expectLater(
        repository.login(email: 'user@viaja.com', password: 'salah'),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.kind, 'kind', AuthFailureKind.invalidCredentials)
              .having(
                (f) => f.message,
                'message',
                'Email atau kata sandi salah',
              ),
        ),
      );
    });

    test('maps 403 admin portal error to adminPortalOnly', () async {
      final repository = AuthRepository(
        _client(
          (_) async => _json(403, {
            'status': 403,
            'error': 'Akun admin hanya dapat masuk melalui portal web.',
          }),
        ),
      );

      await expectLater(
        repository.login(email: 'admin@viaja.com', password: 'password123'),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.kind, 'kind', AuthFailureKind.adminPortalOnly)
              .having(
                (f) => f.message,
                'message',
                'Akun admin hanya dapat masuk melalui portal web.',
              ),
        ),
      );
    });

    test('maps 403 banned error to banned', () async {
      final repository = AuthRepository(
        _client(
          (_) async => _json(403, {
            'status': 403,
            'error': 'This account is banned.',
          }),
        ),
      );

      await expectLater(
        repository.login(email: 'banned@viaja.com', password: 'password123'),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.kind, 'kind', AuthFailureKind.banned)
              .having((f) => f.message, 'message', 'Akun ini sedang diblokir'),
        ),
      );
    });

    test('maps a taken email on register to emailTaken', () async {
      final repository = AuthRepository(
        _client(
          (_) async => _json(422, {
            'status': 422,
            'error': 'The email has already been taken.',
          }),
        ),
      );

      await expectLater(
        repository.register(
          name: 'Budi',
          email: 'user@viaja.com',
          password: 'Rahasia123',
          passwordConfirmation: 'Rahasia123',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.kind,
            'kind',
            AuthFailureKind.emailTaken,
          ),
        ),
      );
    });

    test('maps a connection error to a network failure', () async {
      final repository = AuthRepository(
        _client((_) async => throw http.ClientException('offline')),
      );

      await expectLater(
        repository.login(email: 'user@viaja.com', password: 'x'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.kind,
            'kind',
            AuthFailureKind.network,
          ),
        ),
      );
    });
  });

  group('Session and unauthorized responses', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('a saved session without a token is treated as logged out', () async {
      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
        'session_is_logged_in': true,
        'session_user_email': 'lama@viaja.id',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final session = await container.read(sessionProvider.future);

      expect(session.isLoggedIn, isFalse);
      expect(session.hasSeenOnboarding, isTrue);
    });

    test('sign in attaches the token to the API client', () async {
      final client = _client((_) async => _json(200, {'data': []}));
      final container = ProviderContainer(
        overrides: [apiClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

      expect(client.authToken, 'token-budi@viaja.id');
    });

    test('a 401 response expires the session and clears the token', () async {
      final client = _client(
        (_) async => _json(401, {'status': 401, 'error': 'Unauthenticated.'}),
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
      await Future<void>.delayed(Duration.zero);

      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isFalse);
      expect(session.wasExpired, isTrue);
      expect(session.accessToken, isNull);
      expect(client.authToken, isNull);
    });

    test('logout calls the API and clears the token', () async {
      final fake = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('budi@viaja.id'));

      await container.read(sessionProvider.notifier).signOut();

      expect(fake.logoutCalls, 1);
      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isFalse);
      expect(session.accessToken, isNull);
    });
  });
}
