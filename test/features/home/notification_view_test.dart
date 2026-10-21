import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';

void main() {
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpFromRoot(WidgetTester tester) async {
    useTallView(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationView(),
                  ),
                ),
                child: const Text('buka notifikasi'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka notifikasi'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> openSheet(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('notification-tile-$id')));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationDetailSheet), findsOneWidget);
  }

  Future<void> tapPrimary(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('notification-sheet-primary')));
    await tester.pumpAndSettle();
  }

  group('NotificationViewModel', () {
    test('markAllAsRead clears unread and markAsRead targets one item', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(notificationViewModelProvider.notifier);

      expect(container.read(notificationViewModelProvider).unreadCount, 3);
      viewModel.markAsRead('1');
      expect(container.read(notificationViewModelProvider).unreadCount, 2);
      viewModel.markAllAsRead();
      final state = container.read(notificationViewModelProvider);
      expect(state.unreadCount, 0);
      expect(state.items.length, 5);
    });

    test('groups items into today and yesterday and filters by category', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(notificationViewModelProvider.notifier);

      var state = container.read(notificationViewModelProvider);
      expect(state.todayItems.length, 4);
      expect(state.yesterdayItems.single.title, 'Rekomendasi Populer');

      viewModel.selectCategory(2);
      state = container.read(notificationViewModelProvider);
      expect(state.filteredItems.single.title, 'Pengikut Baru');
    });

    test('toggleFollowBack flips follow state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(notificationViewModelProvider.notifier);

      viewModel.toggleFollowBack('user-nadia');
      expect(
        container
            .read(notificationViewModelProvider)
            .isFollowedBack('user-nadia'),
        isTrue,
      );
      viewModel.toggleFollowBack('user-nadia');
      expect(
        container
            .read(notificationViewModelProvider)
            .isFollowedBack('user-nadia'),
        isFalse,
      );
    });
  });

  testWidgets('renders feeds-style groups and keeps original content', (
    tester,
  ) async {
    await pumpFromRoot(tester);

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('HARI INI'), findsOneWidget);
    expect(find.text('KEMARIN'), findsOneWidget);
    expect(find.text('Semua (3)'), findsOneWidget);
    for (final title in [
      'Destinasi Baru di Sekitarmu!',
      'Event Dimulai: Berburu Cahaya Timur',
      'Pengikut Baru',
      'Misi Waypoint Tercapai!',
      'Rekomendasi Populer',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('10 mnt yang lalu'), findsOneWidget);
    expect(find.text('1 hari yang lalu'), findsOneWidget);
  });

  testWidgets('baca semua clears unread dots and count', (tester) async {
    final container = await pumpFromRoot(tester);

    expect(find.byKey(const ValueKey('notification-unread-1')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.done_all_rounded));
    await tester.pumpAndSettle();

    expect(container.read(notificationViewModelProvider).unreadCount, 0);
    expect(find.text('Semua (0)'), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-unread-1')), findsNothing);
    expect(find.byKey(const ValueKey('notification-unread-2')), findsNothing);
    expect(find.byKey(const ValueKey('notification-unread-3')), findsNothing);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationView), findsOneWidget);
  });

  testWidgets('destination notification sheet focuses exploration', (
    tester,
  ) async {
    final container = await pumpFromRoot(tester);

    await openSheet(tester, '5');
    expect(find.text('Ranu Kumbolo / Gunung Semeru'), findsOneWidget);
    expect(find.text('Lihat di Eksplorasi'), findsOneWidget);
    await tapPrimary(tester);

    expect(
      container.read(explorationFocusDestinationProvider),
      DestinationCatalog.ranuKumboloId,
    );
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    expect(find.byType(NotificationView), findsNothing);
  });

  testWidgets(
    'nearby destination sheet uses notification info and marks read',
    (tester) async {
      final container = await pumpFromRoot(tester);

      await openSheet(tester, '1');
      expect(container.read(notificationViewModelProvider).unreadCount, 2);
      expect(find.text('Kawah Gunung Bromo'), findsOneWidget);
      expect(find.text('5.2 km'), findsOneWidget);
      expect(find.text('+120 XP'), findsOneWidget);
      await tapPrimary(tester);

      expect(container.read(explorationFocusDestinationProvider), isNull);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
      expect(find.byType(NotificationView), findsNothing);
    },
  );

  testWidgets('event notification sheet opens the event page', (tester) async {
    await pumpFromRoot(tester);

    await openSheet(tester, '2');
    expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
    expect(find.text('Buka Event'), findsOneWidget);
    await tapPrimary(tester);

    expect(find.byType(EventExpeditionView), findsOneWidget);
    expect(find.byType(NotificationDetailSheet), findsNothing);
  });

  testWidgets('follower notification sheet follows back and opens followers', (
    tester,
  ) async {
    final container = await pumpFromRoot(tester);

    await openSheet(tester, '3');
    expect(find.text('Nadia Salsabila'), findsOneWidget);
    expect(find.text('Level 14'), findsOneWidget);
    await tester.tap(find.text('Ikuti Balik'));
    await tester.pumpAndSettle();
    expect(find.text('Mengikuti'), findsOneWidget);
    expect(
      container
          .read(notificationViewModelProvider)
          .isFollowedBack('user-nadia'),
      isTrue,
    );

    await tapPrimary(tester);
    expect(find.byType(FollowersView), findsOneWidget);
  });

  testWidgets('mission notification sheet opens Hub Misi tab', (tester) async {
    final container = await pumpFromRoot(tester);

    await openSheet(tester, '4');
    expect(find.text('+300 XP didapatkan'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsOneWidget);
    await tapPrimary(tester);

    expect(container.read(homeViewModelProvider).selectedNavIndex, 2);
    expect(find.byType(NotificationView), findsNothing);
  });
}
