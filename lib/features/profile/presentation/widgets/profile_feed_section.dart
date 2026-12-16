import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_feed_activity_view.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ProfileFeedSection extends ConsumerWidget {
  const ProfileFeedSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final sessionUserId = ref.watch(sessionProvider).value?.userId;
    final myPosts = feedsState.posts
        .where(
          (p) =>
              p.authorId == 'kamu' ||
              (sessionUserId != null &&
                  sessionUserId.isNotEmpty &&
                  p.authorId == sessionUserId),
        )
        .toList();
    final likedCount = feedsState.likedPostIds.length;
    final savedCount = feedsState.savedPostIds.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.dividerColor),
        boxShadow: context.isDarkMode
            ? null
            : const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.dynamic_feed_rounded,
                  color: context.brandColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Aktivitas Feeds',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${myPosts.length} Postingan',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildInteractiveStatCard(
                  context,
                  title: 'Riwayat Suka',
                  countText: '$likedCount Disukai',
                  icon: Icons.favorite_rounded,
                  iconColor: AppColors.socialPink,
                  iconBgColor: AppColors.socialPink.withValues(alpha: 0.12),
                  onTap: () {
                    AppNav.pushPage(
                      context,
                      AppRoutes.withQuery(AppRoutes.profileFeedActivity, {
                        'type': ProfileFeedActivityType.liked.name,
                      }),
                      builder: (_) => const ProfileFeedActivityView(
                        initialType: ProfileFeedActivityType.liked,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInteractiveStatCard(
                  context,
                  title: 'Riwayat Simpan',
                  countText: '$savedCount Disimpan',
                  icon: Icons.bookmark_rounded,
                  iconColor: context.brandColor,
                  iconBgColor: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  onTap: () {
                    AppNav.pushPage(
                      context,
                      AppRoutes.withQuery(AppRoutes.profileFeedActivity, {
                        'type': ProfileFeedActivityType.saved.name,
                      }),
                      builder: (_) => const ProfileFeedActivityView(
                        initialType: ProfileFeedActivityType.saved,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Postingan Saya',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (myPosts.isEmpty)
            _buildEmptyState(context)
          else ...[
            ...myPosts
                .take(3)
                .map((post) => _buildMyPostItem(context, ref, post)),
            if (myPosts.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      AppNav.pushPage(
                        context,
                        AppRoutes.withQuery(AppRoutes.profileFeedActivity, {
                          'type': ProfileFeedActivityType.myPosts.name,
                        }),
                        builder: (_) => const ProfileFeedActivityView(
                          initialType: ProfileFeedActivityType.myPosts,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: context.isDarkMode
                            ? context.brandColor.withValues(alpha: 0.35)
                            : AppColors.brandBluePastel,
                      ),
                      backgroundColor: context.subtleBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lihat Semua (${myPosts.length} Postingan)',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: context.brandColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractiveStatCard(
    BuildContext context, {
    required String title,
    required String countText,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: context.subtleBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countText,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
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
              Icons.photo_library_outlined,
              color: context.brandColor,
              size: 22,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Belum Ada Postingan',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Unggah cerita petualanganmu di feeds untuk berbagi pengalaman dengan penjelajah lain!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: context.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage(BuildContext context, String path, {double size = 14}) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => Icon(
          Icons.person_rounded,
          size: size,
          color: ctx.textSecondary,
        ),
      );
    }
    return AppImagePath.image(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, stack) => Icon(
        Icons.person_rounded,
        size: size,
        color: ctx.textSecondary,
      ),
    );
  }

  Widget _buildThumbnailImage(BuildContext context, String path, {double size = 60}) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (ctx, error, stackTrace) => Container(
          width: size,
          height: size,
          color: ctx.dividerColor,
          child: Icon(
            Icons.landscape_rounded,
            color: ctx.textMuted,
            size: 24,
          ),
        ),
      );
    }
    return AppImagePath.image(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (ctx, error, stackTrace) => Container(
        width: size,
        height: size,
        color: ctx.dividerColor,
        child: Icon(
          Icons.landscape_rounded,
          color: ctx.textMuted,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildMyPostItem(
    BuildContext context,
    WidgetRef ref,
    FeedPost post, {
    bool showAuthor = false,
  }) {
    final thumbSize = showAuthor ? 66.0 : 60.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openPostDetail(context, post),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildThumbnailImage(context, post.imagePath, size: thumbSize),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showAuthor && post.author.isNotEmpty) ...[
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: _buildAvatarImage(
                                context,
                                post.avatarPath,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                post.author,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: context.isDarkMode
                                      ? context.brandColor
                                      : AppColors.brandBlueDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (post.handle.isNotEmpty) ...[
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  post.handle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    color: context.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        post.title.isNotEmpty ? post.title : post.location,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        post.caption,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            size: 13,
                            color: AppColors.socialPink,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${post.likesCount}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 13,
                            color: context.brandColor,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${post.commentsCount}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            post.timeAgo,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: context.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPostDetail(BuildContext context, FeedPost post) {
    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final feedsState = ref.watch(feedsViewModelProvider);
            final viewModel = ref.read(feedsViewModelProvider.notifier);
            final currentPost = feedsState.posts.firstWhere(
              (p) => p.id == post.id,
              orElse: () => post,
            );

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetContext.dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FeedPostCard(
                      post: currentPost,
                      isLiked: feedsState.likedPostIds.contains(currentPost.id),
                      isSaved: feedsState.savedPostIds.contains(currentPost.id),
                      commentCount: currentPost.commentsCount,
                      onLike: () => viewModel.toggleLike(currentPost.id),
                      onComment: () => FeedInteractionSheets.showComments(
                        context: context,
                        ref: ref,
                        post: currentPost,
                      ),
                      onShare: () => FeedInteractionSheets.showShare(
                        context: context,
                        ref: ref,
                        post: currentPost,
                      ),
                      onSave: () => viewModel.toggleSaved(currentPost.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
