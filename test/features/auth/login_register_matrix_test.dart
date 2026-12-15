import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

ProviderContainer _container({FakeAuthRepository? auth}) {
  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('LOGIN-AUTO login matrix', () {
    test('empty email and password fail local validation', () async {
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('', '');

      expect(result, AuthOutcome.failed);
      final state = container.read(authViewModelProvider);
      expect(state.errorFor(AuthField.loginEmail), 'Email wajib diisi');
      expect(state.errorFor(AuthField.loginPassword), 'Kata sandi wajib diisi');
    });

    test('invalid email format fails local validation', () async {
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('bukan-email', 'Rahasia123');

      expect(result, AuthOutcome.failed);
      expect(
        container.read(authViewModelProvider).errorFor(AuthField.loginEmail),
        'Format email tidak valid',
      );
    });

    test('valid login saves an authenticated session', () async {
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('andi@viaja.id', 'Rahasia123');

      expect(result, AuthOutcome.signedIn);
      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isTrue);
      expect(session.userEmail, 'andi@viaja.id');
      expect(session.accessToken, 'token-andi@viaja.id');
    });

    test('wrong password maps to a login error', () async {
      final auth = FakeAuthRepository(
        loginFailure: const AuthFailure(
          AuthFailureKind.invalidCredentials,
          'Email atau kata sandi salah',
        ),
      );
      final container = _container(auth: auth);
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('andi@viaja.id', 'salah');

      expect(result, AuthOutcome.failed);
      expect(
        container.read(authViewModelProvider).errorFor(AuthField.loginPassword),
        'Email atau kata sandi salah',
      );
      expect(container.read(sessionProvider).value!.isLoggedIn, isFalse);
    });

    test('unverified login requires OTP verification', () async {
      final auth = FakeAuthRepository(unverifiedEmails: {'baru@viaja.id'});
      final container = _container(auth: auth);
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('baru@viaja.id', 'Rahasia123');

      expect(result, AuthOutcome.needsVerification);
      expect(
        container.read(authViewModelProvider).pendingEmail,
        'baru@viaja.id',
      );
      expect(container.read(sessionProvider).value!.isLoggedIn, isFalse);
    });

    test('admin login succeeds and saves an admin session', () async {
      final auth = FakeAuthRepository(
        rolesByEmail: {'admin@viaja.com': 'admin'},
      );
      final container = _container(auth: auth);
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final result = await container
          .read(authViewModelProvider.notifier)
          .login('admin@viaja.com', 'Rahasia123');

      expect(result, AuthOutcome.signedIn);
      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isTrue);
      expect(session.isAdmin, isTrue);
      expect(session.userRole, 'admin');
      expect(session.userEmail, 'admin@viaja.com');
    });

    test('unverified admin can complete OTP verification and sign in', () async {
      final auth = FakeAuthRepository(
        unverifiedEmails: {'admin-otp@viaja.com'},
        rolesByEmail: {'admin-otp@viaja.com': 'admin'},
      );
      final container = _container(auth: auth);
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      final notifier = container.read(authViewModelProvider.notifier);

      expect(
        await notifier.login('admin-otp@viaja.com', 'Rahasia123'),
        AuthOutcome.needsVerification,
      );
      expect(
        await notifier.verifyEmailOtp(
          FakeAuthRepository.validOtp,
          email: 'admin-otp@viaja.com',
        ),
        isTrue,
      );

      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isTrue);
      expect(session.isAdmin, isTrue);
      expect(session.userRole, 'admin');
    });
  });

  group('REGISTER-AUTO register matrix', () {
    test(
      'empty fields, short password, mismatch, and terms are rejected',
      () async {
        final container = _container();
        addTearDown(container.dispose);
        await container.read(sessionProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);

        expect(
          await notifier.register(
            fullName: '',
            email: 'bukan-email',
            password: 'pendek',
            confirmPassword: 'beda',
          ),
          AuthOutcome.failed,
        );

        var state = container.read(authViewModelProvider);
        expect(
          state.errorFor(AuthField.registerName),
          'Nama lengkap wajib diisi',
        );
        expect(
          state.errorFor(AuthField.registerEmail),
          'Format email tidak valid',
        );
        expect(
          state.errorFor(AuthField.registerPassword),
          'Kata sandi minimal 8 karakter',
        );

        notifier.toggleAgreeTerms();
        expect(
          await notifier.register(
            fullName: 'Budi',
            email: 'budi@viaja.id',
            password: 'Rahasia123',
            confirmPassword: 'Berbeda123',
          ),
          AuthOutcome.failed,
        );
        state = container.read(authViewModelProvider);
        expect(
          state.errorFor(AuthField.registerConfirmPassword),
          'Konfirmasi kata sandi tidak cocok',
        );
      },
    );

    test(
      'valid register requires OTP when email verification is enabled',
      () async {
        final container = _container();
        addTearDown(container.dispose);
        await container.read(sessionProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);
        notifier.toggleAgreeTerms();

        final result = await notifier.register(
          fullName: 'Budi',
          email: 'budi@viaja.id',
          password: 'Rahasia123',
          confirmPassword: 'Rahasia123',
        );

        expect(result, AuthOutcome.needsVerification);
        expect(
          container.read(authViewModelProvider).pendingEmail,
          'budi@viaja.id',
        );
        expect(container.read(sessionProvider).value!.isLoggedIn, isFalse);
      },
    );

    test(
      'valid register logs in when email verification is disabled',
      () async {
        final container = _container(
          auth: FakeAuthRepository(verificationOff: true),
        );
        addTearDown(container.dispose);
        await container.read(sessionProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);
        notifier.toggleAgreeTerms();

        final result = await notifier.register(
          fullName: 'Sari',
          email: 'sari@viaja.id',
          password: 'Rahasia123',
          confirmPassword: 'Rahasia123',
        );

        expect(result, AuthOutcome.signedIn);
        final session = container.read(sessionProvider).value!;
        expect(session.isLoggedIn, isTrue);
        expect(session.userName, 'Sari');
        expect(session.userEmail, 'sari@viaja.id');
      },
    );

    test('duplicate email is shown on the register email field', () async {
      final container = _container(
        auth: FakeAuthRepository(
          registerFailure: const AuthFailure(
            AuthFailureKind.emailTaken,
            'Email sudah terdaftar. Silakan masuk.',
          ),
        ),
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      final notifier = container.read(authViewModelProvider.notifier);
      notifier.toggleAgreeTerms();

      final result = await notifier.register(
        fullName: 'Budi',
        email: 'existing@viaja.id',
        password: 'Rahasia123',
        confirmPassword: 'Rahasia123',
      );

      expect(result, AuthOutcome.failed);
      expect(
        container.read(authViewModelProvider).errorFor(AuthField.registerEmail),
        'Email sudah terdaftar. Silakan masuk.',
      );
    });
  });
}
