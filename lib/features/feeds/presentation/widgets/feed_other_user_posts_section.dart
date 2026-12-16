import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedOtherUserPostsSection extends ConsumerWidget {
  final String userId;
  final String userName;

  const FeedOtherUserPostsSection({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(feedsViewModelProvider);
    // Signed in, server travelers' posts come from posts?user_id=.
    final userPosts = ref
        .read(feedsViewModelProvider.notifier)
        .postsByAuthor(userId);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.dividerColor),
        boxShadow: const [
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
                      ? AppColors.brandBlue.withValues(alpha: 0.16)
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
                      ? AppColors.brandBlue.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${userPosts.length} Postingan',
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
          Text(
            'Postingan Penjelajah',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (userPosts.isEmpty)
            _buildEmptyState(context)
          else ...[
            ...userPosts
                .take(3)
                .map((post) => _buildPostItem(context, ref, post)),
            if (userPosts.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        _openAllUserPostsSheet(context, ref, userPosts),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: context.isDarkMode
                            ? context.borderColor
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
                          'Lihat Semua (${userPosts.length} Postingan)',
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
                  ? AppColors.brandBlue.withValues(alpha: 0.16)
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
            'Penjelajah ini belum membagikan cerita petualangan di Feeds.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: context.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostItem(BuildContext context, WidgetRef ref, FeedPost post) {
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
                  child: FeedMediaPickerHelper.buildImageWidget(
                    post.imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorPlaceholder: Container(
                      width: 60,
                      height: 60,
                      color: context.dividerColor,
                      child: Icon(
                        Icons.landscape_rounded,
                        color: context.textMuted,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                          color: context.textMuted,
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
                              color: context.textMuted,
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
                              color: context.textMuted,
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
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 600),
      backgroundColor: context.pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final feedsState = ref.watch(feedsViewModelProvider);
            final viewModel = ref.read(feedsViewModelProvider.notifier);
            final currentPost = viewModel
                .postsByAuthor(userId)
                .firstWhere((p) => p.id == post.id, orElse: () => post);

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
                        color: context.dividerColor,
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
                      onDelete: () {
                        () async {
                          final deleted = await viewModel.deletePost(
                            currentPost.id,
                          );
                          if (!context.mounted) return;
                          if (deleted) {
                            AppNav.pop(context);
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                deleted
                                    ? 'Postingan berhasil dihapus.'
                                    : 'Gagal menghapus postingan. Coba lagi.',
                              ),
                            ),
                          );
                        }();
                      },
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

  void _openAllUserPostsSheet(
    BuildContext context,
    WidgetRef ref,
    List<FeedPost> initialPosts,
  ) {
    showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 600),
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            ref.watch(feedsViewModelProvider);
            final currentPosts = ref
                .read(feedsViewModelProvider.notifier)
                .postsByAuthor(userId);

            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: context.dividerColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            'Semua Postingan',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${currentPosts.length} Postingan',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: context.isDarkMode
                                    ? context.brandColor
                                    : AppColors.brandBlueDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Daftar seluruh cerita petualangan yang dibagikan oleh ${userName.isNotEmpty ? userName : 'penjelajah ini'}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: currentPosts.isEmpty
                            ? _buildEmptyState(context)
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: currentPosts.length,
                                itemBuilder: (context, index) {
                                  return _buildPostItem(
                                    context,
                                    ref,
                                    currentPosts[index],
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
