import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

enum ProfileFeedActivityType { liked, saved, myPosts }

class ProfileFeedActivityView extends ConsumerStatefulWidget {
  final ProfileFeedActivityType initialType;

  const ProfileFeedActivityView({
    super.key,
    this.initialType = ProfileFeedActivityType.liked,
  });

  @override
  ConsumerState<ProfileFeedActivityView> createState() =>
      _ProfileFeedActivityViewState();
}

class _ProfileFeedActivityViewState
    extends ConsumerState<ProfileFeedActivityView> {
  late ProfileFeedActivityType _currentType;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _currentType = widget.initialType;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getPageTitle() {
    switch (_currentType) {
      case ProfileFeedActivityType.liked:
        return 'Riwayat Suka';
      case ProfileFeedActivityType.saved:
        return 'Riwayat Simpan';
      case ProfileFeedActivityType.myPosts:
        return 'Semua Postingan Saya';
    }
  }

  String _getPageSubtitle() {
    switch (_currentType) {
      case ProfileFeedActivityType.liked:
        return 'Daftar cerita petualangan yang kamu beri tanda suka';
      case ProfileFeedActivityType.saved:
        return 'Daftar postingan petualangan yang kamu simpan';
      case ProfileFeedActivityType.myPosts:
        return 'Daftar seluruh cerita petualangan yang telah kamu bagikan';
    }
  }

  List<FeedPost> _filterPosts(List<FeedPost> posts) {
    if (_searchQuery.trim().isEmpty) return posts;
    final q = _searchQuery.trim().toLowerCase();
    return posts.where((p) {
      final inTitle = p.title.toLowerCase().contains(q);
      final inCaption = p.caption.toLowerCase().contains(q);
      final inLocation = p.location.toLowerCase().contains(q);
      final inAuthor = p.author.toLowerCase().contains(q);
      final inHandle = p.handle.toLowerCase().contains(q);
      final inTags = p.hashtags.any((t) => t.toLowerCase().contains(q));
      return inTitle ||
          inCaption ||
          inLocation ||
          inAuthor ||
          inHandle ||
          inTags;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final sessionUserId = ref.watch(sessionProvider).value?.userId;

    final likedPosts = feedsState.posts
        .where((p) => feedsState.likedPostIds.contains(p.id))
        .toList();
    final savedPosts = feedsState.posts
        .where((p) => feedsState.savedPostIds.contains(p.id))
        .toList();
    final myPosts = feedsState.posts
        .where(
          (p) =>
              p.authorId == 'kamu' ||
              (sessionUserId != null &&
                  sessionUserId.isNotEmpty &&
                  p.authorId == sessionUserId),
        )
        .toList();

    List<FeedPost> activeBaseList;
    switch (_currentType) {
      case ProfileFeedActivityType.liked:
        activeBaseList = likedPosts;
        break;
      case ProfileFeedActivityType.saved:
        activeBaseList = savedPosts;
        break;
      case ProfileFeedActivityType.myPosts:
        activeBaseList = myPosts;
        break;
    }

    final filteredPosts = _filterPosts(activeBaseList);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
          ),
        ),
        title: Text(
          _getPageTitle(),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.cardWhite,
            child: ResponsiveCenter(
              maxWidth: 840,
              child: Row(
                children: [
                  _buildTabButton(
                    title: 'Disukai',
                    count: likedPosts.length,
                    type: ProfileFeedActivityType.liked,
                  ),
                  _buildTabButton(
                    title: 'Disimpan',
                    count: savedPosts.length,
                    type: ProfileFeedActivityType.saved,
                  ),
                  _buildTabButton(
                    title: 'Postingan',
                    count: myPosts.length,
                    type: ProfileFeedActivityType.myPosts,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 840,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      10,
                      ResponsiveLayout.horizontalPadding(context),
                      4,
                    ),
                    child: Text(
                      _getPageSubtitle(),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      14,
                      ResponsiveLayout.horizontalPadding(context),
                      8,
                    ),
                    child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slateDivider),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.slateTextDark,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari cerita, tempat, atau #hashtag...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.brandBlue,
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.slateTextMuted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.horizontalPadding(context),
              vertical: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _searchQuery.isEmpty
                      ? 'Menampilkan ${filteredPosts.length} postingan'
                      : 'Hasil pencarian (${filteredPosts.length} ditemukan)',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Reset',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => viewModel.refreshFromServer(),
              child: filteredPosts.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_buildEmptyState(activeBaseList.isEmpty)],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      6,
                      ResponsiveLayout.horizontalPadding(context),
                      24,
                    ),
                    itemCount: filteredPosts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final post = filteredPosts[index];
                      final isLiked = feedsState.likedPostIds.contains(post.id);
                      final isSaved = feedsState.savedPostIds.contains(post.id);
                      return _buildPostCard(
                        context: context,
                        post: post,
                        isLiked: isLiked,
                        isSaved: isSaved,
                        onLike: () => viewModel.toggleLike(post.id),
                        onSave: () => viewModel.toggleSaved(post.id),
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
                      );
                  },
                ),
            ),
          ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required int count,
    required ProfileFeedActivityType type,
  }) {
    final isSelected = _currentType == type;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentType = type;
            _searchController.clear();
            _searchQuery = '';
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.brandBlue : AppColors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.brandBlue
                          : AppColors.slateTextMuted,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandBluePastel
                          : AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.brandBlueDark
                            : AppColors.slateTextMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostCard({
    required BuildContext context,
    required FeedPost post,
    required bool isLiked,
    required bool isSaved,
    required VoidCallback onLike,
    required VoidCallback onSave,
    required VoidCallback onComment,
    required VoidCallback onShare,
  }) {
    final showAuthor = _currentType != ProfileFeedActivityType.myPosts;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openPostDetail(context, post),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showAuthor && post.author.isNotEmpty) ...[
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: _buildAvatarImage(post.avatarPath, size: 28),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.author,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navyDarkText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (post.handle.isNotEmpty)
                              Text(
                                post.handle,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.slateTextMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      Text(
                        post.timeAgo,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _buildThumbnailImage(post.imagePath, size: 76),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (post.location.isNotEmpty) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 13,
                                  color: AppColors.brandBlue,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    post.location,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandBlueDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                          ],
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
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.slateDivider),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: onLike,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: isLiked
                                      ? AppColors.socialPink
                                      : AppColors.slateTextMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${post.likesCount}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isLiked
                                        ? AppColors.socialPink
                                        : AppColors.slateTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: onComment,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 15,
                                  color: AppColors.slateTextMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${post.commentsCount}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slateTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: isSaved
                                ? AppColors.brandBlue
                                : AppColors.slateTextMuted,
                          ),
                          onPressed: onSave,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 14),
                        IconButton(
                          icon: const Icon(
                            Icons.share_outlined,
                            size: 17,
                            color: AppColors.slateTextMuted,
                          ),
                          onPressed: onShare,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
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
    );
  }

  Widget _buildEmptyState(bool isInitialEmpty) {
    String title;
    String subtitle;
    IconData icon;
    Color iconColor;
    Color iconBg;

    if (_searchQuery.isNotEmpty) {
      title = 'Pencarian Tidak Ditemukan';
      subtitle =
          'Tidak ada postingan yang sesuai dengan "$_searchQuery". Coba kata kunci lain.';
      icon = Icons.search_off_rounded;
      iconColor = AppColors.slateTextMuted;
      iconBg = AppColors.pageBackground;
    } else {
      switch (_currentType) {
        case ProfileFeedActivityType.liked:
          title = 'Belum Ada Postingan Disukai';
          subtitle = 'Beri tanda suka pada cerita penjelajah di Feeds untuk menyimpannya ke riwayat ini.';
          icon = Icons.favorite_border_rounded;
          iconColor = AppColors.socialPink;
          iconBg = AppColors.socialPink.withValues(alpha: 0.12);
          break;
        case ProfileFeedActivityType.saved:
          title = 'Belum Ada Postingan Disimpan';
          subtitle = 'Simpan cerita petualangan dan rute favorit untuk dibaca kembali kapan saja.';
          icon = Icons.bookmark_border_rounded;
          iconColor = AppColors.brandBlue;
          iconBg = AppColors.brandBluePastel;
          break;
        case ProfileFeedActivityType.myPosts:
          title = 'Belum Ada Postingan';
          subtitle =
              'Bagikan pengalaman petualanganmu ke komunitas penjelajah Viaja!';
          icon = Icons.add_photo_alternate_outlined;
          iconColor = AppColors.brandBlue;
          iconBg = AppColors.brandBluePastel;
          break;
      }
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.navyDarkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextMuted,
                height: 1.4,
              ),
            ),
            if (!isInitialEmpty && _searchQuery.isNotEmpty) ...[
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandBlue,
                  side: const BorderSide(color: AppColors.brandBlue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Hapus Kata Kunci',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openPostDetail(BuildContext context, FeedPost post) {
    showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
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

  Widget _buildAvatarImage(String path, {required double size}) {
    if (path.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: AppColors.brandBluePastel,
        child: Icon(
          Icons.person_rounded,
          color: AppColors.brandBlue,
          size: size * 0.7,
        ),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: AppColors.brandBluePastel,
          child: Icon(
            Icons.person_rounded,
            color: AppColors.brandBlue,
            size: size * 0.7,
          ),
        ),
      );
    }
    return AppImagePath.image(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        color: AppColors.brandBluePastel,
        child: Icon(
          Icons.person_rounded,
          color: AppColors.brandBlue,
          size: size * 0.7,
        ),
      ),
    );
  }

  Widget _buildThumbnailImage(String path, {required double size}) {
    if (path.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: AppColors.slateDivider,
        child: const Icon(
          Icons.landscape_rounded,
          color: AppColors.slateTextLight,
          size: 24,
        ),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: AppColors.slateDivider,
          child: const Icon(
            Icons.landscape_rounded,
            color: AppColors.slateTextLight,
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
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        color: AppColors.slateDivider,
        child: const Icon(
          Icons.landscape_rounded,
          color: AppColors.slateTextLight,
          size: 24,
        ),
      ),
    );
  }
}
