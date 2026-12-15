import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_list_widgets.dart';

import '../../helpers/fake_auth_repository.dart';

final _now = DateTime(2026, 10, 23, 12);

String _ago(Duration age) => _now.subtract(age).toUtc().toIso8601String();

List<Map<String, dynamic>> _items() => [
  {
    'id': 'n-3',
    'source': 'personal',
    'type': 'follow',
    'title': 'Pengikut Baru',
    'message': 'Nadia mulai mengikuti jejak petualanganmu.',
    'is_read': false,
    'created_at': _ago(const Duration(minutes: 10)),
    'reference_id': '7',
    'actor': {
      'id': '7',
      'name': 'Nadia',
      'username': 'nadia',
      'avatar_url': null,
      'level': 4,
    },
    'destination': null,
  },
  {
    'id': 'b-1',
    'source': 'broadcast',
    'type': 'announcement',
    'title': 'Event baru',
    'message': 'Ekspedisi dimulai',
    'is_read': false,
    'created_at': _ago(const Duration(hours: 2)),
    'reference_id': null,
    'actor': null,
    'destination': null,
  },
  {
    'id': 'n-2',
    'source': 'personal',
    'type': 'mission_complete',
    'title': 'Misi Selesai!',
    'message': 'Kamu menyelesaikan misi Jejak Candi Pawon (+160 XP).',
    'is_read': true,
    'created_at': _ago(const Duration(days: 1, hours: 2)),
    'reference_id': '4',
    'actor': null,
    'destination': {
      'id': '5',
      'name': 'Candi Borobudur',
      'city': 'Magelang',
      'province': 'Jawa Tengah',
      'cover_image_url': null,
    },
  },
  {
    'id': 'n-1',
    'source': 'personal',
    'type': 'like',
    'title': 'Like Baru',
    'message': 'Budi menyukai postingan Anda.',
    'is_read': false,
    'created_at': _ago(const Duration(hours: 3)),
    'reference_id': '42',
    'actor': {
      'id': '8',
      'name': 'Budi',
      'username': 'budi',
      'avatar_url': 'http://api.test/storage/avatars/budi.jpg',
      'level': 2,
    },
    'destination': null,
  },
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NotificationViewModel.clock = () => _now;
  });
  tearDown(() => NotificationViewModel.clock = DateTime.now);

  group('NotificationServerMapper', () {
    final feed = ServerNotificationFeed([
      for (final item in _items()) ServerNotification.fromJson(item),
    ]);
    const overlay = DestinationOverlay(
      byCatalogId: {
        'candi-borobudur': RemoteDestination(
          id: 5,
          name: 'Candi Borobudur',
        ),
      },
    );

    test('maps types to Home categories and kinds', () {
      final items = [
        for (final n in feed.items)
          NotificationServerMapper.homeItem(n, now: _now, overlay: overlay),
      ];

      final follow = items[0];
      expect(follow.category, NotificationCategory.sosialMedia);
      expect(follow.kind, NotificationKind.follower);
      expect(follow.actorId, '7');
      expect(follow.actorHandle, '@nadia');
      expect(follow.actorLevel, 4);
      expect(follow.timeAgo, '10 mnt yang lalu');
      expect(follow.isUnread, isTrue);
      expect(follow.isYesterday, isFalse);

      expect(items[1].category, NotificationCategory.destinasiEvent);

      final mission = items[2];
      expect(mission.category, NotificationCategory.misiXp);
      expect(mission.kind, NotificationKind.mission);
      expect(mission.destinationId, 'candi-borobudur');
      expect(mission.xpReward, 160);
      expect(mission.thumbnailPath, isNull);
      expect(mission.isUnread, isFalse);
      expect(mission.isYesterday, isTrue);
    });

    test('Feeds gets likes and comments with the post photo', () {
      final items = [
        for (final n in feed.items)
          ?NotificationServerMapper.feedItem(
            n,
            now: _now,
            postImageFor: (postId) => postId == '42' ? 'post42.jpg' : null,
          ),
      ];

      expect(items, hasLength(1));
      expect(items.single.type, FeedNotificationType.like);
      expect(items.single.actor, 'Budi');
      expect(items.single.postId, '42');
      expect(items.single.thumbnailPath, 'post42.jpg');
      expect(
        items.single.avatarPath,
        'http://api.test/storage/avatars/budi.jpg',
      );
    });
  });

  test('Home list shows the server items and saves read state', () async {
    final requests = <String>[];
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            baseUrl: 'http://api.test',
            client: MockClient((request) async {
              requests.add('${request.method} ${request.url.path}');
              if (request.method == 'GET') {
                return http.Response(
                  jsonEncode({
                    'data': {'unread_count': 3, 'items': _items()},
                  }),
                  200,
                );
              }
              return http.Response(jsonEncode({'data': {}}), 200);
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final viewModel = container.read(notificationViewModelProvider.notifier);
    expect(container.read(notificationViewModelProvider).items, isEmpty);

    await viewModel.refresh();

    var state = container.read(notificationViewModelProvider);
    expect(state.items.map((i) => i.id), ['n-3', 'b-1', 'n-2', 'n-1']);
    expect(state.unreadCount, 3);

    viewModel.markAsRead('n-3');
    await Future<void>.delayed(Duration.zero);
    state = container.read(notificationViewModelProvider);
    expect(state.itemById('n-3')!.isUnread, isFalse);
    expect(state.unreadCount, 2);

    viewModel.markAllAsRead();
    await Future<void>.delayed(Duration.zero);
    expect(container.read(notificationViewModelProvider).unreadCount, 0);

    expect(requests, [
      'GET /api/me/notifications',
      'POST /api/me/notifications/n-3/read',
      'POST /api/me/notifications/read-all',
    ]);
  });

  test('items split into today, yesterday and older groups', () {
    ServerNotification at(String id, DateTime time) =>
        ServerNotification.fromJson({
          'id': id,
          'type': 'like',
          'title': id,
          'message': '',
          'created_at': time.toUtc().toIso8601String(),
        });
    final items = [
      at('today', DateTime(2026, 10, 23, 1)),
      at('yesterday', DateTime(2026, 10, 22, 23)),
      at('older', DateTime(2026, 10, 19, 9)),
    ];
    final state = NotificationState(
      items: [
        for (final n in items)
          NotificationServerMapper.homeItem(
            n,
            now: _now,
            overlay: const DestinationOverlay.empty(),
          ),
      ],
    );

    expect(state.todayItems.map((i) => i.id), ['today']);
    expect(state.yesterdayItems.map((i) => i.id), ['yesterday']);
    expect(state.olderItems.map((i) => i.id), ['older']);

    final feed = NotificationServerMapper.feedItem(
      items.last,
      now: _now,
      postImageFor: (_) => null,
    )!;
    expect(feed.isOlder, isTrue);
    expect(feed.isYesterday, isFalse);
  });

  group('Notif N1 NotificationView UX', () {
    Future<List<String>> pumpInbox(
      WidgetTester tester, {
      Size size = const Size(390, 844),
      List<Map<String, dynamic>>? rawItems,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final requests = <String>[];
      final payload =
          rawItems ??
          [
            ..._items().map(
              (item) => item['id'] == 'b-1'
                  ? {...item, 'redirect_url': '/notifications'}
                  : item,
            ),
          ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'http://api.test',
                client: MockClient((request) async {
                  requests.add('${request.method} ${request.url.path}');
                  if (request.method == 'GET') {
                    return http.Response(
                      jsonEncode({
                        'data': {'unread_count': 3, 'items': payload},
                      }),
                      200,
                    );
                  }
                  return http.Response(jsonEncode({'data': {}}), 200);
                }),
              ),
            ),
          ],
          child: const MaterialApp(home: NotificationView()),
        ),
      );
      await tester.pumpAndSettle();
      return requests;
    }

    for (final viewport in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      testWidgets(
        'renders N1 grouped inbox cleanly without overflow at ${viewport.width.toInt()}px',
        (tester) async {
          await pumpInbox(tester, size: viewport);

          expect(tester.takeException(), isNull);
          expect(find.text('Notifikasi'), findsOneWidget);
          expect(find.text('3 belum dibaca'), findsOneWidget);
          expect(find.text('Tandai Dibaca'), findsOneWidget);
          expect(find.text('Semua (3)'), findsOneWidget);
          expect(find.text('Destinasi'), findsOneWidget);
          expect(find.text('Sosial'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('Misi & XP'),
            100,
            scrollable: find.descendant(
              of: find.byType(NotificationCategoryChips),
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Misi & XP'), findsOneWidget);
          expect(find.text('HARI INI'), findsOneWidget);
          expect(find.text('KEMARIN'), findsOneWidget);
          expect(find.text('+160 XP'), findsOneWidget);
        },
      );
    }

    testWidgets('filters by category chip and shows empty state card', (
      tester,
    ) async {
      final items = [
        for (final item in _items())
          if (item['id'] != 'b-1') item,
      ];
      await pumpInbox(tester, rawItems: items);

      await tester.tap(find.text('Sosial'));
      await tester.pumpAndSettle();
      expect(find.text('Pengikut Baru'), findsOneWidget);
      expect(find.text('Misi Selesai!'), findsNothing);

      await tester.tap(find.text('Destinasi'));
      await tester.pumpAndSettle();
      expect(find.text('Belum Ada Notifikasi'), findsOneWidget);
      expect(find.text('Belum ada notifikasi di kategori ini.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Misi & XP'),
        100,
        scrollable: find.descendant(
          of: find.byType(NotificationCategoryChips),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Misi & XP'));
      await tester.pumpAndSettle();
      expect(find.text('Misi Selesai!'), findsOneWidget);
      expect(find.text('+160 XP'), findsOneWidget);
      expect(find.text('Pengikut Baru'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'tapping unread broadcast item marks read and opens NotificationDetailSheet',
      (tester) async {
        final requests = await pumpInbox(tester);

        expect(
          find.byKey(const ValueKey('notification-unread-b-1')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('notification-tile-b-1')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('notification-unread-b-1')),
          findsNothing,
        );
        expect(find.text('2 belum dibaca'), findsOneWidget);
        expect(find.text('Semua (2)'), findsOneWidget);
        expect(requests, contains('POST /api/me/notifications/b-1/read'));

        final primaryCta = find.byKey(
          const ValueKey('notification-sheet-primary'),
        );
        expect(primaryCta, findsOneWidget);
        expect(find.text('Tutup'), findsOneWidget);

        await tester.tap(primaryCta);
        await tester.pumpAndSettle();
        expect(primaryCta, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('tapping Tandai Dibaca marks all notifications read', (
      tester,
    ) async {
      final requests = await pumpInbox(tester);

      await tester.tap(find.byKey(const ValueKey('notification-mark-all-read')));
      await tester.pumpAndSettle();

      expect(requests, contains('POST /api/me/notifications/read-all'));
      expect(find.text('Semua sudah dibaca'), findsOneWidget);
      expect(find.text('Semua'), findsOneWidget);
      expect(
        find.text('Semua notifikasi telah ditandai sebagai dibaca.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
