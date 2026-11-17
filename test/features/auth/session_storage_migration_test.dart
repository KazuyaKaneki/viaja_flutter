import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('SessionRepository secure storage & migration (C-001 / D16)', () {
    test('SessionRepository(prefs) works without MethodChannel errors', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SessionRepository(prefs);

      await repo.save(
        const UserSession(
          hasSeenOnboarding: true,
          isLoggedIn: true,
          userName: 'Raka',
          userEmail: 'raka@viaja.id',
          accessToken: 'tok-123',
        ),
      );

      expect(prefs.getString('session_access_token'), isNull);
      final loaded = await repo.load();
      expect(loaded.isLoggedIn, isTrue);
      expect(loaded.accessToken, 'tok-123');
      expect(loaded.userName, 'Raka');
    });

    test(
      'first load silently migrates legacy SharedPreferences token to secure storage and removes old key',
      () async {
        SharedPreferences.setMockInitialValues({
          'session_has_seen_onboarding': true,
          'session_is_logged_in': true,
          'session_user_name': 'Sari',
          'session_user_email': 'sari@viaja.id',
          'session_access_token': 'legacy-prefs-token',
        });
        final prefs = await SharedPreferences.getInstance();
        final secureStorage = InMemorySecureTokenStorage();
        final repo = SessionRepository(prefs, secureStorage);

        final loaded = await repo.load();

        expect(loaded.isLoggedIn, isTrue);
        expect(loaded.accessToken, 'legacy-prefs-token');
        expect(loaded.userName, 'Sari');
        expect(await secureStorage.read('session_access_token'), 'legacy-prefs-token');
        expect(prefs.containsKey('session_access_token'), isFalse);

        // Reloading again reads from secure storage cleanly.
        final reloaded = await repo.load();
        expect(reloaded.isLoggedIn, isTrue);
        expect(reloaded.accessToken, 'legacy-prefs-token');
      },
    );

    test(
      'save removes token from secure storage on sign-out and never writes plaintext token to SharedPreferences',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final secureStorage = InMemorySecureTokenStorage();
        final repo = SessionRepository(prefs, secureStorage);

        await repo.save(
          const UserSession(
            hasSeenOnboarding: true,
            isLoggedIn: true,
            accessToken: 'fresh-token',
          ),
        );
        expect(await secureStorage.read('session_access_token'), 'fresh-token');
        expect(prefs.containsKey('session_access_token'), isFalse);

        await repo.save(
          const UserSession(hasSeenOnboarding: true, isLoggedIn: false),
        );
        expect(await secureStorage.read('session_access_token'), isNull);
        expect(prefs.containsKey('session_access_token'), isFalse);
      },
    );

    test(
      'FlutterSecureTokenStorage migrates token using FlutterSecureStorage mock channel',
      () async {
        SharedPreferences.setMockInitialValues({
          'session_has_seen_onboarding': true,
          'session_is_logged_in': true,
          'session_access_token': 'channel-legacy-token',
        });

        final repo = SessionRepository();
        final loaded = await repo.load();

        expect(loaded.isLoggedIn, isTrue);
        expect(loaded.accessToken, 'channel-legacy-token');

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('session_access_token'), isFalse);

        const rawSecure = FlutterSecureStorage();
        expect(
          await rawSecure.read(key: 'session_access_token'),
          'channel-legacy-token',
        );
      },
    );
  });
}
