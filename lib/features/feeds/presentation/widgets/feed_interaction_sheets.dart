import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_share_links.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_badge_attachment_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/mention_text.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedInteractionSheets {
  const FeedInteractionSheets._();

  static Future<void> showComments({
    required BuildContext context,
    required WidgetRef ref,
    required FeedPost post,
    String? highlightCommentId,
  }) {
    unawaited(
      ref
          .read(feedsViewModelProvider.notifier)
          .loadComments(post.id, targetCommentId: highlightCommentId),
    );

    return _showBlurredPopup(
      context: context,
      label: 'Komentar dan suka',
      expandToFullHeight: true,
      child: _CommentsSheet(post: post, highlightCommentId: highlightCommentId),
    );
  }

  static Future<void> showShare({
    required BuildContext context,
    required WidgetRef ref,
    required FeedPost post,
  }) {
    ref.read(feedsViewModelProvider.notifier).clearShareTargets();
    return _showBlurredPopup(
      context: context,
      label: 'Bagikan perjalanan',
      child: _ShareSheet(post: post),
    );
  }

  static Future<void> _showBlurredPopup({
    required BuildContext context,
    required String label,
    required Widget child,
    bool expandToFullHeight = false,
  }) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: label,
      barrierColor: AppColors.transparent,
      transitionDuration: reducedMotion
          ? const Duration(milliseconds: 140)
          : AppMotion.sheetDuration,
      pageBuilder: (context, animation, secondaryAnimation) {
        final topSafe = MediaQuery.paddingOf(context).top;
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => AppNav.pop(context),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                    child: Container(
                      color: AppColors.navyDarkText.withValues(alpha: 0.38),
                    ),
                  ),
                ),
              ),
              if (expandToFullHeight)
                Positioned.fill(
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.only(
                      top: topSafe + 12,
                      bottom: MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: ResponsiveCenter(
                      maxWidth: 600,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                  ),
                )
              else
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  top: topSafe + 12,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: ResponsiveCenter(
                        maxWidth: 600,
                        alignment: Alignment.bottomCenter,
                        child: child,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeDrawer,
          reverseCurve: AppMotion.easeOut,
        );
        final fade = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
          reverseCurve: Curves.easeOut,
        );
        if (reducedMotion) {
          return FadeTransition(opacity: fade, child: child);
        }
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.14),
              end: Offset.zero,
            ).animate(curve),
            child: child,
          ),
        );
      },
    );
  }
}

class _CommentsSheet extends ConsumerStatefulWidget {
  final FeedPost post;
  final String? highlightCommentId;

  const _CommentsSheet({required this.post, this.highlightCommentId});

  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final TextEditingController _commentController =
      MentionTextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final Map<String, GlobalKey> _commentKeys = {};
  FeedComment? _replyingToComment;
  bool _isClosing = false;
  bool _isFullScreen = false;
  bool _didScrollToHighlight = false;
  String? _activeHighlightCommentId;
  Timer? _highlightTimer;

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _sheetController.dispose();
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _maybeHighlightComment(List<FeedComment> comments) {
    final targetId = widget.highlightCommentId?.trim();
    if (targetId == null || targetId.isEmpty || _didScrollToHighlight) return;
    final found = comments.any((c) => c.id == targetId);
    if (!found) return;

    _didScrollToHighlight = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _commentKeys[targetId]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: 0.3,
        );
      }
      setState(() => _activeHighlightCommentId = targetId);
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(seconds: 1), () {
        if (mounted) setState(() => _activeHighlightCommentId = null);
      });
    });
  }

  void _onReplyToComment(FeedComment comment) {
    setState(() {
      _replyingToComment = comment;
      _commentController.text = '${comment.displayHandle} ';
      _commentController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commentController.text.length),
      );
    });
    _commentFocusNode.requestFocus();
  }

  void _openUserProfile(String authorId) {
    final trimmed = authorId.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    final sessionUserId = ref.read(sessionProvider).value?.userId;
    final isSelf =
        trimmed == 'kamu' ||
        (sessionUserId != null && trimmed == sessionUserId);
    AppNav.push(
      context,
      AppRoutes.userProfile(trimmed),
      builder: (_) => isSelf
          ? const ProfileMainView()
          : FeedOtherUserProfileView(userId: trimmed),
    );
  }

  void _cancelReply() {
    setState(() {
      _replyingToComment = null;
      if (_commentController.text.startsWith('@')) {
        _commentController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedsViewModelProvider);
    final post = state.posts.firstWhere(
      (p) => p.id == widget.post.id,
      orElse: () => widget.post,
    );
    final comments = state.commentsByPost[post.id] ?? const [];
    final feedsNotifier = ref.read(feedsViewModelProvider.notifier);
    _maybeHighlightComment(comments);

    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        final full = notification.extent >= 0.96;
        if (full != _isFullScreen && mounted) {
          setState(() => _isFullScreen = full);
        }
        if (!_isClosing && notification.extent <= 0.30) {
          _isClosing = true;
          AppNav.pop(context);
        }
        return false;
      },
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: 0.76,
        minChildSize: 0.22,
        maxChildSize: 1.0,
        expand: true,
        snap: true,
        snapSizes: const [0.76, 1.0],
        builder: (context, scrollController) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: context.pageBg,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(_isFullScreen ? 0 : 28),
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 20,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    border: Border(
                      bottom: BorderSide(color: context.dividerColor),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _PopupHandle(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Komentar & Suka',
                                    style: GoogleFonts.poppins(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Diskusi Postingan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StampButton(
                              variant: StampButtonVariant.badgeWithCount,
                              isStamped: state.likedPostIds.contains(post.id),
                              count: post.likesCount,
                              iconSize: 15,
                              minTouchTarget: 36,
                              onTap: () {
                                ref
                                    .read(feedsViewModelProvider.notifier)
                                    .toggleLike(post.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.depth == 0 &&
                          scrollInfo.metrics.axis == Axis.vertical &&
                          scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 160) {
                        unawaited(feedsNotifier.loadMoreComments(post.id));
                      }
                      return false;
                    },
                    child: CustomScrollView(
                      controller: scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // Without a caption the preview is an empty box.
                        if (post.caption.trim().isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                10,
                              ),
                              child: _CommentPostPreview(
                                post: post,
                                onUserTap: () =>
                                    _openUserProfile(post.authorId),
                              ),
                            ),
                          ),
                        if (feedsNotifier.hasNewerComments(post.id))
                          SliverToBoxAdapter(
                            child: Center(
                              child: TextButton.icon(
                                onPressed: () =>
                                    feedsNotifier.loadNewerComments(post.id),
                                icon: const Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: 18,
                                ),
                                label: const Text('Muat komentar lebih baru'),
                              ),
                            ),
                          ),
                        if (comments.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Center(
                                child: Text(
                                  'Jadilah yang pertama berkomentar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: context.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                            sliver: SliverList.separated(
                              itemCount: comments.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final comment = comments[index];
                                final itemKey = _commentKeys.putIfAbsent(
                                  comment.id,
                                  GlobalKey.new,
                                );
                                final isHighlighted =
                                    _activeHighlightCommentId == comment.id;
                                return KeyedSubtree(
                                  key: itemKey,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isHighlighted
                                          ? AppColors.brandBlue.withValues(
                                              alpha: 0.16,
                                            )
                                          : AppColors.transparent,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: _CommentRow(
                                      comment: comment,
                                      post: post,
                                      onUserTap: () =>
                                          _openUserProfile(comment.authorId),
                                      onDelete: () =>
                                          _confirmDeleteComment(comment),
                                      onReply: () => _onReplyToComment(comment),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        if (feedsNotifier.hasMoreComments(post.id))
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    border: Border(
                      top: BorderSide(color: context.dividerColor),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_replyingToComment != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            color: context.isDarkMode
                                ? AppColors.brandBlue.withValues(alpha: 0.16)
                                : AppColors.brandBluePastel.withValues(
                                    alpha: 0.5,
                                  ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.reply_rounded,
                                  size: 16,
                                  color: context.brandColor,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Membalas ${_replyingToComment!.displayHandle}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: context.isDarkMode
                                          ? context.brandColor
                                          : AppColors.brandBlueDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _cancelReply,
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: context.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: MentionSuggestionStrip(
                            controller: _commentController,
                            focusNode: _commentFocusNode,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          child: Row(
                            children: [
                              _StampPicker(postId: widget.post.id),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.pageBg,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: TextField(
                                    controller: _commentController,
                                    focusNode: _commentFocusNode,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: _submitComment,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: context.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: _replyingToComment != null
                                          ? 'Balas ${_replyingToComment!.displayHandle}...'
                                          : 'Tulis komentar atau tips...',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: context.textMuted,
                                      ),
                                      filled: false,
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Material(
                                color: AppColors.brandBlue,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () =>
                                      _submitComment(_commentController.text),
                                  child: const SizedBox(
                                    width: 42,
                                    height: 42,
                                    child: Icon(
                                      Icons.send_rounded,
                                      color: AppColors.cardWhite,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _submitComment(String text) async {
    if (text.trim().isEmpty) return;
    final sending = ref
        .read(feedsViewModelProvider.notifier)
        .addComment(widget.post.id, text);
    _commentController.clear();
    setState(() {
      _replyingToComment = null;
    });
    FocusScope.of(context).unfocus();

    final refusal = await sending;
    if (refusal == null || !mounted) return;
    _commentController.text = text;
    // A dialog, because a snackbar would sit behind this sheet.
    await showViajaDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Komentar tidak terkirim'),
        content: Text(refusal),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteComment(FeedComment comment) {
    showViajaDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Komentar?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ctx.textPrimary,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus komentar ini?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: ctx.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => AppNav.pop(ctx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ctx.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () => AppNav.pop(ctx, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.badgeRed,
              ),
            ),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true && mounted) {
        ref
            .read(feedsViewModelProvider.notifier)
            .deleteComment(widget.post.id, comment.id);
      }
    });
  }
}

class _CommentPostPreview extends StatelessWidget {
  final FeedPost post;
  final VoidCallback? onUserTap;

  const _CommentPostPreview({required this.post, this.onUserTap});

  String get _postHandle {
    final raw = post.handle.trim();
    if (raw.isNotEmpty) {
      return raw.startsWith('@') ? raw : '@$raw';
    }
    final slug = post.author.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      '',
    );
    return '@${slug.isEmpty ? 'penjelajah' : slug}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            key: ValueKey('comment-post-avatar-${post.authorId}'),
            onTap: onUserTap,
            behavior: HitTestBehavior.opaque,
            child: FeedAvatar(
              imagePath: post.avatarPath,
              size: 38,
              showStoryRing: false,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: onUserTap,
                        behavior: HitTestBehavior.opaque,
                        child: Text(
                          _postHandle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    ViajaChip(
                      label: post.level,
                      backgroundColor: context.isDarkMode
                          ? AppColors.brandBlue.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      textColor: context.isDarkMode
                          ? context.brandColor
                          : AppColors.brandBlueDark,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  post.caption.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (post.imagePath.isEmpty && post.badge != null)
            FeedBadgeEmblem(badge: post.badge!, size: 42)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FeedMediaPickerHelper.buildImageWidget(
                post.imagePath,
                width: 42,
                height: 42,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }
}

class _PopupHandle extends StatelessWidget {
  const _PopupHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: context.borderLight,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  final FeedComment comment;
  final FeedPost post;
  final VoidCallback? onUserTap;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;

  const _CommentRow({
    required this.comment,
    required this.post,
    this.onUserTap,
    this.onDelete,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner =
        (comment.authorId.isNotEmpty && comment.authorId == post.authorId) ||
        comment.author == post.author;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          key: ValueKey('comment-avatar-${comment.id}'),
          onTap: onUserTap,
          behavior: HitTestBehavior.opaque,
          child: FeedAvatar(
            imagePath: comment.avatarPath,
            size: 38,
            showStoryRing: false,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: isOwner
                  ? (context.isDarkMode
                      ? AppColors.brandBlue.withValues(alpha: 0.10)
                      : const Color(0xFFF0F7FF))
                  : context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: isOwner
                  ? Border.all(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.35)
                          : AppColors.brandBluePastel,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: AppColors.slateTextDark.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: onUserTap,
                              behavior: HitTestBehavior.opaque,
                              child: Text(
                                comment.displayHandle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          if (comment.level != null) ...[
                            const SizedBox(width: 5),
                            ViajaChip(
                              label: comment.level!,
                              backgroundColor: context.isDarkMode
                                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel,
                              textColor: context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.brandBlueDark,
                              fontSize: 9,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                            ),
                          ],
                          if (isOwner) ...[
                            const SizedBox(width: 5),
                            ViajaChip(
                              label: 'Pemilik',
                              backgroundColor: context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.navyDarkText,
                              textColor: context.isDarkMode
                                  ? const Color(0xFF082F49)
                                  : AppColors.cardWhite,
                              fontSize: 8,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      comment.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: onReply,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'Balas',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.brandColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (comment.isOwner ||
                        comment.authorId == 'kamu' ||
                        comment.author == 'Kamu') ...[
                      const SizedBox(width: 4),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onDelete,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 15,
                              color: context.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                MentionRichText(
                  comment.text,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.4,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StampPicker extends ConsumerWidget {
  final String postId;

  const _StampPicker({required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Kirim suka',
      padding: EdgeInsets.zero,
      onSelected: (stamp) =>
          ref.read(feedsViewModelProvider.notifier).addComment(postId, stamp),
      itemBuilder: (context) => [
        for (final stamp in ['👏', '❤️', '🔥', '🏞️'])
          PopupMenuItem<String>(
            value: stamp,
            child: Text(stamp, style: const TextStyle(fontSize: 20)),
          ),
      ],
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.isDarkMode
              ? AppColors.socialPink.withValues(alpha: 0.16)
              : AppColors.socialPinkPastel,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.socialPink.withValues(alpha: 0.35),
          ),
        ),
        child: const Icon(
          Icons.approval_rounded,
          color: AppColors.socialPink,
          size: 19,
        ),
      ),
    );
  }
}

final feedShareInvokerProvider =
    Provider<
      Future<ShareResult> Function({required String text, String? subject})
    >(
      (ref) =>
          ({required String text, String? subject}) => SharePlus.instance.share(
            ShareParams(text: text, subject: subject),
          ),
    );

enum FeedGallerySaveOutcome { saved, permissionDenied, noImage, failed }

final feedGallerySaverProvider =
    Provider<Future<FeedGallerySaveOutcome> Function(String imagePath)>(
      (ref) => _saveImageToGallery,
    );

Future<FeedGallerySaveOutcome> _saveImageToGallery(String photoPath) async {
  if (kIsWeb) return FeedGallerySaveOutcome.failed;
  final trimmed = photoPath.trim();
  if (trimmed.isEmpty) return FeedGallerySaveOutcome.noImage;

  try {
    var hasAccess = await Gal.hasPermission();
    if (!hasAccess) {
      hasAccess = await Gal.requestPermission();
    }
    if (!hasAccess) {
      return FeedGallerySaveOutcome.permissionDenied;
    }

    Uint8List bytes;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final response = await http.get(Uri.parse(trimmed));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return FeedGallerySaveOutcome.failed;
      }
      bytes = response.bodyBytes;
    } else if (trimmed.startsWith('assets/')) {
      final data = await rootBundle.load(trimmed);
      bytes = data.buffer.asUint8List();
    } else {
      final file = File(trimmed);
      if (!await file.exists()) {
        return FeedGallerySaveOutcome.failed;
      }
      bytes = await file.readAsBytes();
    }

    if (bytes.isEmpty) return FeedGallerySaveOutcome.failed;
    await Gal.putImageBytes(
      bytes,
      name: 'viaja_${DateTime.now().millisecondsSinceEpoch}',
    );
    return FeedGallerySaveOutcome.saved;
  } on GalException catch (e) {
    if (e.type == GalExceptionType.permissionDenied) {
      return FeedGallerySaveOutcome.permissionDenied;
    }
    return FeedGallerySaveOutcome.failed;
  } catch (_) {
    return FeedGallerySaveOutcome.failed;
  }
}

class _ShareSheet extends ConsumerStatefulWidget {
  final FeedPost post;

  const _ShareSheet({required this.post});

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  bool _isSavingPhoto = false;
  bool _isSharing = false;

  String get _postLink => AppShareLinks.feedPost(widget.post.id);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PopupHandle(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bagikan Perjalanan',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            text: 'Postingan oleh ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: context.textMuted,
                            ),
                            children: [
                              TextSpan(
                                text: widget.post.author,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _ShareSectionLabel(label: 'PILIH OPSI BAGIKAN'),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.share_rounded,
                      label: 'Bagikan ke Aplikasi Lain',
                      backgroundColor: AppColors.brandBlue,
                      iconColor: AppColors.cardWhite,
                      onTap: _isSharing
                          ? () {}
                          : () => _shareExternally(context),
                    ),
                  ),
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.link_rounded,
                      label: 'Salin Tautan',
                      backgroundColor: context.subtleBg,
                      iconColor: context.textPrimary,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: _postLink));
                        ref
                            .read(feedsViewModelProvider.notifier)
                            .incrementShareCount(widget.post.id);
                        AppNav.pop(context);
                        FeedDialogs.showSuccess(
                          context: context,
                          title: 'Sukses',
                          message: 'Tautan perjalanan berhasil disalin.',
                          buttonText: 'Lanjutkan',
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.download_rounded,
                      label: _isSavingPhoto ? 'Menyimpan...' : 'Unduh Foto',
                      backgroundColor: context.subtleBg,
                      iconColor: context.textPrimary,
                      onTap: _isSavingPhoto
                          ? () {}
                          : () => _downloadPhoto(context),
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

  Future<void> _shareExternally(BuildContext context) async {
    setState(() => _isSharing = true);
    final locationPart = widget.post.location.isNotEmpty
        ? ' di ${widget.post.location}'
        : '';
    final text =
        '${widget.post.title} oleh ${widget.post.author}$locationPart. Lihat perjalanannya di Viaja! $_postLink';
    try {
      final shareInvoker = ref.read(feedShareInvokerProvider);
      final result = await shareInvoker(text: text, subject: widget.post.title);
      if (!context.mounted) return;
      if (result.status != ShareResultStatus.unavailable) {
        ref
            .read(feedsViewModelProvider.notifier)
            .incrementShareCount(widget.post.id);
      }
      AppNav.pop(context);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka menu bagikan. Coba lagi.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Future<void> _downloadPhoto(BuildContext context) async {
    final photoPath = widget.post.images.isNotEmpty
        ? widget.post.images.first
        : widget.post.imagePath;
    setState(() => _isSavingPhoto = true);
    final outcome = await ref.read(feedGallerySaverProvider)(photoPath);
    if (!context.mounted) return;
    setState(() => _isSavingPhoto = false);

    switch (outcome) {
      case FeedGallerySaveOutcome.saved:
        AppNav.pop(context);
        FeedDialogs.showSuccess(
          context: context,
          title: 'Sukses',
          message: 'Foto berhasil disimpan ke galeri perangkat.',
          buttonText: 'Lanjutkan',
        );
      case FeedGallerySaveOutcome.permissionDenied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin penyimpanan galeri ditolak. Aktifkan izin di Pengaturan untuk menyimpan foto.',
            ),
          ),
        );
      case FeedGallerySaveOutcome.noImage:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan ini tidak memiliki foto untuk diunduh.'),
          ),
        );
      case FeedGallerySaveOutcome.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengunduh foto ke galeri. Coba lagi.'),
          ),
        );
    }
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    this.backgroundColor = AppColors.pageBackgroundAlt,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 23),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: context.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareSectionLabel extends StatelessWidget {
  final String label;

  const _ShareSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: context.textMuted,
      ),
    );
  }
}
