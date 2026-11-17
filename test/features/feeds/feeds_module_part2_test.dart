import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_feed_section.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Feeds Module - Data and Behavior Tests', () {
    testWidgets(
      'FeedPostCard renders mission flag chip and separate XP chip without overflow on narrow 360dp screen',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 2.0, 800 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const longMissionPost = FeedPost(
          id: 'p-long',
          authorId: 'u-long',
          author: 'Rakhuy Explorer',
          handle: '@rakhawav',
          location: 'Danau Toba',
          level: 'Lvl 14',
          avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          title: 'Danau Toba',
          caption: 'Pemandangan indah sekali',
          hashtags: ['#Toba', '#ViajaMisi'],
          likesCount: 2400,
          commentsCount: 3,
          timeAgo: '2j',
          completedMission: CompletedMission(
            name: 'Eksplorasi Lengkap Kawasan Wisata Puncak Danau Toba dan Bukit Holbung',
            xp: 150,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FeedPostCard(
                  post: longMissionPost,
                  isLiked: false,
                  isSaved: false,
                  commentCount: 3,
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

        expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
        expect(find.text('+150 XP'), findsOneWidget);
        expect(
          find.textContaining(
            'Misi Selesai · Eksplorasi Lengkap',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'FeedsMainView displays Following empty state and action button switches to For You tab',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final vm = container.read(feedsViewModelProvider.notifier);
        vm.toggleFollow('rakhuy');
        vm.setTab(followingOnly: true);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedsMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Belum Ada Postingan'), findsOneWidget);
        expect(find.text('Jelajahi Untuk Kamu'), findsOneWidget);

        await tester.tap(find.text('Jelajahi Untuk Kamu'));
        await tester.pumpAndSettle();

        expect(container.read(feedsViewModelProvider).followingOnly, isFalse);
        expect(find.text('Belum Ada Postingan'), findsNothing);
        expect(find.textContaining('Danau Toba'), findsWidgets);
      },
    );

    testWidgets('DailyMissionSection renders Beri 3 suka with heart icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: DailyMissionSection())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beri 3 suka'), findsOneWidget);
      expect(
        find.text('Beri suka di postingan penjelajah lain'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    });

    test('FeedsViewModel addPost prepends a local post with authorId kamu and no local XP', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialPostsCount = container
          .read(feedsViewModelProvider)
          .posts
          .length;
      final initialXp = container.read(userProgressProvider).currentXp;

      container
          .read(feedsViewModelProvider.notifier)
          .addPost(
            caption: 'Uji coba postingan baru',
            location: 'Kawasan Danau Toba',
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
          );

      final updatedState = container.read(feedsViewModelProvider);
      expect(updatedState.posts.length, initialPostsCount + 1);
      expect(updatedState.posts.first.authorId, 'kamu');
      expect(updatedState.posts.first.caption, 'Uji coba postingan baru');
      // XP for posts is given by the server (publishPost), never locally.
      expect(container.read(userProgressProvider).currentXp, initialXp);
    });

    testWidgets(
      'ProfileFeedSection renders Riwayat Suka, Simpan, and dynamically updates Postingan Saya',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(child: ProfileFeedSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Aktivitas Feeds'), findsOneWidget);
        expect(find.text('Riwayat Suka'), findsOneWidget);
        expect(find.text('Riwayat Simpan'), findsOneWidget);
        expect(find.text('Postingan Saya'), findsOneWidget);
        expect(find.text('Belum Ada Postingan'), findsOneWidget);

        container
            .read(feedsViewModelProvider.notifier)
            .addPost(
              caption: 'Postingan Petualangan Saya',
              location: 'Puncak Prau Dieng',
              imagePath: 'assets/images/feeds/feed_danau_toba.png',
            );
        await tester.pumpAndSettle();

        expect(find.text('Belum Ada Postingan'), findsNothing);
        expect(find.text('1 Postingan'), findsOneWidget);
        expect(find.text('Postingan Petualangan Saya'), findsOneWidget);

        final notifier = container.read(feedsViewModelProvider.notifier);
        notifier.addPost(
          caption: 'Postingan Kedua',
          location: 'Pantai Pink',
          imagePath: 'assets/images/destination_pantai_pink.png',
        );
        notifier.addPost(
          caption: 'Postingan Ketiga',
          location: 'Candi Borobudur',
          imagePath: 'assets/images/destination_borobudur.png',
        );
        notifier.addPost(
          caption: 'Postingan Keempat',
          location: 'Kawah Ijen',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
        );
        await tester.pumpAndSettle();

        expect(find.text('4 Postingan'), findsOneWidget);
        expect(find.text('Lihat Semua (4 Postingan)'), findsOneWidget);

        await tester.tap(find.text('Lihat Semua (4 Postingan)'));
        await tester.pumpAndSettle();

        expect(find.text('Semua Postingan Saya'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedPostCard supports swiping multiple photos with counter indicator',
      (tester) async {
        const multiImagePost = FeedPost(
          id: 'post-test-multi',
          authorId: 'kamu',
          author: 'ArkansasPP',
          handle: '@arkansaspp',
          location: 'Danau Toba',
          level: 'Lv.14',
          avatarPath: 'assets/images/feeds/avatar_user.png',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          images: [
            'assets/images/feeds/feed_danau_toba.png',
            'assets/images/destination_pantai_pink.png',
            'assets/images/destination_borobudur.png',
          ],
          title: 'Danau Toba',
          caption: 'Uji coba multi-foto',
          hashtags: ['#Viaja'],
          likesCount: 1,
          commentsCount: 0,
          timeAgo: '1m',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FeedPostCard(
                  post: multiImagePost,
                  isLiked: false,
                  isSaved: false,
                  commentCount: 0,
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

        expect(find.text('1/3'), findsOneWidget);

        await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
        await tester.pumpAndSettle();

        expect(find.text('2/3'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedOtherUserProfileView displays up to 4 collection badges with card wrapper and icons',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: FeedOtherUserProfileView(userId: 'bahrul'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lencana Koleksi'), findsOneWidget);
        expect(find.text('4 Lencana'), findsOneWidget);
        expect(find.text('Borobudur'), findsOneWidget);
        expect(find.text('Suhu Dingin'), findsOneWidget);
        expect(find.text('Waypoint'), findsOneWidget);
        expect(find.text('Biosphere'), findsOneWidget);
        expect(find.byIcon(Icons.star_rounded), findsOneWidget);
        expect(find.byIcon(Icons.ac_unit_rounded), findsOneWidget);
        expect(
          find.descendant(
            of: find
                .ancestor(
                  of: find.text('Waypoint'),
                  matching: find.byType(Column),
                )
                .first,
            matching: find.byIcon(Icons.location_on_rounded),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.eco_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'FeedsSearchView filters posts, destinations, travelers, and toggles destination bookmark',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedsSearchView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rekomendasi Traveler'), findsOneWidget);
        expect(find.text('Destinasi Populer'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Danau');
        await tester.pumpAndSettle();

        expect(find.text('Hasil Pencarian'), findsOneWidget);
        expect(find.text('Postingan Terkait'), findsOneWidget);
        expect(find.byType(FeedPostCard), findsWidgets);

        await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.bookmark_rounded), findsWidgets);
      },
    );

    testWidgets(
      'FeedsSearchView opens all travelers and all destinations bottom sheets',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedsSearchView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lihat Semua').first);
        await tester.pumpAndSettle();

        expect(find.text('Semua Rekomendasi Traveler'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await tester.pumpAndSettle();

        expect(find.text('Semua Rekomendasi Traveler'), findsNothing);

        await tester.tap(find.text('Lihat Semua').last);
        await tester.pumpAndSettle();

        expect(find.text('Semua Destinasi Populer'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedsSearchView traveler card tap navigates to FeedOtherUserProfileView',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: FeedsSearchView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Bahrul Explorer').first);
        await tester.pumpAndSettle();

        expect(find.byType(FeedOtherUserProfileView), findsOneWidget);
      },
    );

    testWidgets(
      'FeedsSearchView uses the shared search hero with title row and search field below',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FeedsSearchView(),
                        ),
                      ),
                      child: const Text('Buka Pencarian'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka Pencarian'));
        await tester.pumpAndSettle();

        expect(find.byType(AppSearchHeader), findsOneWidget);
        expect(find.text('Pencarian Feeds'), findsOneWidget);
        expect(find.byType(SearchBackButton), findsOneWidget);
        expect(find.byIcon(Icons.tune_rounded), findsNothing);
        expect(
          find.text('Cari destinasi, traveler, atau hashtag'),
          findsOneWidget,
        );

        final titleRect = tester.getRect(find.text('Pencarian Feeds'));
        final backRect = tester.getRect(find.byType(SearchBackButton));
        final barRect = tester.getRect(find.byType(AppSearchBar));
        expect(barRect.top, greaterThan(titleRect.bottom));
        expect(barRect.top, greaterThan(backRect.bottom));
        expect(barRect.height, 46);

        await tester.enterText(find.byType(TextField), 'Danau');
        await tester.pumpAndSettle();
        expect(find.text('Hasil Pencarian'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded).first);
        await tester.pumpAndSettle();
        expect(find.text('Hasil Pencarian'), findsNothing);

        await tester.tap(find.byType(SearchBackButton));
        await tester.pumpAndSettle();
        expect(find.byType(FeedsSearchView), findsNothing);
        expect(find.text('Buka Pencarian'), findsOneWidget);
      },
    );

    testWidgets(
      'FeedCreatePostView initializes with custom destination and supports mission selection sheet',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: FeedCreatePostView(
                initialDestinationName: 'Candi Borobudur',
                initialLocation: 'Candi Borobudur, Magelang',
                initialSpot: 'Spot: Pintu Gerbang Utama & Stupa',
                initialImagePath: 'assets/images/destination_borobudur.png',
                initialCaption: 'Pemandangan magis Candi Borobudur',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Quest: Eksplorasi Candi Borobudur'), findsNothing);
        expect(find.text('Misi Selesai: Candi Borobudur'), findsNothing);
        expect(find.text('Lampirkan Misi Selesai'), findsOneWidget);

        await tester.tap(find.text('Lampirkan Misi Selesai'));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Misi Selesai'), findsOneWidget);
        expect(find.text('Misi Selesai: Kawah Ijen'), findsOneWidget);

        await tester.tap(find.text('Misi Selesai: Kawah Ijen'));
        await tester.pumpAndSettle();

        expect(find.text('Quest: Eksplorasi Kawah Ijen'), findsOneWidget);
        expect(find.text('Misi Selesai: Kawah Ijen'), findsOneWidget);
      },
    );
  });
}
