import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_playful_section_header.dart';

class HomeFriendsPostcard extends ConsumerWidget {
  const HomeFriendsPostcard({super.key});

  static const LinearGradient _storyRing = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.rewardAmber,
      AppColors.streakOrange,
      AppColors.brandBlue,
    ],
  );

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

    void openFeeds() => ref.read(homeViewModelProvider.notifier).setNavIndex(3);

    return Padding(
      key: const ValueKey('home-friends-postcard'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomePlayfulSectionHeader(
            title: 'Dari Teman',
            caption: !friends.hasStories
                ? 'Ikuti teman untuk melihat cerita mereka'
                : unseen > 0
                ? '$unseen cerita baru menunggumu'
                : 'Semua cerita sudah kamu lihat',
            actionLabel: 'Buka Feeds →',
            onAction: openFeeds,
          ),
          const SizedBox(height: 12),
          if (!friends.hasStories)
            const HomeFriendsEmptyStories()
          else
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: friendStories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final story = friendStories[index];
                  final storyIndex = allStories.indexOf(story);
                  final isViewed = feedsState.viewedStoryUserIds.contains(
                    story.userId,
                  );
                  return _StoryBubble(
                    story: story,
                    isViewed: isViewed,
                    ring: _storyRing,
                    tilt: index.isEven ? -0.05 : 0.05,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FeedStoryView(
                          initialIndex: storyIndex >= 0 ? storyIndex : index,
                        ),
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

class _StoryBubble extends StatelessWidget {
  final FeedStory story;
  final bool isViewed;
  final Gradient ring;
  final double tilt;
  final VoidCallback onTap;

  const _StoryBubble({
    required this.story,
    required this.isViewed,
    required this.ring,
    required this.tilt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Cerita ${story.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: SizedBox(
          width: 62,
          child: Column(
            children: [
              Transform.rotate(
                angle: tilt,
                child: Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: isViewed ? null : ring,
                    color: isViewed ? AppColors.slateBorder : null,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: AppImagePath.image(
                        story.avatarPath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            const ColoredBox(color: AppColors.brandBluePastel),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                story.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isViewed ? FontWeight.w500 : FontWeight.w700,
                  color: isViewed
                      ? AppColors.slateTextMuted
                      : AppColors.slateTextDark,
                ),
              ),
            ],
          ),
        ),
      ),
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
    final mission = post.completedMission;
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const ValueKey('home-friends-postcard-card'),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slateBorder),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.cardWhite, AppColors.brandBluePastel],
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
                    color: AppColors.cardWhite,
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
                      errorBuilder: (context, error, stack) => const SizedBox(
                        width: 78,
                        height: 86,
                        child: ColoredBox(color: AppColors.brandBluePastel),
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
                              color: AppColors.brandBlue,
                            ),
                          ),
                        ),
                        if (mission != null) _PostmarkStamp(xp: mission.xp),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundImage: AppImagePath.provider(
                            post.avatarPath,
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
                                color: AppColors.slateTextDark,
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
                                    color: AppColors.brandBlue,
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
                        color: AppColors.slateTextLight,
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
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 15,
                          color: AppColors.slateTextMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppNumberFormatter.formatCompact(post.commentsCount),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextMuted,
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
