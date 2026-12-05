import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';

class FeedPostDetailView extends ConsumerStatefulWidget {
  final String postId;
  final bool openComments;
  final String? highlightCommentId;

  const FeedPostDetailView({
    super.key,
    required this.postId,
    this.openComments = false,
    this.highlightCommentId,
  });

  @override
  ConsumerState<FeedPostDetailView> createState() => _FeedPostDetailViewState();
}

class _FeedPostDetailViewState extends ConsumerState<FeedPostDetailView> {
  FeedPost? _fetchedPost;
  bool _isLoading = false;
  bool _didAutoOpenComments = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  Future<void> _loadPost() async {
    final cached = ref
        .read(feedsViewModelProvider)
        .posts
        .where((p) => p.id == widget.postId)
        .firstOrNull;
    if (cached != null) {
      setState(() {
        _fetchedPost = cached;
        _isLoading = false;
        _error = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final remote = await ref
          .read(feedsRemoteRepositoryProvider)
          .fetchPostById(widget.postId);
      if (!mounted) return;
      setState(() {
        _fetchedPost = remote;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (_fetchedPost != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _isLoading = false;
        _error = 'Postingan tidak ditemukan atau gagal dimuat.';
      });
    }
  }

  void _openAuthor(FeedPost post) {
    final authorId = post.authorId.trim();
    if (authorId.isEmpty) return;
    final sessionUserId = ref.read(sessionProvider).value?.userId;
    final isSelf =
        authorId == 'kamu' ||
        (sessionUserId != null && authorId == sessionUserId);
    AppNav.push(
      context,
      AppRoutes.userProfile(authorId),
      fallback: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => isSelf
              ? const ProfileMainView()
              : FeedOtherUserProfileView(userId: authorId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedsState = ref.watch(feedsViewModelProvider);
    final post =
        feedsState.posts.where((p) => p.id == widget.postId).firstOrNull ??
        _fetchedPost;

    if (post != null && widget.openComments && !_didAutoOpenComments) {
      _didAutoOpenComments = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        FeedInteractionSheets.showComments(
          context: context,
          ref: ref,
          post: post,
          highlightCommentId: widget.highlightCommentId,
        );
      });
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        title: Text(
          'Detail Postingan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading && post == null
          ? const Center(child: CircularProgressIndicator())
          : post == null
          ? ResponsiveCenter(
              maxWidth: 520,
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.article_outlined,
                      size: 48,
                      color: AppColors.slateTextLight,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _error ?? 'Postingan tidak ditemukan.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadPost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: ResponsiveCenter(
                maxWidth: 760,
                child: FeedPostCard(
                post: post,
                isLiked: feedsState.likedPostIds.contains(post.id),
                isSaved: feedsState.savedPostIds.contains(post.id),
                commentCount:
                    feedsState.commentsByPost[post.id]?.length ??
                    post.commentsCount,
                shareCount: post.sharesCount,
                onLike: () => ref
                    .read(feedsViewModelProvider.notifier)
                    .toggleLike(post.id),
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
                onSave: () => ref
                    .read(feedsViewModelProvider.notifier)
                    .toggleSave(post.id),
                onDelete: () {
                  () async {
                    final deleted = await ref
                        .read(feedsViewModelProvider.notifier)
                        .deletePost(post.id);
                    if (!context.mounted) return;
                    if (deleted) {
                      Navigator.of(context).pop(true);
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
                onAuthorTap: () => _openAuthor(post),
              ),
              ),
            ),
    );
  }
}
