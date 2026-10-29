import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';

class FeedsMainView extends ConsumerWidget {
  const FeedsMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(feedsViewModelProvider);
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final posts = viewModel.visiblePosts;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.brandBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _FeedsHeader(
                unreadCount: state.notifications
                    .where((item) => item.isUnread)
                    .length,
                onCreatePost: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const FeedCreatePostView(),
                  ),
                ),
                onSearch: () {
                  viewModel.clearSearchQuery();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const FeedsSearchView(),
                    ),
                  );
                },
                onNotifications: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const FeedsNotificationsView(),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ColoredBox(
                color: AppColors.cardWhite,
                child: _FeedStories(
                  stories: state.sortedStories,
                  viewedStoryUserIds: state.viewedStoryUserIds,
                  onAddFriend: () {
                    viewModel.clearSearchQuery();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const FeedsSearchView(),
                      ),
                    );
                  },
                  onStoryTap: (index) {
                    if (index == 0) {
                      final myStory = state.sortedStories.isNotEmpty
                          ? state.sortedStories[0]
                          : null;
                      if (myStory == null || myStory.items.isEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const FeedAddStoryView(),
                          ),
                        );
                      } else {
                        showModalBottomSheet<void>(
                          context: context,
                          backgroundColor: AppColors.cardWhite,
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
                                      color: AppColors.slateDivider,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ListTile(
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandBluePastel,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.visibility_rounded,
                                        color: AppColors.brandBlue,
                                        size: 22,
                                      ),
                                    ),
                                    title: Text(
                                      'Lihat Cerita Saya',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.navyDarkText,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Putar cerita aktif milikmu',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.slateTextMuted,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.of(sheetContext).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (context) => FeedStoryView(
                                            initialIndex: 0,
                                            stories: state.sortedStories,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: const BoxDecoration(
                                        color: AppColors.successGreenPastel,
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
                                        color: AppColors.navyDarkText,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Buka kamera dan bagikan momen baru',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.slateTextMuted,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.of(sheetContext).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (context) =>
                                              const FeedAddStoryView(),
                                        ),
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
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => FeedStoryView(
                            initialIndex: index,
                            stories: state.sortedStories,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
            if (posts.isEmpty)
              SliverToBoxAdapter(
                child: _FollowingEmptyState(
                  onExploreForYou: () => viewModel.setTab(followingOnly: false),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                sliver: SliverList.separated(
                  itemCount: posts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return FeedPostCard(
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
                      onDelete: () => viewModel.deletePost(post.id),
                      onAuthorTap: () =>
                          _openUserProfile(context, post.authorId),
                    );
                  },
                ),
              ),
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
    );
  }

  void _openUserProfile(BuildContext context, String authorId) {
    if (authorId == 'kamu') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileMainView()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FeedOtherUserProfileView(userId: authorId),
        ),
      );
    }
  }
}

class _FeedsHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onCreatePost;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  const _FeedsHeader({
    required this.unreadCount,
    required this.onCreatePost,
    required this.onSearch,
    required this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + 24,
        24,
        18,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/feeds/logo.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Viaja! Feeds',
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ),
                _HeaderAction(
                  icon: Icons.add_box_outlined,
                  onTap: onCreatePost,
                ),
                const SizedBox(width: 8),
                _HeaderAction(icon: Icons.search_rounded, onTap: onSearch),
                const SizedBox(width: 8),
                _HeaderAction(
                  icon: Icons.notifications_none_rounded,
                  onTap: onNotifications,
                  showDot: unreadCount > 0,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _FeedModeSelector(),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  const _HeaderAction({
    required this.icon,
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
            color: AppColors.cardWhite.withValues(alpha: 0.18),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(icon, color: AppColors.cardWhite, size: 20),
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
                decoration: const BoxDecoration(
                  color: AppColors.streakOrange,
                  shape: BoxShape.circle,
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

    return Row(
      children: [
        _FeedModeChip(
          label: 'For You',
          isSelected: !followingOnly,
          onTap: () => viewModel.setFollowingOnly(false),
        ),
        const SizedBox(width: 8),
        _FeedModeChip(
          label: 'Following',
          isSelected: followingOnly,
          onTap: () => viewModel.setFollowingOnly(true),
        ),
      ],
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardWhite : AppColors.transparent,
          border: Border.all(color: AppColors.cardWhite, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? AppColors.brandBlue : AppColors.cardWhite,
          ),
        ),
      ),
    );
  }
}

class _FeedStories extends StatelessWidget {
  final List<FeedStory> stories;
  final Set<String> viewedStoryUserIds;
  final ValueChanged<int> onStoryTap;
  final VoidCallback onAddFriend;

  const _FeedStories({
    required this.stories,
    required this.viewedStoryUserIds,
    required this.onStoryTap,
    required this.onAddFriend,
  });

  @override
  Widget build(BuildContext context) {
    const horizontalInset = 20.0;
    const storyGap = 10.0;
    const itemWidth = 68.0;
    const avatarSize = 56.0;
    // Your story comes first; the add-friend circle follows it (or leads when
    // there is no story at all) so it stays in view without scrolling.
    final addFriendPosition = stories.isEmpty ? 0 : 1;

    return SizedBox(
      height: 106,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          horizontalInset,
          12,
          horizontalInset,
          8,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: stories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: storyGap),
        itemBuilder: (context, position) {
          if (position == addFriendPosition) {
            return _AddFriendCircle(
              width: itemWidth,
              size: avatarSize,
              onTap: onAddFriend,
            );
          }
          final index = position < addFriendPosition ? position : position - 1;
          final story = stories[index];
          return SizedBox(
            width: itemWidth,
            child: InkWell(
              onTap: () => onStoryTap(index),
              borderRadius: BorderRadius.circular(36),
              child: Column(
                children: [
                  SizedBox(
                    width: avatarSize + 6,
                    height: avatarSize + 6,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        FeedAvatar(
                          imagePath: story.avatarPath,
                          size: avatarSize,
                          showStoryRing: index != 0 || story.items.isNotEmpty,
                          isViewed: viewedStoryUserIds.contains(story.userId),
                        ),
                        if (index == 0)
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 17,
                              height: 17,
                              decoration: BoxDecoration(
                                color: AppColors.rewardAmber,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.cardWhite,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 11,
                                color: AppColors.cardWhite,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    index == 0 ? 'Your Story' : story.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: index == 0
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Circle that opens the user search so the explorer can find people to follow.
class _AddFriendCircle extends StatelessWidget {
  final double width;
  final double size;
  final VoidCallback onTap;

  const _AddFriendCircle({
    required this.width,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(36),
        child: Column(
          children: [
            SizedBox(
              width: size + 6,
              height: size + 6,
              child: Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.brandBlue, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 24,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambah',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.slateTextDark,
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
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.brandBluePastel,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_outlined,
                color: AppColors.brandBlue,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum Ada Postingan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.navyDarkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Penjelajah yang kamu ikuti belum membagikan postingan baru.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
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
