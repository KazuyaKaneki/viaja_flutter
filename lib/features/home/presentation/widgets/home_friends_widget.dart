import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/story_avatar.dart';
import 'package:viaja_app/features/home/presentation/utils/home_tab_navigation.dart';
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
    final isTwoPane = ResponsiveLayout.isTwoPane(context);
    final hPadding = ResponsiveLayout.horizontalPadding(context);

    final storyAvatars = <Widget>[
      for (var index = 0; index < friendStories.length; index++)
        Builder(
          builder: (context) {
            final story = friendStories[index];
            final storyIndex = allStories.indexOf(story);
            return StoryAvatar(
              imagePath: story.avatarPath,
              name: story.name,
              isViewed: feedsState.viewedStoryUserIds.contains(story.userId),
              onTap: () {
                AppNav.pushPage(
                  context,
                  AppRoutes.feedStory,
                  extra: FeedStoryArgs(
                    initialIndex: storyIndex >= 0 ? storyIndex : index,
                  ),
                  builder: (_) => FeedStoryView(
                    initialIndex: storyIndex >= 0 ? storyIndex : index,
                  ),
                );
              },
            );
          },
        ),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dari Teman',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                InkWell(
                  onTap: () => openHomeTab(context, ref, 3),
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
                        color: context.brandColor,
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
          else if (isTwoPane)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding),
              child: Wrap(spacing: 10, runSpacing: 12, children: storyAvatars),
            )
          else
            SizedBox(
              height: 106,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: hPadding),
                itemCount: storyAvatars.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) => storyAvatars[index],
              ),
            ),
          const SizedBox(height: 10),
          if (featuredPost != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding),
              child: Material(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => openHomeTab(context, ref, 3),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipOval(
                              child: AppImagePath.image(
                                featuredPost.avatarPath,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 36,
                                  height: 36,
                                  color: context.isDarkMode
                                      ? context.brandColor.withValues(
                                          alpha: 0.16,
                                        )
                                      : AppColors.brandBluePastel,
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 18,
                                    color: context.brandColor,
                                  ),
                                ),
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
                                        color: context.textPrimary,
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
                                            color: context.brandColor,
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
                                      color: context.textMuted,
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
                                    SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: ColoredBox(
                                        color: context.isDarkMode
                                            ? context.subtleBg
                                            : AppColors.brandBluePastel,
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
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 15,
                                  color: context.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  AppNumberFormatter.formatCompact(
                                    featuredPost.commentsCount,
                                  ),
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
