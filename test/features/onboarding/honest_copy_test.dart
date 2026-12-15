import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/camera_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/notification_permission_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/widgets/alpine_mountain_illustration.dart';
import 'package:viaja_app/features/onboarding/presentation/widgets/onboarding_snowfall_background.dart';

void main() {
  group('U-001 honest onboarding & permission copy', () {
    testWidgets('Onboarding page 4 highlights real app features', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: OnboardingView())),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('Check-in di lokasi,\nraih lencana'), findsOneWidget);
      expect(
        find.text(
          'Konfirmasi kedatanganmu lewat GPS di titik misi waypoint untuk mengumpulkan XP dan lencana.',
        ),
        findsOneWidget,
      );
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.text('Masuk ke Viaja'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(find.textContaining('Minigames'), findsNothing);
      expect(find.textContaining('minigames'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SplashView renders OB-P1.1 snowfall cover without overflow', (
      tester,
    ) async {
      for (final size in const [Size(390, 844), Size(360, 640)]) {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: SplashView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Viaja'), findsOneWidget);
        expect(find.text('Cari tempat baru\ndi sekitarmu'), findsOneWidget);
        expect(find.text('Mulai'), findsOneWidget);
        expect(find.text('Lewati'), findsOneWidget);
        expect(find.byType(AlpineMountainIllustration), findsOneWidget);
        expect(find.byType(OnboardingSnowfallBackground), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
      addTearDown(tester.view.reset);
    });

    testWidgets('OnboardingView navigates forward and back across P1 steps', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: OnboardingView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('1 / 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CameraPermissionView uses honest visual verification copy', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CameraPermissionView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('VERIFIKASI VISUAL'), findsOneWidget);
      expect(find.text('Foto Waypoint'), findsOneWidget);
      expect(find.text('VIAJA AR SCAN'), findsNothing);
      expect(find.text('AR & Foto'), findsNothing);
    });

    testWidgets('NotificationPermissionView uses honest community copy', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: NotificationPermissionView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Info Komunitas'), findsOneWidget);
      expect(find.text('Pengumuman & Aktivitas'), findsOneWidget);
      expect(find.text('Info Cuaca'), findsNothing);
      expect(find.text('Jalur Aman'), findsNothing);
      expect(find.textContaining('info cuaca'), findsNothing);
    });
  });
}
