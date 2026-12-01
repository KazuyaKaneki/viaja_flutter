import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Viaja web QA smoke', () {
    testWidgets('P0-WEB-001 app starts and renders a first-run screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SplashView ||
              widget is WelcomeView ||
              widget is LoginView,
        ),
        findsWidgets,
      );
    });

    testWidgets('P0-WEB-002 login form renders without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Masuk'), findsWidgets);
      expect(find.text('nama@email.com'), findsOneWidget);
      expect(find.text('Belum punya akun? '), findsOneWidget);
      expect(tester.takeException(), isNull);

      final textFields = tester.widgetList<TextField>(find.byType(TextField));
      expect(textFields, hasLength(2));
      for (final field in textFields) {
        expect(field.controller!.text, isEmpty);
      }
    });

    testWidgets('P0-WEB-003 login validation blocks invalid submission', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginView())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
