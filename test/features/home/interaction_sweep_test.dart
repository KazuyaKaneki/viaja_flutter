import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';

void main() {
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('LaporanMasalahView validates description and removes evidence', (
    tester,
  ) async {
    useTallView(tester);
    await tester.pumpWidget(const MaterialApp(home: LaporanMasalahView()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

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

  testWidgets(
    'ContributorEventFormView Simpan Draft stores in-progress event',
    (tester) async {
      useTallView(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final before = container.read(contributorViewModelProvider).events.length;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ContributorEventFormView(),
                    ),
                  ),
                  child: const Text('buka'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simpan Draft'));
      await tester.pumpAndSettle();

      final events = container.read(contributorViewModelProvider).events;
      expect(events.length, before + 1);
      expect(
        events
            .where((e) => e.status == ContributorEventStatus.inProgress)
            .length,
        greaterThanOrEqualTo(1),
      );
      expect(find.byType(ContributorEventFormView), findsNothing);
    },
  );
}
