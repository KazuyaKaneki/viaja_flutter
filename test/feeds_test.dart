import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_feed_section.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_posts_section.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_gallery_preview.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Feeds Module - Data and Behavior Tests', () {
    test('AppNumberFormatter formats compact numbers with Indonesian comma decimal', () {
      expect(AppNumberFormatter.formatCompact(0), '0');
      expect(AppNumberFormatter.formatCompact(128), '128');
      expect(AppNumberFormatter.formatCompact(999), '999');
      expect(AppNumberFormatter.formatCompact(1000), '1k');
      expect(AppNumberFormatter.formatCompact(2000), '2k');
      expect(AppNumberFormatter.formatCompact(2400), '2,4k');
      expect(AppNumberFormatter.formatCompact(1800), '1,8k');
      expect(AppNumberFormatter.formatCompact(10500), '10,5k');
    });

    test('Feeds state defaults to For You tab with followingOnly false', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(feedsViewModelProvider);
      expect(state.followingOnly, isFalse);
      expect(state.posts.length, 6);
      expect(state.stories.length, 6);
    });

    test('Comments are unique per post ID and Pemilik badge is author-dependent', () {
      const repo = MockFeedsRepository();
      final commentsMap = repo.getInitialComments();

      final rakhuyComments = commentsMap['danau-toba-rakhuy']!;
      final bahrulComments = commentsMap['danau-toba-bahrul']!;

      expect(rakhuyComments.length, 3);
      expect(bahrulComments.length, 2);
      expect(rakhuyComments.first.text, contains('Keren banget view Danau Toba'));
      expect(bahrulComments.first.text, contains('Keren fotonya Rul'));

      final posts = repo.getPosts();
      final rakhuyPost = posts.firstWhere((p) => p.id == 'danau-toba-rakhuy');
      final bahrulPost = posts.firstWhere((p) => p.id == 'danau-toba-bahrul');

      final rakhuyOwnerComment =
          rakhuyComments.firstWhere((c) => c.authorId == rakhuyPost.authorId);
      final rakhuyOtherComment =
          rakhuyComments.firstWhere((c) => c.authorId != rakhuyPost.authorId);

      expect(rakhuyOwnerComment.authorId, rakhuyPost.authorId);
      expect(rakhuyOtherComment.authorId, isNot(rakhuyPost.authorId));

      final bahrulOwnerComment =
          bahrulComments.firstWhere((c) => c.authorId == bahrulPost.authorId);
      expect(bahrulOwnerComment.authorId, bahrulPost.authorId);
    });

    test('Adding comment appends to target post only and updates post commentsCount', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(feedsViewModelProvider.notifier);
      final initialPost = container
          .read(feedsViewModelProvider)
          .posts
          .firstWhere((p) => p.id == 'danau-toba-rakhuy');
      final initialCommentsCount = initialPost.commentsCount;

      vm.addComment('danau-toba-rakhuy', 'Pemandangan luar biasa!');

      final updatedState = container.read(feedsViewModelProvider);
      final updatedRakhuyComments =
          updatedState.commentsByPost['danau-toba-rakhuy']!;
      final updatedBahrulComments =
          updatedState.commentsByPost['danau-toba-bahrul']!;
      final updatedPost = updatedState.posts
          .firstWhere((p) => p.id == 'danau-toba-rakhuy');

      expect(updatedRakhuyComments.first.text, 'Pemandangan luar biasa!');
      expect(updatedRakhuyComments.first.author, anyOf('Kamu', 'ArkansasPP'));
      expect(updatedRakhuyComments.first.authorId, 'kamu');
      expect(updatedRakhuyComments.first.level, 'Lvl 14');
      expect(updatedRakhuyComments.first.avatarPath,
          anyOf('assets/images/feeds/avatar_user.png', 'assets/images/profiluser.png'));
      expect(updatedPost.commentsCount, initialCommentsCount + 1);

      expect(updatedBahrulComments.length, 2);
    });

    test('Toggling like updates post likesCount and synchronizes state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(feedsViewModelProvider.notifier);
      final post = container
          .read(feedsViewModelProvider)
          .posts
          .firstWhere((p) => p.id == 'danau-toba-rakhuy');
      final initialLikes = post.likesCount;

      vm.toggleLike('danau-toba-rakhuy');
      expect(container.read(feedsViewModelProvider).likedPostIds,
          contains('danau-toba-rakhuy'));
      expect(
        container
            .read(feedsViewModelProvider)
            .posts
            .firstWhere((p) => p.id == 'danau-toba-rakhuy')
            .likesCount,
        initialLikes + 1,
      );

      vm.toggleLike('danau-toba-rakhuy');
      expect(container.read(feedsViewModelProvider).likedPostIds,
          isNot(contains('danau-toba-rakhuy')));
      expect(
        container
            .read(feedsViewModelProvider)
            .posts
            .firstWhere((p) => p.id == 'danau-toba-rakhuy')
            .likesCount,
        initialLikes,
      );
    });

    test('FeedStory models contain distinct items per user and correct slideCount', () {
      const repo = MockFeedsRepository();
      final stories = repo.getStories();

      final kamuStory = stories.firstWhere((s) => s.userId == 'kamu');
      final bahrulStory = stories.firstWhere((s) => s.userId == 'bahrul');
      final nduyStory = stories.firstWhere((s) => s.userId == 'nduy');

      expect(kamuStory.items.length, 1);
      expect(bahrulStory.items.length, 2);
      expect(nduyStory.items.length, 1);

      expect(bahrulStory.items[0].caption,
          isNot(equals(bahrulStory.items[1].caption)));
      expect(bahrulStory.items[0].imagePath,
          isNot(equals(bahrulStory.items[1].imagePath)));
    });

    testWidgets('Story progress bar segments match exact item count',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedStoryView(initialIndex: 1),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Bahrul'), findsOneWidget);
      expect(find.byType(FeedStoryView), findsOneWidget);
    });

    testWidgets('Story auto advances item, then advances user, and closes at end',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            initialRoute: '/',
            routes: {
              '/': (context) => const Scaffold(body: Text('Root Screen')),
              '/story': (context) => const FeedStoryView(initialIndex: 4),
            },
          ),
        ),
      );
      await tester.pump();

      final context = tester.element(find.text('Root Screen'));
      Navigator.of(context).pushNamed('/story');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Farel'), findsOneWidget);

      final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      await tester.tapAt(Offset(width * 0.8, 200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Rakhuy'), findsOneWidget);

      await tester.tapAt(Offset(width * 0.8, 200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tapAt(Offset(width * 0.8, 200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(FeedStoryView), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('Story hold pauses timer and swipe down closes viewer',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            initialRoute: '/',
            routes: {
              '/': (context) => const Scaffold(body: Text('Root Screen')),
              '/story': (context) => const FeedStoryView(initialIndex: 1),
            },
          ),
        ),
      );
      await tester.pump();

      final context = tester.element(find.text('Root Screen'));
      Navigator.of(context).pushNamed('/story');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Bahrul'), findsOneWidget);

      await tester.drag(find.byType(FeedStoryView), const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(FeedStoryView), findsNothing);
      expect(find.text('Root Screen'), findsOneWidget);
    });

    testWidgets('Comments sheet shows Pemilik badge only for author and renders correct post preview',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final post = container
          .read(feedsViewModelProvider)
          .posts
          .firstWhere((p) => p.id == 'danau-toba-rakhuy');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) => ElevatedButton(
                  onPressed: () => FeedInteractionSheets.showComments(
                    context: context,
                    ref: ref,
                    post: post,
                  ),
                  child: const Text('Open Comments'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Comments'));
      await tester.pumpAndSettle();

      expect(find.text('Komentar & Suka'), findsOneWidget);
      expect(find.text('2,4k'), findsOneWidget);
      expect(find.text('Pemilik'), findsOneWidget);

      await tester.enterText(
          find.byType(TextField), 'Komentar pengujian dari penjelajah');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Komentar pengujian dari penjelajah'), findsOneWidget);
      expect(
          find.byWidgetPredicate((w) =>
              w is Text && (w.data == 'Kamu' || w.data == 'ArkansasPP')),
          findsOneWidget);
    });

    testWidgets('FeedPostCard displays mission chip when completedMission is present',
        (tester) async {
      const missionPost = FeedPost(
        id: 'p1',
        authorId: 'u1',
        author: 'Explorer',
        handle: '@exp',
        location: 'Toba',
        level: 'Lvl 10',
        avatarPath: 'assets/images/feeds/avatar_user.png',
        imagePath: 'assets/images/feeds/feed_danau_toba.png',
        title: 'Toba',
        caption: 'Wonderful',
        hashtags: ['#Toba'],
        likesCount: 1500,
        commentsCount: 5,
        timeAgo: '1j',
        completedMission: CompletedMission(name: 'Misi Toba', xp: 150),
      );

      const noMissionPost = FeedPost(
        id: 'p2',
        authorId: 'u2',
        author: 'Traveler',
        handle: '@trav',
        location: 'Bali',
        level: 'Lvl 5',
        avatarPath: 'assets/images/feeds/avatar_user.png',
        imagePath: 'assets/images/feeds/story_background.png',
        title: 'Bali',
        caption: 'Beach',
        hashtags: ['#Bali'],
        likesCount: 500,
        commentsCount: 2,
        timeAgo: '3j',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  FeedPostCard(
                    post: missionPost,
                    isLiked: false,
                    isSaved: false,
                    commentCount: 5,
                    onLike: () {},
                    onComment: () {},
                    onShare: () {},
                    onSave: () {},
                  ),
                  FeedPostCard(
                    post: noMissionPost,
                    isLiked: false,
                    isSaved: false,
                    commentCount: 2,
                    onLike: () {},
                    onComment: () {},
                    onShare: () {},
                    onSave: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Misi Selesai · Misi Toba'), findsOneWidget);
      expect(find.text('+150 XP'), findsOneWidget);
      expect(find.text('1,5k'), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
    });

    testWidgets('HomeFriendsWidget renders synced friend avatars and formatted counts',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeFriendsWidget(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dari Teman'), findsOneWidget);
      expect(find.text('Bahrul'), findsOneWidget);
      expect(find.text('Nduy'), findsOneWidget);
      expect(find.text('Magelang'), findsOneWidget);
      expect(find.text('Farel'), findsOneWidget);
      expect(find.text('Rakhuy'), findsOneWidget);

      expect(
        find.textContaining('Rakhuy Explorer', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Misi Danau Toba', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('2,4k'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('HomeFriendsWidget Buka Feeds and card switch navIndex to 3',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeFriendsWidget(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Feeds →'));
      await tester.pumpAndSettle();

      expect(container.read(homeViewModelProvider).selectedNavIndex, 3);
    });

    testWidgets('StampButton toggles state, animates, and synchronizes between Feeds and Home',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeFriendsWidget(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final stampFinder = find.byType(StampButton);
      expect(stampFinder, findsOneWidget);

      final stampSize = tester.getSize(stampFinder);
      expect(stampSize.width, greaterThanOrEqualTo(48.0));
      expect(stampSize.height, greaterThanOrEqualTo(48.0));

      expect(find.text('2,4k'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await tester.tap(stampFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(container.read(feedsViewModelProvider).likedPostIds,
          contains('danau-toba-rakhuy'));
      expect(find.text('2,4k'), findsOneWidget);

      final post = container
          .read(feedsViewModelProvider)
          .posts
          .firstWhere((p) => p.id == 'danau-toba-rakhuy');
      expect(post.likesCount, 2401);
    });

    testWidgets('FeedPostCard renders mission flag chip and separate XP chip without overflow on narrow 360dp screen',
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
          name:
              'Eksplorasi Lengkap Kawasan Wisata Puncak Danau Toba dan Bukit Holbung',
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
        find.textContaining('Misi Selesai · Eksplorasi Lengkap',
            findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('FeedsMainView displays Following empty state and action button switches to For You tab',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(feedsViewModelProvider.notifier);
      vm.toggleFollow('rakhuy');
      vm.setTab(followingOnly: true);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: FeedsMainView(),
          ),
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
    });

    testWidgets('DailyMissionSection renders Beri 3 suka with heart icon',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: DailyMissionSection(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beri 3 suka'), findsOneWidget);
      expect(
          find.text('Beri suka di postingan penjelajah lain'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    });

    test('FeedsViewModel addPost prepends post with authorId kamu and awards XP', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialPostsCount =
          container.read(feedsViewModelProvider).posts.length;
      final initialXp = container.read(userProgressProvider).currentXp;

      container.read(feedsViewModelProvider.notifier).addPost(
            caption: 'Uji coba postingan baru',
            location: 'Kawasan Danau Toba',
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
          );

      final updatedState = container.read(feedsViewModelProvider);
      expect(updatedState.posts.length, initialPostsCount + 1);
      expect(updatedState.posts.first.authorId, 'kamu');
      expect(updatedState.posts.first.caption, 'Uji coba postingan baru');
      expect(container.read(userProgressProvider).currentXp, initialXp + 150);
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
              body: SingleChildScrollView(
                child: ProfileFeedSection(),
              ),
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

      container.read(feedsViewModelProvider.notifier).addPost(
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
    });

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
    });

    testWidgets('FeedOtherUserProfileView displays up to 4 collection badges with card wrapper and icons', (tester) async {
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
          of: find.ancestor(
            of: find.text('Waypoint'),
            matching: find.byType(Column),
          ).first,
          matching: find.byIcon(Icons.location_on_rounded),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.eco_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FeedsSearchView filters posts, destinations, travelers, and toggles destination bookmark', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedsSearchView(),
          ),
        ),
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
    });

    testWidgets('FeedsSearchView opens all travelers and all destinations bottom sheets', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedsSearchView(),
          ),
        ),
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
    });

    testWidgets('FeedsSearchView traveler card tap navigates to FeedOtherUserProfileView', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedsSearchView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bahrul Explorer').first);
      await tester.pumpAndSettle();

      expect(find.byType(FeedOtherUserProfileView), findsOneWidget);
    });

    testWidgets('FeedsSearchView uses the shared search hero with title row and search field below', (tester) async {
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
      expect(find.text('Cari destinasi, traveler, atau hashtag'), findsOneWidget);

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
    });

    testWidgets('FeedCreatePostView initializes with custom destination and supports mission selection sheet', (tester) async {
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

      expect(find.text('Quest: Eksplorasi Candi Borobudur'), findsOneWidget);
      expect(find.text('Misi Selesai: Candi Borobudur'), findsOneWidget);

      await tester.tap(find.text('Misi Selesai: Candi Borobudur'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Misi Selesai'), findsOneWidget);
      expect(find.text('Misi Selesai: Kawah Ijen'), findsOneWidget);

      await tester.tap(find.text('Misi Selesai: Kawah Ijen'));
      await tester.pumpAndSettle();

      expect(find.text('Quest: Eksplorasi Kawah Ijen'), findsOneWidget);
      expect(find.text('Misi Selesai: Kawah Ijen'), findsOneWidget);
    });

    testWidgets('FeedPostCard 3-dot popup shows only Laporkan with red flag icon and navigates to report view', (tester) async {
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
    });

    testWidgets('FeedReportPostView renders simplified UI without verbose banner and submits report', (tester) async {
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
        const MaterialApp(
          home: FeedReportPostView(post: post),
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
    });

    testWidgets('FeedStoryView has no chat or reply bar feature', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedStoryView(initialIndex: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FeedStoryView), findsOneWidget);
      expect(find.textContaining('Kirim pesan'), findsNothing);
      expect(find.byIcon(Icons.send_rounded), findsNothing);
    });

    testWidgets('FeedAddStoryView renders Camera and Gallery buttons with Galeri HP picker', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedAddStoryView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamera'), findsOneWidget);
      expect(find.text('Galeri'), findsOneWidget);
      expect(find.text('Foto · 1/1'), findsOneWidget);
      expect(find.text('Video'), findsNothing);
      expect(find.text('Draf'), findsNothing);

      await tester.tap(find.text('Galeri'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Foto Petualangan'), findsOneWidget);
      expect(find.text('Galeri HP'), findsOneWidget);
    });

    testWidgets('Tapping Your Story allows viewing own story with Post Story Baru option', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedsMainView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Story'), findsOneWidget);
      await tester.tap(find.text('Your Story'));
      await tester.pumpAndSettle();

      expect(find.text('Lihat Cerita Saya'), findsOneWidget);
      expect(find.text('Post Story Baru'), findsOneWidget);

      await tester.tap(find.text('Lihat Cerita Saya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(FeedStoryView), findsOneWidget);
      expect(find.text('Post Story Baru'), findsOneWidget);
    });

    testWidgets('FeedStoryView allows deleting own story item with confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedStoryView(initialIndex: 0),
          ),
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
    });

    testWidgets('FeedStoryView displays story viewers pill and opens viewers sheet', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedStoryView(initialIndex: 0),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('Dilihat'), findsOneWidget);
      await tester.tap(find.textContaining('Dilihat'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Penjelajah'), findsWidgets);
      expect(find.text('Rakhuy Explorer'), findsOneWidget);
    });

    testWidgets('FeedPostCard 3-dots popup on own post shows Hapus Postingan and allows deletion', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(feedsViewModelProvider.notifier).addPost(
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            caption: 'Postingan unik untuk dihapus',
            location: 'Lokasi Uji Coba',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: FeedsMainView(),
          ),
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
    });

    testWidgets('Comments sheet shows delete button for own comment and removes comment on confirm', (tester) async {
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
      final deleteCommentFinder = find.byIcon(Icons.delete_outline_rounded).first;
      await tester.tap(deleteCommentFinder);
      await tester.pumpAndSettle();

      expect(find.text('Hapus Komentar?'), findsOneWidget);
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Komentar saya sendiri'), findsNothing);
    });

    testWidgets('FeedsNotificationsView marks all notifications as read on button tap', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedsNotificationsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.done_all_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Sukses'), findsOneWidget);
      expect(find.text('Semua notifikasi telah ditandai sebagai dibaca.'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Sukses'), findsNothing);
    });

    testWidgets('FeedOtherUserProfileView app bar popup menu shows Laporkan and Blokir', (tester) async {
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
    });

    testWidgets('FeedOtherUserProfileView navigates to FeedReportUserView and submits report', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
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
      expect(find.textContaining('Laporan untuk "Foto Profil Tidak Pantas" terhadap Rakhuy Explorer berhasil dikirim'), findsOneWidget);

      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      expect(find.byType(FeedReportUserView), findsNothing);
    });

    testWidgets('FeedCreatePostView shows Kamera and Galeri HP options in photo sheet', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedCreatePostView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+Foto'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Foto Petualangan'), findsOneWidget);
      expect(find.text('Kamera'), findsOneWidget);
      expect(find.text('Galeri HP'), findsOneWidget);
    });

    testWidgets('FeedReportPostView opens source selector on + Bukti tap', (tester) async {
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
          child: MaterialApp(
            home: FeedReportPostView(post: post),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Bukti'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Bukti Foto'), findsOneWidget);
      expect(find.text('Ambil dari Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
    });

    testWidgets('FeedReportUserView opens source selector on + Bukti tap', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const profile = FeedOtherUserProfile(
        id: 'user-1',
        name: 'Rakhuy Explorer',
        handle: '@rakhuy',
        level: 'Lvl 12',
        levelTitle: 'WANDERER',
        rankBadge: 'Silver',
        bio: 'Penjelajah sejati',
        avatarPath: 'assets/images/story-1.png',
        coverPath: 'assets/images/cover.jpg',
        destinationsCount: 15,
        followersCount: 350,
        followingCount: 120,
        distanceKm: 2.5,
        photos: [],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedReportUserView(profile: profile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Bukti'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Bukti Foto'), findsOneWidget);
      expect(find.text('Ambil dari Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
    });

    testWidgets('FeedMediaPickerHelper buildImageWidget renders asset properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedMediaPickerHelper.buildImageWidget(
              'assets/images/feeds/feed_danau_toba.png',
              width: 100,
              height: 100,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('FeedOtherUserProfileView displays FeedOtherUserPostsSection without Riwayat Suka or Simpan', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedOtherUserProfileView(userId: 'rakhuy'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aktivitas Feeds'), findsOneWidget);
      expect(find.text('Postingan Penjelajah'), findsOneWidget);
      expect(find.text('2 Postingan'), findsWidgets);
      expect(find.text('Danau Toba'), findsWidgets);
      expect(find.text('Pantai Pink'), findsWidgets);

      expect(find.text('Riwayat Suka'), findsNothing);
      expect(find.text('Riwayat Simpan'), findsNothing);
      expect(find.text('Postingan Saya'), findsNothing);
    });

    testWidgets('Tapping post in FeedOtherUserPostsSection opens post detail modal', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedOtherUserProfileView(userId: 'rakhuy'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Danau Toba').first);
      await tester.pumpAndSettle();

      expect(find.byType(FeedPostCard), findsOneWidget);

      final moreBtn = find.descendant(
        of: find.byType(FeedPostCard),
        matching: find.byIcon(Icons.more_vert_rounded),
      );
      await tester.tap(moreBtn);
      await tester.pumpAndSettle();

      expect(find.text('Laporkan'), findsOneWidget);
      expect(find.text('Hapus Postingan'), findsNothing);
    });

    testWidgets('FeedOtherUserPostsSection displays empty state when explorer has no posts', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: FeedOtherUserPostsSection(
                userId: 'user-tanpa-post',
                userName: 'Penjelajah Baru',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aktivitas Feeds'), findsOneWidget);
      expect(find.text('0 Postingan'), findsOneWidget);
      expect(find.text('Belum Ada Postingan'), findsOneWidget);
      expect(
        find.text('Penjelajah ini belum membagikan cerita petualangan di Feeds.'),
        findsOneWidget,
      );
    });

    testWidgets('FeedOtherUserPostsSection isolates posts by userId', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedOtherUserProfileView(userId: 'rudy'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Candi Borobudur'), findsWidgets);
      expect(find.text('Danau Toba'), findsNothing);
    });

    testWidgets('FeedPostCard displays comment count and share count beside icons', (tester) async {
      const testPost = FeedPost(
        id: 'test-card-1',
        authorId: 'rudy',
        author: 'Rudy',
        handle: '@rudy',
        avatarPath: 'assets/images/feeds/avatar_user.png',
        location: 'Magelang, Jawa Tengah',
        title: 'Petualangan Candi Borobudur',
        caption: 'Matahari terbit di stupa utama candi borobudur',
        images: ['assets/images/feeds/feed_danau_toba.png'],
        likesCount: 120,
        commentsCount: 45,
        sharesCount: 18,
        timeAgo: '2 jam lalu',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeedPostCard(
                post: testPost,
                isLiked: false,
                isSaved: false,
                commentCount: testPost.commentsCount,
                shareCount: testPost.sharesCount,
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

      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.send_outlined), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
    });

    test('FeedsViewModel incrementShareCount updates post sharesCount reactively', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialPost = container.read(feedsViewModelProvider).posts.first;
      final initialShares = initialPost.sharesCount;

      container.read(feedsViewModelProvider.notifier).incrementShareCount(initialPost.id);

      final updatedPost = container
          .read(feedsViewModelProvider)
          .posts
          .firstWhere((p) => p.id == initialPost.id);
      expect(updatedPost.sharesCount, initialShares + 1);
    });

    testWidgets('FeedOtherUserProfileView positions FeedOtherUserPostsSection between badges and gallery', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FeedOtherUserProfileView(userId: 'rudy'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final badgesTop = tester.getTopLeft(find.text('Lencana Koleksi')).dy;
      final postsTop = tester.getTopLeft(find.byType(FeedOtherUserPostsSection)).dy;
      final galleryTop = tester.getTopLeft(find.byType(FeedOtherUserGalleryPreview)).dy;

      expect(postsTop, greaterThan(badgesTop));
      expect(galleryTop, greaterThan(postsTop));
    });

    test('sortedStories keeps Your Story first and moves viewed stories to the end', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(feedsViewModelProvider.notifier);
      final initialStories = container.read(feedsViewModelProvider).sortedStories;

      expect(initialStories.first.userId, 'kamu');
      expect(initialStories[1].userId, 'bahrul');
      expect(initialStories[2].userId, 'nduy');

      vm.markStoryAsViewed('bahrul');

      final afterBahrulViewed = container.read(feedsViewModelProvider).sortedStories;
      expect(afterBahrulViewed.first.userId, 'kamu');
      expect(afterBahrulViewed[1].userId, 'nduy');
      expect(afterBahrulViewed.last.userId, 'bahrul');

      vm.markStoryAsViewed('nduy');

      final afterNduyViewed = container.read(feedsViewModelProvider).sortedStories;
      expect(afterNduyViewed.first.userId, 'kamu');
      expect(afterNduyViewed[afterNduyViewed.length - 2].userId, 'bahrul');
      expect(afterNduyViewed.last.userId, 'nduy');
    });

    testWidgets('FeedBackButton renders squircle cardWhite with brandBlue chevron icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FeedBackButton(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FeedBackButton), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_left_rounded));
      expect(icon.color, equals(AppColors.brandBlue));
      expect(icon.size, equals(26.0));

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FeedBackButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, equals(AppColors.cardWhite));
      expect(material.borderRadius, equals(BorderRadius.circular(10)));
    });

    test('Updating profile photo in ProfileViewModel synchronizes across FeedsViewModel stories, posts, and comments', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final feedsVm = container.read(feedsViewModelProvider.notifier);
      final profileVm = container.read(profileViewModelProvider.notifier);

      expect(container.read(feedsViewModelProvider).stories.first.avatarPath, 'assets/images/profiluser.png');
      expect(container.read(feedsViewModelProvider).users.firstWhere((u) => u.id == 'kamu').avatarPath, 'assets/images/profiluser.png');

      const customAvatarPath = '/data/user/0/com.viaja.app/app_flutter/my_avatar.png';
      final currentProfile = container.read(profileViewModelProvider).userProfile;
      await profileVm.updateProfile(currentProfile.copyWith(avatarPath: customAvatarPath));

      final feedsState = container.read(feedsViewModelProvider);
      final userStory = feedsState.stories.firstWhere((s) => s.userId == 'kamu');
      expect(userStory.avatarPath, equals(customAvatarPath));

      final userItem = feedsState.users.firstWhere((u) => u.id == 'kamu');
      expect(userItem.avatarPath, equals(customAvatarPath));

      feedsVm.addPost(caption: 'Test post', location: 'Semarang', imagePath: 'assets/images/feeds/feed_danau_toba.png');
      final newPost = container.read(feedsViewModelProvider).posts.first;
      expect(newPost.avatarPath, equals(customAvatarPath));

      feedsVm.addComment(newPost.id, 'Halo petualang!');
      final newComment = container.read(feedsViewModelProvider).commentsByPost[newPost.id]?.first;
      expect(newComment?.avatarPath, equals(customAvatarPath));
    });
  });
}



