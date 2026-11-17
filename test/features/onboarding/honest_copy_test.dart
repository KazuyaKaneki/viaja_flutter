import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/camera_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/notification_permission_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';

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

      expect(
        find.text('Check-in, Selesaikan Misi & Raih Lencana'),
        findsOneWidget,
      );
      expect(find.textContaining('Minigames'), findsNothing);
      expect(find.textContaining('minigames'), findsNothing);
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
