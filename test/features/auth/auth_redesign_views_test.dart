import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Auth V1A — WelcomeView', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders Welcome V1A cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 844));
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: WelcomeView())),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Viaja'), findsOneWidget);
        expect(find.text('es: viaja; en: travel'), findsOneWidget);
        expect(find.text('Halo Petualang!'), findsOneWidget);
        expect(
          find.text('Mulai Petualangan,\nTemukan Cerita Baru'),
          findsOneWidget,
        );
        expect(find.text('Masuk'), findsOneWidget);
        expect(find.text('Daftar Akun Baru'), findsOneWidget);
      });
    }

    testWidgets('Welcome CTAs navigate to LoginView and RegisterView', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: WelcomeView())),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeView), findsOneWidget);

      await tester.ensureVisible(find.text('Daftar Akun Baru'));
      await tester.tap(find.text('Daftar Akun Baru'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterView), findsOneWidget);
    });
  });

  group('Auth V1B — LoginView & Flow 5 SuccessDialog', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders Login V1B cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 844));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            ],
            child: const MaterialApp(home: LoginView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('AKUN PENJELAJAH'), findsOneWidget);
        expect(find.text('Selamat Datang Kembali!'), findsOneWidget);
        expect(find.text('Sesi terenkripsi aman'), findsOneWidget);
        expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
        expect(find.text('Masuk ke Ekspedisi'), findsOneWidget);
        expect(find.text('Belum punya paspor Viaja?'), findsOneWidget);
      });
    }

    testWidgets('valid login shows Flow 5 Passport Stamp modal', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          ],
          child: const MaterialApp(home: LoginView()),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'raka.pratama@email.com');
      await tester.enterText(fields.at(1), 'Rahasia123');
      await tester.pump();

      await tester.ensureVisible(find.text('Masuk ke Ekspedisi'));
      await tester.tap(find.text('Masuk ke Ekspedisi'));
      await tester.pumpAndSettle();

      expect(find.byType(SuccessDialog), findsOneWidget);
      expect(find.byType(StatusDialogLogo), findsOneWidget);
      expect(find.text('PASPOR TERVERIFIKASI'), findsOneWidget);
      expect(find.text('Login Berhasil!'), findsOneWidget);
      expect(
        find.text('GPS & Misi Nusantara Siap Digunakan'),
        findsOneWidget,
      );
      expect(find.text('Mulai Menjelajah'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Auth Flow 2 — RegisterView', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders Register Flow 2 cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 900));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            ],
            child: const MaterialApp(home: RegisterView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Buat Paspor Penjelajah'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(4));
        expect(find.text('Daftar Sekarang'), findsOneWidget);
        expect(find.text('Sudah punya akun?'), findsOneWidget);
      });
    }

    testWidgets(
      'typing password reveals 4-bar strength card & switches to LoginView',
      (tester) async {
        useViewport(tester, const Size(390, 960));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            ],
            child: const MaterialApp(home: RegisterView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kekuatan Sandi'), findsNothing);
        await tester.enterText(find.byType(TextField).at(2), 'Rahasia123');
        await tester.pump();
        expect(find.text('Kekuatan Sandi'), findsOneWidget);
        expect(find.text('Kuat'), findsOneWidget);

        await tester.tap(find.text('Masuk').first);
        await tester.pumpAndSettle();
        expect(find.byType(LoginView), findsOneWidget);
      },
    );
  });

  group('Auth Flow 3 — VerifyEmailView', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders VerifyEmail Flow 3 cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 844));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            ],
            child: const MaterialApp(
              home: VerifyEmailView(email: 'raka.pratama@email.com'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Konfirmasi Akun'), findsOneWidget);
        expect(find.text('VERIFIKASI 6-DIGIT'), findsOneWidget);
        expect(find.text('Verifikasi Email Kamu'), findsOneWidget);
        expect(find.text('Ganti alamat email'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(6));
        expect(find.text('Verifikasi Email'), findsOneWidget);
        expect(
          find.text(
            'Periksa folder Spam atau Promosi bila email belum masuk.',
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('Auth Flow 4A & 4B — ForgotPasswordView', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets(
        'renders ForgotPassword stepper & flows cleanly at ${width.toInt()}px',
        (tester) async {
          useViewport(tester, Size(width, 900));
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              ],
              child: const MaterialApp(home: ForgotPasswordView()),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Pulihkan Akun'), findsOneWidget);
          expect(find.text('Email'), findsOneWidget);
          expect(find.text('Kode OTP'), findsOneWidget);
          expect(find.text('Sandi Baru'), findsOneWidget);
          expect(find.text('Reset Kata Sandi'), findsOneWidget);
          expect(find.text('Email Terdaftar'), findsOneWidget);
          expect(find.text('Kirim Instruksi'), findsOneWidget);

          // Step 1 -> Step 2 (OTP)
          await tester.enterText(
            find.byType(TextField),
            'raka.pratama@email.com',
          );
          await tester.tap(find.text('Kirim Instruksi'));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Verifikasi Kode'), findsOneWidget);
          expect(find.text('Verifikasi Kode OTP'), findsOneWidget);
          expect(find.byType(TextField), findsNWidgets(6));

          final otpFields = find.byType(TextField);
          for (var i = 0; i < 6; i++) {
            await tester.enterText(
              otpFields.at(i),
              FakeAuthRepository.validOtp[i],
            );
          }
          await tester.pump();
          await tester.tap(find.text('Verifikasi'));
          await tester.pumpAndSettle();

          // Step 2 -> Step 3 (New Password)
          expect(tester.takeException(), isNull);
          expect(find.text('Amankan Akunmu'), findsOneWidget);
          expect(find.text('Buat Kata Sandi Baru'), findsOneWidget);
          expect(find.text('Kekuatan Sandi'), findsOneWidget);
          expect(find.text('Simpan Kata Sandi'), findsOneWidget);

          final passFields = find.byType(TextField);
          await tester.enterText(passFields.at(0), 'RahasiaBaru123');
          await tester.enterText(passFields.at(1), 'RahasiaBaru123');
          await tester.pump();
          expect(find.text('Kuat'), findsOneWidget);

          await tester.tap(find.text('Simpan Kata Sandi'));
          await tester.pumpAndSettle();
          expect(find.byType(SuccessDialog), findsOneWidget);
          expect(find.text('Kata Sandi Diperbarui!'), findsOneWidget);
        },
      );
    }
  });

  group('Auth Flow 5 — SuccessDialog standalone', () {
    testWidgets('invokes onContinue callback on CTA tap', (tester) async {
      useViewport(tester, const Size(390, 844));
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SuccessDialog(
              message:
                  'Selamat datang kembali, Penjelajah! Semua misi dan peta ekspedisimu siap dilanjutkan.',
              onContinue: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StatusDialogLogo), findsOneWidget);
      expect(find.text('PASPOR TERVERIFIKASI'), findsOneWidget);
      expect(find.text('Login Berhasil!'), findsOneWidget);
      expect(find.text('Mulai Menjelajah'), findsOneWidget);

      await tester.tap(find.text('Mulai Menjelajah'));
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
