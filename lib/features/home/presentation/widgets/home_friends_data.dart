import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';

/// What the "Dari Teman" section of Home shows: stories of friends and one
/// postcard from a followed traveler. Your own story and posts never appear.
class HomeFriendsData {
  /// The signed-in user's own author and story id inside the feeds state.
  static const String ownId = 'kamu';

  final List<FeedStory> stories;
  final FeedPost? postcard;

  /// Whether the user already follows anyone.
  final bool followsAnyone;

  const HomeFriendsData({
    required this.stories,
    required this.postcard,
    this.followsAnyone = false,
  });

  bool get hasStories => stories.isNotEmpty;

  factory HomeFriendsData.from(FeedsState state) {
    final stories = state.stories
        .where((s) => s.userId != ownId && s.id != 'your-story')
        .where((s) => !state.blockedUserIds.contains(s.userId))
        .toList();
    final friendPosts = state.posts
        .where(
          (p) =>
              p.authorId != ownId &&
              state.followedTravelerIds.contains(p.authorId) &&
              !state.blockedUserIds.contains(p.authorId),
        )
        .toList();
    // A finished mission makes the best postcard; otherwise the newest post.
    final postcard = friendPosts.isEmpty
        ? null
        : friendPosts.firstWhere(
            (p) => p.completedMission != null,
            orElse: () => friendPosts.first,
          );
    return HomeFriendsData(
      stories: stories,
      postcard: postcard,
      followsAnyone: state.followedTravelerIds.isNotEmpty,
    );
  }
}

/// Opens the Feeds user search so the explorer can find people to follow.
void openFindFriends(BuildContext context, WidgetRef ref) {
  ref.read(feedsViewModelProvider.notifier).clearSearchQuery();
  AppNav.push(
    context,
    AppRoutes.feedsSearch,
    builder: (_) => const FeedsSearchView(),
  );
}

/// Shown instead of the story row while no friend has a story.
class HomeFriendsEmptyStories extends ConsumerWidget {
  final bool followsAnyone;

  const HomeFriendsEmptyStories({super.key, this.followsAnyone = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        key: const ValueKey('home-friends-empty'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_add_alt_1_rounded,
                size: 22,
                color: context.brandColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Belum ada cerita dari teman',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    followsAnyone
                        ? 'Cerita teman yang kamu ikuti akan muncul di sini.'
                        : 'Ikuti teman untuk melihat cerita dan kartu pos mereka.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      height: 1.35,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => openFindFriends(context, ref),
              style: TextButton.styleFrom(
                foregroundColor: context.brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Tambah',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
