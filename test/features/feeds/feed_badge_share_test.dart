import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_badge_providers.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';

const _borobudurBadge = FeedBadgeAttachment(
  id: 'borobudur-master-kuil',
  name: 'Borobudur',
  subtitle: 'Master Kuil',
  rarity: FeedBadgeRarity.legendary,
  progressLabel: '5/5',
  iconKey: 'star',
  location: 'Candi Borobudur, Magelang',
);

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('Bagikan lencana ke Feeds', () {
    test('earned badges provider only exposes unlocked profile badges', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final earned = container.read(feedEarnedBadgesProvider);
      final unlockedIds = container
          .read(profileViewModelProvider)
          .badges
          .where((b) => b.isUnlocked)
          .map((b) => b.id)
          .toList();

      expect(earned.map((b) => b.id).toList(), unlockedIds);
      final borobudur = earned.firstWhere(
        (b) => b.id == 'borobudur-master-kuil',
      );
      expect(borobudur.rarity, FeedBadgeRarity.legendary);
      expect(borobudur.rarityLabel, 'Legendary');
      expect(earned.any((b) => b.id == 'sangiran-arkeologi'), isFalse);
    });

    test(
      'addPost with badge only creates post at top of For You and own posts',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final vm = container.read(feedsViewModelProvider.notifier);
        final post = vm.addPost(
          caption: 'Lencana baru!',
          location: 'Candi Borobudur, Magelang',
          badge: _borobudurBadge,
        );

        final state = container.read(feedsViewModelProvider);
        expect(state.posts.first.id, post.id);
        expect(state.posts.first.badge?.id, 'borobudur-master-kuil');
        expect(state.posts.first.allImages, isEmpty);
        expect(vm.visiblePosts.first.id, post.id);
        expect(
          state.posts.where((p) => p.authorId == 'kamu').first.id,
          post.id,
        );
      },
    );

    testWidgets('posting with a badge shows the badge card in the feed', (
      tester,
    ) async {
      _useTallViewport(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(feedsViewModelProvider.notifier)
          .addPost(
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            caption: 'Foto plus lencana',
            location: 'Candi Borobudur, Magelang',
            badge: _borobudurBadge,
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: FeedsMainView()),
        ),
      );
      await tester.pumpAndSettle();

      final firstCard = find.byType(FeedPostCard).first;
      expect(
        find.descendant(
          of: firstCard,
          matching: find.byKey(
            const ValueKey('feed-badge-attachment-borobudur-master-kuil'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: firstCard,
          matching: find.text('Borobudur Master Kuil'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: firstCard, matching: find.text('Legendary')),
        findsOneWidget,
      );
    });

    testWidgets('badge-only post card renders hero badge without photo', (
      tester,
    ) async {
      _useTallViewport(tester);
      const post = FeedPost(
        id: 'badge-only',
        authorId: 'kamu',
        author: 'Kamu',
        handle: '@kamu',
        location: 'Candi Borobudur, Magelang',
        avatarPath: 'assets/images/feeds/avatar_user.png',
        title: 'Candi Borobudur',
        caption: 'Lencana saja',
        likesCount: 0,
        commentsCount: 0,
        timeAgo: 'Baru saja',
        badge: _borobudurBadge,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeedPostCard(
                post: post,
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

      expect(
        find.byKey(
          const ValueKey('feed-badge-attachment-borobudur-master-kuil'),
        ),
        findsOneWidget,
      );
      expect(find.text('LENCANA DIRAIH'), findsOneWidget);
      expect(find.text('Progres 5/5'), findsOneWidget);
      expect(find.byType(AspectRatio), findsNothing);
    });

    testWidgets(
      'create post: Bagikan Lencana picks a badge, can remove it, and publishes it',
      (tester) async {
        _useTallViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedCreatePostView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bagikan Lencana'), findsOneWidget);
        await tester.tap(find.text('Bagikan Lencana'));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Lencana'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('feed-badge-option-sangiran-arkeologi')),
          findsNothing,
        );
        await tester.tap(
          find.byKey(const ValueKey('feed-badge-option-suhu-dingin-puncak-es')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey('feed-badge-attachment-suhu-dingin-puncak-es'),
          ),
          findsOneWidget,
        );
        expect(find.text('Ganti Lencana'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('remove-feed-badge-button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey('feed-badge-attachment-suhu-dingin-puncak-es'),
          ),
          findsNothing,
        );

        await tester.tap(find.text('Bagikan Lencana'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('feed-badge-option-borobudur-master-kuil')),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Publikasikan Postingan'));
        await tester.tap(find.text('Publikasikan Postingan'));
        await tester.pumpAndSettle();
        expect(find.text('Postingan Terbit!'), findsOneWidget);

        final post = container.read(feedsViewModelProvider).posts.first;
        expect(post.authorId, 'kamu');
        expect(post.badge?.id, 'borobudur-master-kuil');
        expect(post.allImages, isNotEmpty);
      },
    );

    testWidgets(
      'create post pre-filled with badge supports badge-only publishing and returns true',
      (tester) async {
        _useTallViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        bool? result;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        result = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => const FeedCreatePostView(
                              initialBadge: _borobudurBadge,
                              initialCaption: 'Caption lencana',
                            ),
                          ),
                        );
                      },
                      child: const Text('Buka'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey('feed-badge-attachment-borobudur-master-kuil'),
          ),
          findsOneWidget,
        );
        expect(find.text('Candi Borobudur, Magelang'), findsWidgets);

        await tester.ensureVisible(find.text('Publikasikan Postingan'));
        await tester.tap(find.text('Publikasikan Postingan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();

        expect(result, isTrue);
        final post = container.read(feedsViewModelProvider).posts.first;
        expect(post.badge?.id, 'borobudur-master-kuil');
        expect(post.caption, 'Caption lencana');
        expect(post.allImages, isEmpty);
      },
    );

    testWidgets(
      'cancelling the create post returns no result and adds no post',
      (tester) async {
        _useTallViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final initialCount = container
            .read(feedsViewModelProvider)
            .posts
            .length;
        final initialXp = container.read(userProgressProvider).weeklyXp;
        bool? result = false;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        result = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => const FeedCreatePostView(
                              initialBadge: _borobudurBadge,
                            ),
                          ),
                        );
                      },
                      child: const Text('Buka'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.chevron_left_rounded));
        await tester.pumpAndSettle();

        expect(result, isNull);
        expect(
          container.read(feedsViewModelProvider).posts.length,
          initialCount,
        );
        expect(container.read(userProgressProvider).weeklyXp, initialXp);
      },
    );

    testWidgets(
      'badge detail sheet Bagikan ke Feeds opens pre-filled create post',
      (tester) async {
        _useTallViewport(tester);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final badges = container.read(profileViewModelProvider).badges;
        final unlocked = badges.firstWhere(
          (b) => b.id == 'borobudur-master-kuil',
        );
        final locked = badges.firstWhere((b) => !b.isUnlocked);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => BadgeDetailSheet.show(context, locked),
                        child: const Text('Terkunci'),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            BadgeDetailSheet.show(context, unlocked),
                        child: const Text('Terbuka'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Terkunci'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('badge-share-to-feeds-button')),
          findsNothing,
        );
        await tester.tap(find.text('Tutup Detail'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Terbuka'));
        await tester.pumpAndSettle();
        final shareButton = find.byKey(
          const ValueKey('badge-share-to-feeds-button'),
        );
        await tester.ensureVisible(shareButton);
        await tester.tap(shareButton);
        await tester.pumpAndSettle();

        expect(find.byType(BadgeDetailSheet), findsNothing);
        expect(find.byType(FeedCreatePostView), findsOneWidget);
        expect(
          find.byKey(
            const ValueKey('feed-badge-attachment-borobudur-master-kuil'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Baru saja meraih lencana Borobudur Master Kuil bersama Viaja!',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
