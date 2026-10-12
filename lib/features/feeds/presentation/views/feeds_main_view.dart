import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';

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
                unreadCount: state.notifications.where((item) => item.isUnread).length,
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
                  stories: state.stories,
                  onStoryTap: (index) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => FeedStoryView(initialIndex: index),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverList.separated(
                itemCount: posts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final post = posts[index];
                  final currentComments =
                      state.commentsByPost[post.id]?.length ?? 0;
                  final addedComments = currentComments > 3
                      ? currentComments - 3
                      : 0;
                  return FeedPostCard(
                    post: post,
                    isLiked: state.likedPostIds.contains(post.id),
                    isSaved: state.savedPostIds.contains(post.id),
                    commentCount: post.commentsCount + addedComments,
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
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 112)),
          ],
        ),
      ),
    );
  }
}

class _FeedsHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  const _FeedsHeader({
    required this.unreadCount,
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
                  child: Text(
                    'Viaja! Feeds',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
                _HeaderAction(
                  icon: Icons.search_rounded,
                  onTap: onSearch,
                ),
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
                child: Icon(
                  icon,
                  color: AppColors.cardWhite,
                  size: 20,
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
          border: Border.all(
            color: AppColors.cardWhite,
            width: 1.5,
          ),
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
  final ValueChanged<int> onStoryTap;

  const _FeedStories({required this.stories, required this.onStoryTap});

  @override
  Widget build(BuildContext context) {
    const horizontalInset = 20.0;
    const storyGap = 6.0;
    final visibleStoryCount = stories.length < 5 ? stories.length : 5;
    final gapCount = visibleStoryCount > 0 ? visibleStoryCount - 1 : 0;
    final itemWidth = visibleStoryCount == 0
        ? 0.0
        : (MediaQuery.sizeOf(context).width -
                horizontalInset * 2 -
                storyGap * gapCount) /
            visibleStoryCount;
    final avatarSize = (itemWidth - 10).clamp(44.0, 56.0).toDouble();

    return SizedBox(
      height: 106,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(horizontalInset, 12, horizontalInset, 8),
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        separatorBuilder: (context, index) => const SizedBox(width: storyGap),
        itemBuilder: (context, index) {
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
                          showStoryRing: index != 0,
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
                    story.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: index == 0 ? FontWeight.w600 : FontWeight.w500,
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
