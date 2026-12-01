import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_posts_section.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_gallery_preview.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Feeds Module - Data and Behavior Tests', () {
    testWidgets('Feed gallery category popup filters photos', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: FeedOtherUserGalleryPreview(
                categories: ['Wisata Budaya', 'Gunung & Alam'],
                photos: [
                FeedOtherUserPhoto(
                  id: 'culture',
                  title: 'Candi',
                  location: 'Magelang',
                  date: '2026',
                  likesCount: 2,
                  imagePath: 'assets/images/feeds/feed_danau_toba.png',
                  categoryTag: 'Wisata Budaya',
                ),
                FeedOtherUserPhoto(
                  id: 'nature',
                  title: 'Gunung',
                  location: 'Dieng',
                  date: '2026',
                  likesCount: 1,
                  imagePath: 'assets/images/feeds/feed_danau_toba.png',
                  categoryTag: 'Gunung & Alam',
                ),
              ],
            ),
          ),
        ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Candi'), findsOneWidget);
      expect(find.text('Gunung'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('feed-gallery-category-selector')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wisata Budaya'));
      await tester.pumpAndSettle();

      expect(find.text('Candi'), findsOneWidget);
      expect(find.text('Gunung'), findsNothing);
    });

    testWidgets('FeedReportUserView opens source selector on + Bukti tap', (
      tester,
    ) async {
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
          child: MaterialApp(home: FeedReportUserView(profile: profile)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Bukti'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Bukti Foto'), findsOneWidget);
      expect(find.text('Ambil dari Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
    });

    testWidgets(
      'FeedMediaPickerHelper buildImageWidget renders asset properly',
      (tester) async {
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
      },
    );

    testWidgets(
      'FeedOtherUserProfileView displays FeedOtherUserPostsSection without Riwayat Suka or Simpan',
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
      },
    );

    testWidgets(
      'Tapping post in FeedOtherUserPostsSection opens post detail modal',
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
      },
    );

    testWidgets(
      'FeedOtherUserPostsSection displays empty state when explorer has no posts',
      (tester) async {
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
          find.text(
            'Penjelajah ini belum membagikan cerita petualangan di Feeds.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('FeedOtherUserPostsSection isolates posts by userId', (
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
          child: MaterialApp(home: FeedOtherUserProfileView(userId: 'rudy')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Candi Borobudur'), findsWidgets);
      expect(find.text('Danau Toba'), findsNothing);
    });

    testWidgets(
      'FeedPostCard displays comment count and share count beside icons',
      (tester) async {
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
      },
    );

    test(
      'FeedsViewModel incrementShareCount updates post sharesCount reactively',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final initialPost = container.read(feedsViewModelProvider).posts.first;
        final initialShares = initialPost.sharesCount;

        container
            .read(feedsViewModelProvider.notifier)
            .incrementShareCount(initialPost.id);

        final updatedPost = container
            .read(feedsViewModelProvider)
            .posts
            .firstWhere((p) => p.id == initialPost.id);
        expect(updatedPost.sharesCount, initialShares + 1);
      },
    );

    testWidgets(
      'FeedOtherUserProfileView positions FeedOtherUserPostsSection between badges and gallery',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: FeedOtherUserProfileView(userId: 'rudy')),
          ),
        );
        await tester.pumpAndSettle();

        final badgesTop = tester.getTopLeft(find.text('Lencana Koleksi')).dy;
        final postsTop = tester
            .getTopLeft(find.byType(FeedOtherUserPostsSection))
            .dy;
        final galleryTop = tester
            .getTopLeft(find.byType(FeedOtherUserGalleryPreview))
            .dy;

        expect(postsTop, greaterThan(badgesTop));
        expect(galleryTop, greaterThan(postsTop));
      },
    );

    test('sortedStories keeps Your Story first and moves viewed stories to the end', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(feedsViewModelProvider.notifier);
      final initialStories = container
          .read(feedsViewModelProvider)
          .sortedStories;

      expect(initialStories.first.userId, 'kamu');
      expect(initialStories[1].userId, 'bahrul');
      expect(initialStories[2].userId, 'nduy');

      vm.markStoryAsViewed('bahrul');

      final afterBahrulViewed = container
          .read(feedsViewModelProvider)
          .sortedStories;
      expect(afterBahrulViewed.first.userId, 'kamu');
      expect(afterBahrulViewed[1].userId, 'nduy');
      expect(afterBahrulViewed.last.userId, 'bahrul');

      vm.markStoryAsViewed('nduy');

      final afterNduyViewed = container
          .read(feedsViewModelProvider)
          .sortedStories;
      expect(afterNduyViewed.first.userId, 'kamu');
      expect(afterNduyViewed[afterNduyViewed.length - 2].userId, 'bahrul');
      expect(afterNduyViewed.last.userId, 'nduy');
    });

    testWidgets(
      'FeedBackButton renders squircle cardWhite with brandBlue chevron icon',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: FeedBackButton())),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FeedBackButton), findsOneWidget);
        expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
        final icon = tester.widget<Icon>(
          find.byIcon(Icons.chevron_left_rounded),
        );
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
      },
    );

    test('Updating profile photo in ProfileViewModel synchronizes across FeedsViewModel stories, posts, and comments', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final feedsVm = container.read(feedsViewModelProvider.notifier);
      final profileVm = container.read(profileViewModelProvider.notifier);

      expect(
        container.read(feedsViewModelProvider).stories.first.avatarPath,
        'assets/images/avatar_default.png',
      );
      expect(
        container
            .read(feedsViewModelProvider)
            .users
            .firstWhere((u) => u.id == 'kamu')
            .avatarPath,
        'assets/images/avatar_default.png',
      );

      const customAvatarPath =
          '/data/user/0/com.viaja.app/app_flutter/my_avatar.png';
      final currentProfile = container
          .read(profileViewModelProvider)
          .userProfile;
      await profileVm.updateProfile(
        currentProfile.copyWith(avatarPath: customAvatarPath),
      );

      final feedsState = container.read(feedsViewModelProvider);
      final userStory = feedsState.stories.firstWhere(
        (s) => s.userId == 'kamu',
      );
      expect(userStory.avatarPath, equals(customAvatarPath));

      final userItem = feedsState.users.firstWhere((u) => u.id == 'kamu');
      expect(userItem.avatarPath, equals(customAvatarPath));

      feedsVm.addPost(
        caption: 'Test post',
        location: 'Semarang',
        imagePath: 'assets/images/feeds/feed_danau_toba.png',
      );
      final newPost = container.read(feedsViewModelProvider).posts.first;
      expect(newPost.avatarPath, equals(customAvatarPath));

      feedsVm.addComment(newPost.id, 'Halo petualang!');
      final newComment = container
          .read(feedsViewModelProvider)
          .commentsByPost[newPost.id]
          ?.first;
      expect(newComment?.avatarPath, equals(customAvatarPath));
    });
  });
}
