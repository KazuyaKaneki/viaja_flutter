import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';

class ProfileFeedSection extends ConsumerWidget {
  const ProfileFeedSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final myPosts =
        feedsState.posts.where((p) => p.authorId == 'kamu').toList();
    final likedCount = feedsState.likedPostIds.length;
    final savedCount = feedsState.savedPostIds.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateDivider),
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
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.dynamic_feed_rounded,
                  color: AppColors.brandBlue,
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
                    color: AppColors.navyDarkText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${myPosts.length} Postingan',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildReadonlyStatCard(
                  title: 'Riwayat Suka',
                  countText: '$likedCount Disukai',
                  icon: Icons.favorite_rounded,
                  iconColor: AppColors.socialPink,
                  iconBgColor: AppColors.socialPink.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildReadonlyStatCard(
                  title: 'Riwayat Simpan',
                  countText: '$savedCount Disimpan',
                  icon: Icons.bookmark_rounded,
                  iconColor: AppColors.brandBlue,
                  iconBgColor: AppColors.brandBluePastel,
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
              color: AppColors.navyDarkText,
            ),
          ),
          const SizedBox(height: 10),
          if (myPosts.isEmpty)
            _buildEmptyState()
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
                    onPressed: () =>
                        _openAllMyPostsSheet(context, ref, myPosts),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.brandBluePastel),
                      backgroundColor: AppColors.pageBackgroundAlt,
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
                            color: AppColors.brandBlue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.brandBlue,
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

  Widget _buildReadonlyStatCard({
    required String title,
    required String countText,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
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
            child: Icon(
              icon,
              color: iconColor,
              size: 16,
            ),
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
                    color: AppColors.slateTextMuted,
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
                    color: AppColors.navyDarkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.brandBluePastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.photo_library_outlined,
              color: AppColors.brandBlue,
              size: 22,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Belum Ada Postingan',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.navyDarkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Unggah cerita petualanganmu di feeds untuk berbagi pengalaman dengan penjelajah lain!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyPostItem(BuildContext context, WidgetRef ref, FeedPost post) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openPostDetail(context, post),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    post.imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: AppColors.slateDivider,
                      child: const Icon(
                        Icons.landscape_rounded,
                        color: AppColors.slateTextLight,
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
                          color: AppColors.navyDarkText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        post.caption,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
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
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 13,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${post.commentsCount}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            post.timeAgo,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppColors.slateTextLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AppColors.slateTextLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPostDetail(BuildContext context, FeedPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.pageBackground,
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
                        color: AppColors.slateDivider,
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

  void _openAllMyPostsSheet(
    BuildContext context,
    WidgetRef ref,
    List<FeedPost> initialPosts,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final feedsState = ref.watch(feedsViewModelProvider);
            final myPosts = feedsState.posts
                .where((p) => p.authorId == 'kamu')
                .toList();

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
                            color: AppColors.slateDivider,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Semua Postingan Saya',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navyDarkText,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBluePastel,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${myPosts.length} Postingan',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandBlueDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.slateTextMuted,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Daftar seluruh cerita petualangan yang telah kamu bagikan',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: myPosts.isEmpty
                            ? _buildEmptyState()
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: myPosts.length,
                                itemBuilder: (context, index) {
                                  return _buildMyPostItem(
                                    context,
                                    ref,
                                    myPosts[index],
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
