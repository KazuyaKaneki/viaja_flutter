import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';

void main() {
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('LaporanMasalahView validates empty description cleanly', (
    tester,
  ) async {
    useTallView(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LaporanMasalahView())),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close_rounded), findsNothing);

    await tester.tap(find.text('Kirim Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Minimal 15 karakter'), findsOneWidget);
    expect(find.byType(LaporanMasalahView), findsOneWidget);
  });

  testWidgets('NotificationView shows unread count and opens followers', (
    tester,
  ) async {
    useTallView(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NotificationView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semua (3)'), findsOneWidget);
    await tester.tap(find.text('Pengikut Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Semua (2)'), findsOneWidget);
    await tester.tap(find.text('Lihat Pengikut'));
    await tester.pumpAndSettle();
    expect(find.byType(FollowersView), findsOneWidget);
  });

}
