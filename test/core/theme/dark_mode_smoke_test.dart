import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_account_section.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Widget wrapDark(Widget child, {Size? viewport, WidgetTester? tester}) {
    if (viewport != null && tester != null) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
    }
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: child,
      ),
    );
  }

  testWidgets('LoginView renders cleanly in Dark Mode with non-filled inner TextFields', (tester) async {
    await tester.pumpWidget(
      wrapDark(const LoginView(), viewport: const Size(1280, 800), tester: tester),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CustomTextField), findsNWidgets(2));
    final textFields = tester.widgetList<TextField>(find.byType(TextField));
    for (final tf in textFields) {
      expect(tf.decoration?.filled, isFalse);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('RegisterView, ForgotPasswordView, and VerifyEmailView render cleanly in Dark Mode', (tester) async {
    for (final page in const [
      RegisterView(),
      ForgotPasswordView(),
      VerifyEmailView(email: 'penjelajah@viaja.id'),
    ]) {
      await tester.pumpWidget(wrapDark(page, viewport: const Size(430, 844), tester: tester));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('ProfileAccountSection renders Tampilan picker cleanly in Dark Mode', (tester) async {
    await tester.pumpWidget(
      wrapDark(
        Scaffold(
          body: SingleChildScrollView(
            child: ProfileAccountSection(
              onEditProfileTap: () {},
              onChangePasswordTap: () {},
              onLogoutTap: () {},
            ),
          ),
        ),
        viewport: const Size(390, 844),
        tester: tester,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tampilan'), findsOneWidget);
    await tester.tap(find.text('Tampilan'));
    await tester.pumpAndSettle();

    expect(find.text('Gelap'), findsOneWidget);
    expect(find.text('Terang'), findsOneWidget);
    expect(find.text('Sistem'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
