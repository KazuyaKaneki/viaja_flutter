import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_data.dart';

class HomeFriendsWidget extends ConsumerWidget {
  const HomeFriendsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final allStories = feedsState.stories;
    final friends = HomeFriendsData.from(feedsState);
    final friendStories = friends.stories;
    final featuredPost = friends.postcard;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dari Teman',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                InkWell(
                  onTap: () {
                    ref.read(homeViewModelProvider.notifier).setNavIndex(3);
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Buka Feeds →',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!friends.hasStories)
            const HomeFriendsEmptyStories()
          else
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                itemCount: friendStories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final story = friendStories[index];
                  final storyIndex = allStories.indexOf(story);
                  final isViewed = feedsState.viewedStoryUserIds.contains(
                    story.userId,
                  );

                  return InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FeedStoryView(
                            initialIndex: storyIndex >= 0 ? storyIndex : index,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(26),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isViewed
                                  ? AppColors.slateBorder
                                  : AppColors.buttonBlue,
                              width: 2,
                            ),
                            image: DecorationImage(
                              image:
                                  AppImagePath.provider(story.avatarPath) ??
                                  const AssetImage(AvatarPaths.neutral),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          story.name,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 10),
          if (featuredPost != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Material(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () {
                    ref.read(homeViewModelProvider.notifier).setNavIndex(3);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: AppImagePath.provider(
                                featuredPost.avatarPath,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.slateTextDark,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: '${featuredPost.author} ',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              featuredPost.completedMission ==
                                                  null
                                              ? 'membagikan '
                                              : 'menyelesaikan ',
                                        ),
                                        TextSpan(
                                          text:
                                              featuredPost
                                                  .completedMission
                                                  ?.name ??
                                              (featuredPost.title.isEmpty
                                                  ? 'petualangannya'
                                                  : featuredPost.title),
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.buttonBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    featuredPost.timeAgo,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: AppColors.slateTextLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: AppImagePath.image(
                                featuredPost.imagePath,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) =>
                                    const SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: ColoredBox(
                                        color: AppColors.brandBluePastel,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            StampButton(
                              isStamped: feedsState.likedPostIds.contains(
                                featuredPost.id,
                              ),
                              count: featuredPost.likesCount,
                              onTap: () {
                                ref
                                    .read(feedsViewModelProvider.notifier)
                                    .toggleLike(featuredPost.id);
                              },
                            ),
                            const SizedBox(width: 18),
                            Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 15,
                                  color: AppColors.slateTextMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  AppNumberFormatter.formatCompact(
                                    featuredPost.commentsCount,
                                  ),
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
