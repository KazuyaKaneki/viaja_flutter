import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ApiClient fakeReportClient() => ApiClient(
    client: MockClient((request) async {
      if (request.method == 'POST' &&
          request.url.path.contains('/api/reports/')) {
        return http.Response(
          jsonEncode({'success': true, 'data': {'status': 'received'}}),
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{"message":"offline"}', 503);
    }),
  );

  group('Feeds Module - Data and Behavior Tests', () {
    testWidgets(
      'FeedPostCard 3-dot popup shows only Laporkan with red flag icon and navigates to report view',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const post = FeedPost(
          id: 'test-p1',
          authorId: 'u1',
          author: 'Rakhuy Explorer',
          handle: '@rakhawav',
          avatarPath: 'assets/images/user1.png',
          location: 'Danau Toba, Sumatera Utara',
          level: 'Lvl 12',
          imagePath: 'assets/images/toba.jpg',
          title: 'Danau Toba',
          caption: 'Menjelajahi keindahan Danau Toba yang menakjubkan!',
          hashtags: ['#DanauToba', '#SumateraUtara'],
          likesCount: 2400,
          commentsCount: 18,
          timeAgo: '2 jam yang lalu',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FeedPostCard(
                  post: post,
                  isLiked: false,
                  isSaved: false,
                  commentCount: 18,
                  onLike: () {},
                  onComment: () {},
                  onShare: () {},
                  onSave: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Laporkan'), findsOneWidget);
        expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
        expect(find.text('Simpan'), findsNothing);
        expect(find.text('Bagikan'), findsNothing);

        await tester.tap(find.text('Laporkan'));
        await tester.pumpAndSettle();

        expect(find.byType(FeedReportPostView), findsOneWidget);
      },
    );

    testWidgets(
      'FeedReportPostView renders simplified UI without verbose banner and submits report',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const post = FeedPost(
          id: 'test-p1',
          authorId: 'u1',
          author: 'Rakhuy Explorer',
          handle: '@rakhawav',
          avatarPath: 'assets/images/user1.png',
          location: 'Danau Toba, Sumatera Utara',
          level: 'Lvl 12',
          imagePath: 'assets/images/toba.jpg',
          title: 'Danau Toba',
          caption: 'Menjelajahi keindahan Danau Toba yang menakjubkan!',
          hashtags: ['#DanauToba', '#SumateraUtara'],
          likesCount: 2400,
          commentsCount: 18,
          timeAgo: '2 jam yang lalu',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [apiClientProvider.overrideWithValue(fakeReportClient())],
            child: const MaterialApp(home: FeedReportPostView(post: post)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Laporkan Postingan'), findsOneWidget);
        expect(find.text('Alasan Pelaporan'), findsOneWidget);
        expect(find.text('Konten / Foto Tidak Pantas'), findsOneWidget);
        expect(find.text('Catatan Tambahan (Opsional)'), findsOneWidget);
        expect(find.text('Bukti Foto (Opsional)'), findsOneWidget);
        expect(find.text('Kirim Laporan'), findsOneWidget);

        expect(find.text('PATROLI KOMUNITAS'), findsNothing);
        expect(find.text('Bantu Kami Menjaga Komunitas Feeds!'), findsNothing);

        await tester.tap(find.text('Kirim Laporan'));
        await tester.pumpAndSettle();

        expect(find.text('Sukses'), findsOneWidget);
        expect(find.text('Selesai'), findsOneWidget);
      },
    );

    testWidgets('FeedStoryView has no chat or reply bar feature', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: FeedStoryView(initialIndex: 1)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FeedStoryView), findsOneWidget);
      expect(find.textContaining('Kirim pesan'), findsNothing);
      expect(find.byIcon(Icons.send_rounded), findsNothing);
    });

    testWidgets(
      'FeedAddStoryView renders Camera, Gallery, and disabled share button without photo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedAddStoryView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kamera'), findsOneWidget);
        expect(find.text('Galeri'), findsOneWidget);
        expect(find.text('Foto · 1/1'), findsOneWidget);
        expect(find.text('Buka Pengaturan'), findsOneWidget);
        expect(find.text('Video'), findsNothing);
        expect(find.text('Draf'), findsNothing);

        final shareButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Bagikan Story'),
        );
        expect(shareButton.onPressed, isNull);
      },
    );

    testWidgets(
      'Tapping Your Story allows viewing own story with Post Story Baru option',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedsMainView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ceritamu'), findsOneWidget);
        await tester.tap(find.text('Ceritamu'));
        await tester.pumpAndSettle();

        expect(find.text('Lihat Cerita Saya'), findsOneWidget);
        expect(find.text('Post Story Baru'), findsOneWidget);

        await tester.tap(find.text('Lihat Cerita Saya'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(FeedStoryView), findsOneWidget);
        expect(find.text('Post Story Baru'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedStoryView allows deleting own story item with confirmation dialog',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: FeedStoryView(initialIndex: 0)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byTooltip('Hapus Cerita'), findsOneWidget);
        await tester.tap(find.byTooltip('Hapus Cerita'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Hapus Cerita Ini?'), findsOneWidget);
        expect(find.text('Batal'), findsOneWidget);
        expect(find.text('Hapus'), findsOneWidget);

        await tester.tap(find.text('Hapus'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      },
    );

    testWidgets(
      'FeedStoryView displays story viewers pill and opens viewers sheet',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: FeedStoryView(initialIndex: 0)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.textContaining('Dilihat'), findsOneWidget);
        await tester.tap(find.textContaining('Dilihat'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Penjelajah'), findsWidgets);
        expect(find.text('Rakhuy Explorer'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedPostCard 3-dots popup on own post shows Hapus Postingan and allows deletion',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(feedsViewModelProvider.notifier)
            .addPost(
              imagePath: 'assets/images/feeds/feed_danau_toba.png',
              caption: 'Postingan unik untuk dihapus',
              location: 'Lokasi Uji Coba',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedsMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Postingan unik untuk dihapus'), findsOneWidget);
        final popupFinder = find.byIcon(Icons.more_vert_rounded).first;
        await tester.tap(popupFinder);
        await tester.pumpAndSettle();

        expect(find.text('Hapus Postingan'), findsOneWidget);
        await tester.tap(find.text('Hapus Postingan'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Postingan?'), findsOneWidget);
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(find.text('Postingan unik untuk dihapus'), findsNothing);
      },
    );

    testWidgets(
      'Comments sheet shows delete button for own comment and removes comment on confirm',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final post = container.read(feedsViewModelProvider).posts.first;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => ElevatedButton(
                    onPressed: () {
                      FeedInteractionSheets.showComments(
                        context: context,
                        ref: ref,
                        post: post,
                      );
                    },
                    child: const Text('Buka Komentar'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Komentar'));
        await tester.pumpAndSettle();

        final inputFinder = find.byType(TextField);
        await tester.enterText(inputFinder, 'Komentar saya sendiri');
        await tester.testTextInput.receiveAction(TextInputAction.send);
        await tester.pumpAndSettle();

        expect(find.text('Komentar saya sendiri'), findsOneWidget);
        final deleteCommentFinder = find
            .byIcon(Icons.delete_outline_rounded)
            .first;
        await tester.tap(deleteCommentFinder);
        await tester.pumpAndSettle();

        expect(find.text('Hapus Komentar?'), findsOneWidget);
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(find.text('Komentar saya sendiri'), findsNothing);
      },
    );

    testWidgets(
      'FeedsNotificationsView marks all notifications as read on button tap',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: FeedsNotificationsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.done_all_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Sukses'), findsOneWidget);
        expect(
          find.text('Semua notifikasi telah ditandai sebagai dibaca.'),
          findsOneWidget,
        );
        expect(find.text('Selesai'), findsOneWidget);

        await tester.tap(find.text('Selesai'));
        await tester.pumpAndSettle();
        expect(find.text('Sukses'), findsNothing);
      },
    );

    testWidgets(
      'FeedOtherUserProfileView app bar popup menu shows Laporkan and Blokir',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: FeedOtherUserProfileView(userId: 'rakhuy'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Laporkan Profil'), findsOneWidget);
        expect(find.text('Blokir Pengguna'), findsOneWidget);

        await tester.tap(find.text('Blokir Pengguna'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Blokir Rakhuy Explorer?'), findsOneWidget);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'FeedOtherUserProfileView navigates to FeedReportUserView and submits report',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [apiClientProvider.overrideWithValue(fakeReportClient())],
            child: const MaterialApp(
              home: FeedOtherUserProfileView(userId: 'rakhuy'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Laporkan Profil'));
        await tester.pumpAndSettle();

        expect(find.byType(FeedReportUserView), findsOneWidget);
        expect(find.text('Laporkan Penjelajah'), findsOneWidget);
        expect(find.text('Rakhuy Explorer'), findsOneWidget);
        expect(find.text('Akun Palsu / Peniruan Identitas'), findsOneWidget);
        expect(find.text('Foto Profil Tidak Pantas'), findsOneWidget);

        await tester.tap(find.text('Foto Profil Tidak Pantas'));
        await tester.pumpAndSettle();

        final inputFinder = find.byType(TextField);
        await tester.enterText(inputFinder, 'Akun ini memakai foto orang lain');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Laporan'));
        await tester.pumpAndSettle();

        expect(find.text('Sukses'), findsOneWidget);
        expect(
          find.textContaining(
            'Laporan untuk "Foto Profil Tidak Pantas" terhadap Rakhuy Explorer berhasil dikirim',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Selesai'));
        await tester.pumpAndSettle();

        expect(find.byType(FeedReportUserView), findsNothing);
      },
    );

    testWidgets(
      'FeedCreatePostView shows Kamera and Galeri HP options in photo sheet',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedCreatePostView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('+Foto'));
        await tester.pumpAndSettle();

        expect(find.text('Tambah Foto Petualangan'), findsOneWidget);
        expect(find.text('Kamera'), findsOneWidget);
        expect(find.text('Galeri HP'), findsOneWidget);
      },
    );

    testWidgets('FeedReportPostView opens source selector on + Bukti tap', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const post = FeedPost(
        id: 'test-p1',
        authorId: 'u1',
        author: 'Rakhuy Explorer',
        handle: '@rakhawav',
        avatarPath: 'assets/images/user1.png',
        location: 'Danau Toba, Sumatera Utara',
        level: 'Lvl 12',
        imagePath: 'assets/images/feeds/feed_danau_toba.png',
        title: 'Danau Toba',
        caption: 'Uji coba bukti',
        hashtags: ['#DanauToba'],
        likesCount: 2400,
        commentsCount: 18,
        timeAgo: '1 jam yang lalu',
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: FeedReportPostView(post: post)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Bukti'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Bukti Foto'), findsOneWidget);
      expect(find.text('Ambil dari Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
    });
  });
}
