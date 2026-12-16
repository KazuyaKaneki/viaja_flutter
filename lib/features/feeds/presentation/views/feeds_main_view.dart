import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/core/widgets/infinite_scroll_listener.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_story_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/story_avatar.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedsMainView extends ConsumerWidget {
  const FeedsMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(feedsViewModelProvider);
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final posts = viewModel.visiblePosts;
    final unreadCount = state.notifications
        .where((item) => item.isUnread)
        .length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: context.cardBg,
            )
          : const SystemUiOverlayStyle(
              statusBarColor: AppColors.cardWhite,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
            ),
      child: Scaffold(
        backgroundColor: context.pageBg,
        body: RefreshIndicator(
          onRefresh: () => viewModel.refreshFromServer(),
          child: InfiniteScrollListener(
            hasMore: state.followingOnly
                ? state.hasMoreFollowingPosts
                : state.hasMorePosts,
            isLoading: state.followingOnly
                ? state.isLoadingMoreFollowingPosts
                : state.isLoadingMorePosts,
            onLoadMore: state.followingOnly
                ? viewModel.loadMoreFollowingPosts
                : viewModel.loadMorePosts,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  pinned: false,
                  automaticallyImplyLeading: false,
                  backgroundColor: context.cardBg,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  titleSpacing: 0,
                  toolbarHeight: 58,
                  title: ResponsiveCenter(
                    maxWidth: 720,
                    child: _FeedsHeaderTopRow(
                      unreadCount: unreadCount,
                      onCreatePost: () => AppNav.pushPage(
                        context,
                        AppRoutes.feedCreate,
                        builder: (context) => const FeedCreatePostView(),
                      ),
                      onSearch: () {
                        viewModel.clearSearchQuery();
                        AppNav.push(
                          context,
                          AppRoutes.feedsSearch,
                          builder: (context) => const FeedsSearchView(),
                        );
                      },
                      onNotifications: () => AppNav.push(
                        context,
                        AppRoutes.feedsNotifications,
                        builder: (context) => const FeedsNotificationsView(),
                      ),
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(57),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ResponsiveCenter(
                          maxWidth: 720,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, 10),
                            child: _FeedModeSelector(),
                          ),
                        ),
                        Container(height: 1, color: context.dividerColor),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ResponsiveCenter(
                    maxWidth: 720,
                    child: _FeedStories(
                      stories: state.sortedStories,
                      viewedStoryUserIds: state.viewedStoryUserIds,
                      storiesError: state.storiesError,
                      onRetryStories: () => viewModel.refreshStories(),
                      onAddFriend: () {
                        viewModel.clearSearchQuery();
                        AppNav.push(
                          context,
                          AppRoutes.feedsSearch,
                          builder: (context) => const FeedsSearchView(),
                        );
                      },
                      onStoryTap: (index) {
                        if (index == 0) {
                          final myStory = state.sortedStories.isNotEmpty
                              ? state.sortedStories[0]
                              : null;
                          if (myStory == null || myStory.items.isEmpty) {
                            AppNav.pushPage(
                              context,
                              AppRoutes.feedAddStory,
                              builder: (context) => const FeedAddStoryView(),
                            );
                          } else {
                            showViajaBottomSheet<void>(
                              context: context,
                              constraints: ResponsiveLayout.sheetConstraints(
                                context,
                              ),
                              backgroundColor: context.cardBg,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (sheetContext) => SafeArea(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 20,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: context.dividerColor,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      ListTile(
                                        leading: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: context.isDarkMode
                                                ? context.brandColor.withValues(
                                                    alpha: 0.16,
                                                  )
                                                : AppColors.brandBluePastel,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.visibility_rounded,
                                            color: context.brandColor,
                                            size: 22,
                                          ),
                                        ),
                                        title: Text(
                                          'Lihat Cerita Saya',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Putar cerita aktif milikmu',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: context.textMuted,
                                          ),
                                        ),
                                        onTap: () {
                                          AppNav.pop(sheetContext);
                                          AppNav.pushPage(
                                            context,
                                            AppRoutes.feedStory,
                                            extra: FeedStoryArgs(
                                              initialIndex: 0,
                                              stories: state.sortedStories,
                                            ),
                                            builder: (context) => FeedStoryView(
                                              initialIndex: 0,
                                              stories: state.sortedStories,
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      ListTile(
                                        leading: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: context.isDarkMode
                                                ? AppColors.successGreen
                                                      .withValues(alpha: 0.16)
                                                : AppColors.successGreenPastel,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.add_a_photo_rounded,
                                            color: AppColors.successGreen,
                                            size: 22,
                                          ),
                                        ),
                                        title: Text(
                                          'Post Story Baru',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Buka kamera dan bagikan momen baru',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: context.textMuted,
                                          ),
                                        ),
                                        onTap: () {
                                          AppNav.pop(sheetContext);
                                          AppNav.pushPage(
                                            context,
                                            AppRoutes.feedAddStory,
                                            builder: (context) =>
                                                const FeedAddStoryView(),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                        } else {
                          AppNav.pushPage(
                            context,
                            AppRoutes.feedStory,
                            extra: FeedStoryArgs(
                              initialIndex: index,
                              stories: state.sortedStories,
                            ),
                            builder: (context) => FeedStoryView(
                              initialIndex: index,
                              stories: state.sortedStories,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
                if (posts.isEmpty &&
                    (state.followingOnly
                            ? (state.followingPostsError ??
                                  (state.followingPosts == null
                                      ? state.postsError
                                      : null))
                            : state.postsError) !=
                        null)
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 720,
                      child: _PostsErrorState(
                        onRetry: () => state.followingOnly
                            ? viewModel.loadFollowingPosts()
                            : viewModel.refreshPosts(),
                      ),
                    ),
                  )
                else if (posts.isEmpty)
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      maxWidth: 720,
                      child: state.followingOnly
                          ? _FollowingEmptyState(
                              onExploreForYou: () =>
                                  viewModel.setTab(followingOnly: false),
                            )
                          : const _EmptyPostsState(),
                    ),
                  )
                else ...[
                  if ((state.followingOnly
                          ? state.followingPostsError
                          : state.postsError) !=
                      null)
                    SliverToBoxAdapter(
                      child: ResponsiveCenter(
                        maxWidth: 720,
                        child: _InlineErrorBanner(
                          onRetry: () => state.followingOnly
                              ? viewModel.loadFollowingPosts()
                              : viewModel.refreshPosts(),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverList.separated(
                      itemCount: posts.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return ResponsiveCenter(
                          maxWidth: 720,
                          child: FeedPostCard(
                            post: post,
                            isLiked: state.likedPostIds.contains(post.id),
                            isSaved: state.savedPostIds.contains(post.id),
                            commentCount: post.commentsCount,
                            onLike: () => viewModel.toggleLike(post.id),
                            onComment: () => FeedInteractionSheets.showComments(
                              context: context,
                              ref: ref,
                              post: post,
                            ),
                            onShare: () => FeedInteractionSheets.showShare(
                              context: context,
                              ref: ref,
                              post: post,
                            ),
                            onSave: () => viewModel.toggleSaved(post.id),
                            onDelete: () {
                              unawaited(() async {
                                final deleted = await viewModel.deletePost(
                                  post.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      deleted ? 'Postingan berhasil dihapus.' : 'Gagal menghapus postingan. Coba lagi.',
                                    ),
                                  ),
                                );
                              }());
                            },
                            onAuthorTap: () =>
                                _openUserProfile(context, post.authorId),
                          ),
                        );
                      },
                    ),
                  ),
                  if (state.followingOnly
                      ? state.isLoadingMoreFollowingPosts
                      : state.isLoadingMorePosts)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        AppDimensions.bottomNavbarHeight +
                        25.0 +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openUserProfile(BuildContext context, String authorId) {
    AppNav.push(
      context,
      AppRoutes.userProfile(authorId),
      builder: (_) => authorId == 'kamu'
          ? const ProfileMainView()
          : FeedOtherUserProfileView(userId: authorId),
    );
  }
}

class _FeedsHeaderTopRow extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onCreatePost;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  const _FeedsHeaderTopRow({
    required this.unreadCount,
    required this.onCreatePost,
    required this.onSearch,
    required this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.cardBg,
              shape: BoxShape.circle,
              border: Border.all(color: context.borderColor),
            ),
            child: const ClipOval(
              child: AppLogo(variant: AppLogoVariant.noBackground, size: 30),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  text: 'Viaja!',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: ' Feeds',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
          ),
          _HeaderAction(
            icon: Icons.add_rounded,
            tooltip: 'Buat Postingan',
            onTap: onCreatePost,
          ),
          const SizedBox(width: 8),
          _HeaderAction(
            icon: Icons.search_rounded,
            tooltip: 'Cari',
            onTap: onSearch,
          ),
          const SizedBox(width: 8),
          _HeaderAction(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifikasi',
            onTap: onNotifications,
            showDot: unreadCount > 0,
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Material(
            color: context.subtleBg,
            shape: CircleBorder(
              side: BorderSide(color: context.borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Tooltip(
                message: tooltip,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(icon, color: context.textPrimary, size: 19),
                ),
              ),
            ),
          ),
          if (showDot)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.streakOrange,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.cardBg, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeedModeSelector extends ConsumerWidget {
  const _FeedModeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followingOnly = ref.watch(
      feedsViewModelProvider.select((state) => state.followingOnly),
    );
    final viewModel = ref.read(feedsViewModelProvider.notifier);

    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FeedModeChip(
              label: 'Untukmu',
              isSelected: !followingOnly,
              onTap: () => viewModel.setFollowingOnly(false),
            ),
          ),
          Expanded(
            child: _FeedModeChip(
              label: 'Mengikuti',
              isSelected: followingOnly,
              onTap: () => viewModel.setFollowingOnly(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FeedModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? context.cardBg : AppColors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected && !context.isDarkMode
                ? [
                    BoxShadow(
                      color: AppColors.slateTextDark.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? context.brandColor : context.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedStories extends StatelessWidget {
  final List<FeedStory> stories;
  final Set<String> viewedStoryUserIds;
  final String? storiesError;
  final VoidCallback onRetryStories;
  final ValueChanged<int> onStoryTap;
  final VoidCallback onAddFriend;

  const _FeedStories({
    required this.stories,
    required this.viewedStoryUserIds,
    required this.storiesError,
    required this.onRetryStories,
    required this.onStoryTap,
    required this.onAddFriend,
  });

  @override
  Widget build(BuildContext context) {
    const horizontalInset = 16.0;
    const storyGap = 10.0;
    final addFriendPosition = stories.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: FeedStoryCard.itemHeight + 16,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              horizontalInset,
              12,
              horizontalInset,
              4,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: stories.length + 1,
            separatorBuilder: (context, index) =>
                const SizedBox(width: storyGap),
            itemBuilder: (context, position) {
              if (position == addFriendPosition) {
                return FeedAddFriendStoryCard(onTap: onAddFriend);
              }
              final story = stories[position];
              final isOwn = position == 0;
              final latestCover = story.items.isNotEmpty
                  ? story.items.last.imagePath
                  : '';
              return StoryAvatar(
                imagePath: story.avatarPath,
                name: isOwn ? 'Ceritamu' : story.name,
                showRing: !isOwn || story.items.isNotEmpty,
                isViewed: viewedStoryUserIds.contains(story.userId),
                showAddBadge: isOwn,
                emphasizeName: isOwn,
                useCardStyle: true,
                coverImagePath: latestCover,
                isOwnStory: isOwn,
                hasStoryItems: story.items.isNotEmpty,
                onTap: () => onStoryTap(position),
              );
            },
          ),
        ),
        if (storiesError != null)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColors.badgeRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Story: Gagal memuat. Coba lagi',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetryStories,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Coba Lagi',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PostsErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _PostsErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.badgeRed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.badgeRed,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Gagal memuat. Coba lagi',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                elevation: 0,
              ),
              child: Text(
                'Coba Lagi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const _InlineErrorBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.badgeRed,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Gagal memuat. Coba lagi',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Coba Lagi',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.brandColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPostsState extends StatelessWidget {
  const _EmptyPostsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.explore_outlined,
                color: context.brandColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum Ada Postingan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bagikan momen petualangan pertamamu ke komunitas Viaja!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowingEmptyState extends StatelessWidget {
  final VoidCallback onExploreForYou;

  const _FollowingEmptyState({required this.onExploreForYou});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ViajaLottie(
              asset: ViajaLottieAssets.emptySearch,
              width: 112,
              height: 112,
              fallback: Icon(
                Icons.groups_outlined,
                color: AppColors.brandBlue,
                size: 48,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum Ada Postingan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Penjelajah yang kamu ikuti belum membagikan postingan baru.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onExploreForYou,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                elevation: 0,
              ),
              child: Text(
                'Jelajahi Untuk Kamu',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
