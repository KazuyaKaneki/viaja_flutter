import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

ProviderContainer _container() => ProviderContainer(
  overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository())],
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('SessionRepository', () {
    test('persists and reloads session values', () async {
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      await container
          .read(sessionProvider.notifier)
          .signIn(
            FakeAuthRepository.resultFor('budi@viaja.id'),
            name: 'Budi Santoso',
          );
      await container.read(sessionProvider.notifier).completePermissions();

      final reloaded = await SessionRepository().load();
      expect(reloaded.isLoggedIn, isTrue);
      expect(reloaded.hasSeenOnboarding, isTrue);
      expect(reloaded.hasCompletedPermissions, isTrue);
      expect(reloaded.userName, 'Budi Santoso');
      expect(reloaded.userEmail, 'budi@viaja.id');
      expect(reloaded.handle, 'budi');
    });

    test('logout keeps onboarding flag and clears login flag', () async {
      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
        'session_is_logged_in': true,
        'session_access_token': 'token-budi',
        'session_user_name': 'Budi',
        'session_user_email': 'budi@viaja.id',
      });
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      container.read(homeViewModelProvider.notifier).setNavIndex(4);
      container.read(profileViewModelProvider);

      await container.read(profileViewModelProvider.notifier).logout();

      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isFalse);
      expect(session.hasSeenOnboarding, isTrue);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 0);
      final reloaded = await SessionRepository().load();
      expect(reloaded.isLoggedIn, isFalse);
    });

    test('profile uses session name and email handle', () async {
      SharedPreferences.setMockInitialValues({
        'session_is_logged_in': true,
        'session_access_token': 'token-siti',
        'session_user_name': 'Siti Rahma',
        'session_user_email': 'siti.rahma@viaja.id',
      });
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      final profile = container.read(profileViewModelProvider).userProfile;
      expect(profile.name, 'Siti Rahma');
      expect(profile.username, 'siti.rahma');
      expect(profile.email, 'siti.rahma@viaja.id');
    });
  });

  group('AuthNotifier validation', () {
    test('register requires all fields and accepted terms', () async {
      final container = _container();
      addTearDown(container.dispose);
      final notifier = container.read(authViewModelProvider.notifier);

      var ok = await notifier.register(
        fullName: '',
        email: 'bukan-email',
        password: 'pendek',
        confirmPassword: 'beda',
      );
      expect(ok, AuthOutcome.failed);
      var errors = container.read(authViewModelProvider).fieldErrors;
      expect(
        errors.keys,
        containsAll(
          AuthField.values.where((f) => f.name.startsWith('register')),
        ),
      );

      ok = await notifier.register(
        fullName: 'Budi',
        email: 'budi@viaja.id',
        password: 'rahasia123',
        confirmPassword: 'rahasia123',
      );
      expect(ok, AuthOutcome.failed);
      errors = container.read(authViewModelProvider).fieldErrors;
      expect(errors.keys, [AuthField.registerTerms]);

      notifier.toggleAgreeTerms();
      ok = await notifier.register(
        fullName: 'Budi',
        email: 'budi@viaja.id',
        password: 'rahasia123',
        confirmPassword: 'rahasia123',
      );
      expect(ok, AuthOutcome.needsVerification);
      expect(container.read(authViewModelProvider).pendingFullName, 'Budi');
      expect(
        (await container.read(sessionProvider.future)).isLoggedIn,
        isFalse,
      );
    });

    test(
      'register logs in at once when the server skips verification',
      () async {
        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(verificationOff: true),
            ),
          ],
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
        expect(session.userEmail, 'sari@viaja.id');
      },
    );

    test(
      'login requires valid email and password then saves session',
      () async {
        final container = _container();
        addTearDown(container.dispose);
        await container.read(sessionProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);

        expect(await notifier.login('salah', ''), AuthOutcome.failed);
        final errors = container.read(authViewModelProvider).fieldErrors;
        expect(errors.containsKey(AuthField.loginEmail), isTrue);
        expect(errors.containsKey(AuthField.loginPassword), isTrue);

        expect(
          await notifier.login('andi@viaja.id', 'apa saja'),
          AuthOutcome.signedIn,
        );
        final session = container.read(sessionProvider).value!;
        expect(session.isLoggedIn, isTrue);
        expect(session.userEmail, 'andi@viaja.id');
        expect(notifier.shouldShowPermissionFlow, isTrue);
      },
    );

    test('otp must contain all digits', () async {
      final container = _container();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      final notifier = container.read(authViewModelProvider.notifier);

      expect(
        await notifier.verifyEmailOtp('12345', email: 'a@viaja.id'),
        isFalse,
      );
      expect(await notifier.verifyResetOtp('123'), isFalse);
      expect(
        container.read(authViewModelProvider).errorFor(AuthField.resetOtp),
        'Masukkan 6 digit kode verifikasi',
      );
    });

    test('unverified login asks for the email code', () async {
      final fake = FakeAuthRepository(unverifiedEmails: {'baru@viaja.id'});
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      final notifier = container.read(authViewModelProvider.notifier);

      expect(
        await notifier.login('baru@viaja.id', 'Rahasia123'),
        AuthOutcome.needsVerification,
      );
      expect(container.read(sessionProvider).value!.isLoggedIn, isFalse);
      expect(
        container.read(authViewModelProvider).pendingEmail,
        'baru@viaja.id',
      );

      expect(await notifier.resendVerificationOtp(email: 'x@viaja.id'), isTrue);
      expect(fake.resentOtps, ['register:baru@viaja.id']);

      expect(
        await notifier.verifyEmailOtp('000000', email: 'baru@viaja.id'),
        isFalse,
      );
      expect(container.read(sessionProvider).value!.isLoggedIn, isFalse);

      expect(
        await notifier.verifyEmailOtp(
          FakeAuthRepository.validOtp,
          email: 'baru@viaja.id',
        ),
        isTrue,
      );
      expect(container.read(sessionProvider).value!.isLoggedIn, isTrue);
    });

    test('forgot password goes through the server code', () async {
      final fake = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);
      final notifier = container.read(authViewModelProvider.notifier);

      expect(await notifier.requestPasswordReset(' lupa@viaja.id '), isTrue);
      expect(container.read(authViewModelProvider).forgotPasswordStep, 1);

      expect(await notifier.verifyResetOtp('000000'), isFalse);
      expect(container.read(authViewModelProvider).forgotPasswordStep, 1);
      expect(
        container.read(authViewModelProvider).errorFor(AuthField.resetOtp),
        'Kode OTP salah atau sudah kedaluwarsa.',
      );

      expect(await notifier.resendResetOtp(), isTrue);
      expect(fake.resentOtps, ['reset:lupa@viaja.id']);

      expect(
        await notifier.verifyResetOtp(FakeAuthRepository.validOtp),
        isTrue,
      );
      expect(container.read(authViewModelProvider).forgotPasswordStep, 2);

      expect(await notifier.resetPassword('Baru12345', 'Baru12345'), isTrue);
      expect(fake.resetPasswordTo, 'Baru12345');
      expect(container.read(authViewModelProvider).forgotPasswordStep, 0);
    });
  });

  group('Auth views', () {
    testWidgets('login and register start with empty fields', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginView())),
      );
      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(field.controller!.text, isEmpty);
      }
      expect(find.text('OR'), findsNothing);
      expect(find.text('Belum punya paspor Viaja?'), findsOneWidget);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterView())),
      );
      await tester.pump();
      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(field.controller!.text, isEmpty);
      }
      final prompt = tester.getCenter(find.text('Sudah punya akun?'));
      final link = tester.getCenter(find.text('Masuk').last);
      expect((prompt.dy - link.dy).abs(), lessThan(2));
    });

    testWidgets('verify email otp row fits a 375 wide screen', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: VerifyEmailView(email: 'a@viaja.id')),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final field in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(field.controller!.text, isEmpty);
      }
    });

    testWidgets('onboarding third title shows full text', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: OnboardingView())),
      );
      await tester.pump();
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Check-in, Selesaikan Misi & Raih Lencana'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Splash routing', () {
    testWidgets('routes to WelcomeView when onboarding seen', (tester) async {
      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
      });
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SplashView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeView), findsOneWidget);
    });

    testWidgets('routes to MainNavigationScaffold when logged in', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
        'session_has_completed_permissions': true,
        'session_is_logged_in': true,
        'session_access_token': 'token-budi',
        'session_user_name': 'Budi Santoso',
        'session_user_email': 'budi@viaja.id',
      });
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SplashView())),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(MainNavigationScaffold), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('@budi'), findsOneWidget);
    });

    testWidgets('stays on splash on first launch', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SplashView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SplashView), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);
    });
  });
}
