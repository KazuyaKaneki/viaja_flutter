import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/story_avatar.dart';
import 'package:viaja_app/features/home/presentation/utils/home_tab_navigation.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_playful_section_header.dart';

class HomeFriendsPostcard extends ConsumerWidget {
  const HomeFriendsPostcard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final allStories = feedsState.stories;
    final friends = HomeFriendsData.from(feedsState);
    final friendStories = friends.stories;
    final featuredPost = friends.postcard;
    final unseen = friendStories
        .where((s) => !feedsState.viewedStoryUserIds.contains(s.userId))
        .length;

    void openFeeds() => openHomeTab(context, ref, 3);

    return Padding(
      key: const ValueKey('home-friends-postcard'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomePlayfulSectionHeader(
            title: 'Dari Teman',
            caption: !friends.hasStories
                ? friends.followsAnyone
                      ? 'Belum ada cerita baru'
                      : 'Ikuti teman untuk melihat cerita mereka'
                : unseen > 0
                ? '$unseen cerita baru menunggumu'
                : 'Semua cerita sudah kamu lihat',
            actionLabel: 'Buka Feeds →',
            onAction: openFeeds,
          ),
          const SizedBox(height: 12),
          if (!friends.hasStories)
            HomeFriendsEmptyStories(followsAnyone: friends.followsAnyone)
          else
            SizedBox(
              height: 106,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: friendStories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final story = friendStories[index];
                  final storyIndex = allStories.indexOf(story);
                  return StoryAvatar(
                    imagePath: story.avatarPath,
                    name: story.name,
                    isViewed: feedsState.viewedStoryUserIds.contains(
                      story.userId,
                    ),
                    onTap: () => AppNav.pushPage(
                      context,
                      AppRoutes.feedStory,
                      extra: FeedStoryArgs(
                        initialIndex: storyIndex >= 0 ? storyIndex : index,
                      ),
                      builder: (_) => FeedStoryView(
                        initialIndex: storyIndex >= 0 ? storyIndex : index,
                      ),
                    ),
                  );
                },
              ),
            ),
          if (featuredPost != null) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Postcard(
                post: featuredPost,
                isStamped: feedsState.likedPostIds.contains(featuredPost.id),
                onStamp: () => ref
                    .read(feedsViewModelProvider.notifier)
                    .toggleLike(featuredPost.id),
                onOpen: openFeeds,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Postcard extends StatelessWidget {
  final FeedPost post;
  final bool isStamped;
  final VoidCallback onStamp;
  final VoidCallback onOpen;

  const _Postcard({
    required this.post,
    required this.isStamped,
    required this.onStamp,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final mission = post.completedMission;
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const ValueKey('home-friends-postcard-card'),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [context.cardBg, context.subtleBg]
                  : const [AppColors.cardWhite, AppColors.brandBluePastel],
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.rotate(
                angle: -0.06,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(5, 5, 5, 14),
                  decoration: BoxDecoration(
                    color: isDark ? context.elevatedBg : AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowMedium,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: AppImagePath.image(
                      post.imagePath,
                      width: 78,
                      height: 86,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => SizedBox(
                        width: 78,
                        height: 86,
                        child: ColoredBox(
                          color: isDark
                              ? context.subtleBg
                              : AppColors.brandBluePastel,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'KARTU POS',
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700,
                              color: context.brandColor,
                            ),
                          ),
                        ),
                        if (mission != null) _PostmarkStamp(xp: mission.xp),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        ClipOval(
                          child: AppImagePath.image(
                            post.avatarPath,
                            width: 22,
                            height: 22,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 22,
                              height: 22,
                              color: isDark
                                  ? context.brandColor.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel,
                              child: Icon(
                                Icons.person_rounded,
                                size: 13,
                                color: context.brandColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: RichText(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                height: 1.3,
                                color: context.textPrimary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${post.author} ',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: mission == null
                                      ? 'membagikan '
                                      : 'menyelesaikan ',
                                ),
                                TextSpan(
                                  text:
                                      mission?.name ??
                                      (post.title.isEmpty
                                          ? 'petualangannya'
                                          : post.title),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    color: context.brandColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StampButton(
                          isStamped: isStamped,
                          count: post.likesCount,
                          onTap: onStamp,
                        ),
                        const SizedBox(width: 14),
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 15,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppNumberFormatter.formatCompact(post.commentsCount),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostmarkStamp extends StatelessWidget {
  final int xp;

  const _PostmarkStamp({required this.xp});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.2,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.streakOrange.withValues(alpha: 0.8),
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'TUNTAS',
              style: GoogleFonts.poppins(
                fontSize: 7,
                height: 1,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
                color: AppColors.streakOrangeDark,
              ),
            ),
            Text(
              '+${AppNumberFormatter.formatCompact(xp)}',
              style: GoogleFonts.poppins(
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.streakOrangeDark,
              ),
            ),
            Text(
              'XP',
              style: GoogleFonts.poppins(
                fontSize: 7,
                height: 1,
                fontWeight: FontWeight.w700,
                color: AppColors.streakOrangeDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
