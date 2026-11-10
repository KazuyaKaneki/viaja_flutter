import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_badge_attachment_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class FeedInteractionSheets {
  const FeedInteractionSheets._();

  static Future<void> showComments({
    required BuildContext context,
    required WidgetRef ref,
    required FeedPost post,
  }) {
    unawaited(ref.read(feedsViewModelProvider.notifier).loadComments(post.id));

    return _showBlurredPopup(
      context: context,
      label: 'Komentar dan suka',
      child: _CommentsSheet(post: post),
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
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: label,
      barrierColor: AppColors.transparent,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                    child: Container(
                      color: AppColors.navyDarkText.withValues(alpha: 0.38),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedPadding(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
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

  const _CommentsSheet({required this.post});

  @override
  ConsumerState<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<_CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  FeedComment? _replyingToComment;

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _onReplyToComment(FeedComment comment) {
    setState(() {
      _replyingToComment = comment;
      final handle = comment.author.replaceAll(' ', '');
      _commentController.text = '@$handle ';
      _commentController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commentController.text.length),
      );
    });
    _commentFocusNode.requestFocus();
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
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final topPadding = MediaQuery.paddingOf(context).top;
    final maxHeight = (screenHeight - bottomInset - topPadding - 32).clamp(
      450.0,
      screenHeight * 0.76,
    );

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PopupHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Komentar & Suka',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                      Text(
                        'Diskusi Postingan',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.slateTextLight,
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
                  minTouchTarget: 40,
                  onTap: () {
                    ref
                        .read(feedsViewModelProvider.notifier)
                        .toggleLike(post.id);
                  },
                ),
                const SizedBox(width: 8),
                _PopupCloseButton(onPressed: () => Navigator.of(context).pop()),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _CommentPostPreview(post: post),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: comments.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'Jadilah yang pertama berkomentar',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    shrinkWrap: true,
                    itemCount: comments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _CommentRow(
                      comment: comments[index],
                      post: post,
                      onDelete: () => _confirmDeleteComment(comments[index]),
                      onReply: () => _onReplyToComment(comments[index]),
                    ),
                  ),
          ),
          Container(
            color: AppColors.cardWhite,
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
                      color: AppColors.brandBluePastel.withValues(alpha: 0.5),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.reply_rounded,
                            size: 16,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Membalas ${_replyingToComment!.author}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brandBlueDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: _cancelReply,
                            behavior: HitTestBehavior.opaque,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                          ),
                        ],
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
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.pageBackgroundAlt,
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
                                color: AppColors.navyDarkText,
                              ),
                              decoration: InputDecoration(
                                hintText: _replyingToComment != null
                                    ? 'Balas ${_replyingToComment!.author}...'
                                    : 'Tulis komentar atau tips...',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.slateTextLight,
                                ),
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
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.send_rounded,
                                color: AppColors.cardWhite,
                                size: 20,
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
  }

  void _submitComment(String text) {
    if (text.trim().isEmpty) return;
    ref.read(feedsViewModelProvider.notifier).addComment(widget.post.id, text);
    _commentController.clear();
    setState(() {
      _replyingToComment = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _confirmDeleteComment(FeedComment comment) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Komentar?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDarkText,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus komentar ini?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.slateTextDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slateTextMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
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

  const _CommentPostPreview({required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.brandBluePastel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          FeedAvatar(imagePath: post.avatarPath, size: 38, showStoryRing: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        post.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    ViajaChip(
                      label: post.level,
                      backgroundColor: AppColors.brandBluePastel,
                      textColor: AppColors.brandBlueDark,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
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
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (post.imagePath.isEmpty && post.badge != null)
            FeedBadgeEmblem(badge: post.badge!, size: 44)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FeedMediaPickerHelper.buildImageWidget(
                post.imagePath,
                width: 44,
                height: 44,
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
        margin: const EdgeInsets.only(top: 10, bottom: 12),
        width: 48,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.slateBorderLight,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

class _PopupCloseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _PopupCloseButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.slateBorderLight,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            Icons.close_rounded,
            color: AppColors.navyDarkText,
            size: 18,
          ),
        ),
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  final FeedComment comment;
  final FeedPost post;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;

  const _CommentRow({
    required this.comment,
    required this.post,
    this.onDelete,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner =
        (comment.authorId.isNotEmpty && comment.authorId == post.authorId) ||
        comment.author == post.author;
    final spans = <TextSpan>[];
    final mentionPattern = RegExp(r'@[A-Za-z0-9_]+');
    var offset = 0;
    for (final match in mentionPattern.allMatches(comment.text)) {
      if (match.start > offset) {
        spans.add(TextSpan(text: comment.text.substring(offset, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: const TextStyle(
            color: AppColors.brandBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      offset = match.end;
    }
    if (offset < comment.text.length) {
      spans.add(TextSpan(text: comment.text.substring(offset)));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeedAvatar(
          imagePath: comment.avatarPath,
          size: 38,
          showStoryRing: true,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              border: Border.all(
                color: isOwner
                    ? AppColors.brandBluePastel
                    : AppColors.slateBorder,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                    ),
                    if (comment.level != null) ...[
                      const SizedBox(width: 5),
                      ViajaChip(
                        label: comment.level!,
                        backgroundColor: AppColors.brandBluePastel,
                        textColor: AppColors.brandBlueDark,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                      ),
                    ],
                    if (isOwner) ...[
                      const SizedBox(width: 5),
                      ViajaChip(
                        label: 'Pemilik',
                        backgroundColor: AppColors.navyDarkText,
                        textColor: AppColors.cardWhite,
                        fontSize: 8,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                      ),
                    ],
                    const SizedBox(width: 6),
                    Text(
                      comment.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: onReply,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            'Balas',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (comment.authorId == 'kamu' ||
                        comment.author == 'Kamu') ...[
                      const Spacer(),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onDelete,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 15,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text.rich(
                  TextSpan(children: spans),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.slateTextDark,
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
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.socialPink),
        ),
        child: const Icon(
          Icons.approval_rounded,
          color: AppColors.socialPink,
          size: 20,
        ),
      ),
    );
  }
}

class _ShareSheet extends ConsumerStatefulWidget {
  final FeedPost post;

  const _ShareSheet({required this.post});

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const _contacts = [
    FeedTraveler(
      id: 'opung',
      name: 'Opung',
      handle: '@opung',
      level: 'Lvl 12',
      avatarPath: 'assets/images/avatar_default.png',
      isOnline: true,
    ),
    FeedTraveler(
      id: 'febri',
      name: 'Febri',
      handle: '@febri',
      level: 'Lvl 14',
      avatarPath: 'assets/images/avatar_default.png',
    ),
    FeedTraveler(
      id: 'yusuf',
      name: 'Yusuf',
      handle: '@yusuf',
      level: 'Lvl 12',
      avatarPath: 'assets/images/avatar_default.png',
    ),
    FeedTraveler(
      id: 'ronaldo',
      name: 'Ronaldo',
      handle: '@ronaldo',
      level: 'Lvl 11',
      avatarPath: 'assets/images/avatar_default.png',
    ),
    FeedTraveler(
      id: 'abdul',
      name: 'Abdul',
      handle: '@abdul',
      level: 'Lvl 10',
      avatarPath: 'assets/images/avatar_default.png',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(
      feedsViewModelProvider.select((state) => state.selectedShareTargetIds),
    );
    final contacts = _contacts
        .where((contact) => contact.name.toLowerCase().contains(_query))
        .toList();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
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
                            color: AppColors.navyDarkText,
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            text: 'Postingan oleh ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.slateTextMuted,
                            ),
                            children: [
                              TextSpan(
                                text: widget.post.author,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navyDarkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PopupCloseButton(
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.slateTextMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim().toLowerCase()),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.navyDarkText,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: 'Kirim langsung ke teman...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const _ShareSectionLabel(label: 'SERING BERINTERAKSI'),
              const SizedBox(height: 12),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: contacts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    final isSelected = selected.contains(contact.id);
                    return InkWell(
                      onTap: () => ref
                          .read(feedsViewModelProvider.notifier)
                          .toggleShareTarget(contact.id),
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 54,
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                FeedAvatar(
                                  imagePath: contact.avatarPath,
                                  size: 48,
                                  showStoryRing: contact.isOnline,
                                ),
                                if (contact.isOnline)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 13,
                                      height: 13,
                                      decoration: BoxDecoration(
                                        color: AppColors.successGreen,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.cardWhite,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (isSelected)
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandBlue,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: AppColors.cardWhite,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              contact.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.slateTextDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              const _ShareSectionLabel(label: 'OPSI LAINNYA'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'IG Story',
                      iconColor: AppColors.cardWhite,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.rewardAmber,
                          AppColors.socialPink,
                          AppColors.missionPurple,
                        ],
                      ),
                      onTap: () => _shareToChannel(context, 'IG Story'),
                    ),
                  ),
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'WhatsApp',
                      backgroundColor: AppColors.successGreen,
                      iconColor: AppColors.cardWhite,
                      onTap: () => _shareToChannel(context, 'WhatsApp'),
                    ),
                  ),
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.link_rounded,
                      label: 'Salin Tautan',
                      backgroundColor: AppColors.pageBackgroundAlt,
                      iconColor: AppColors.slateTextDark,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: _postLink));
                        ref
                            .read(feedsViewModelProvider.notifier)
                            .incrementShareCount(widget.post.id);
                        Navigator.of(context).pop();
                        FeedDialogs.showSuccess(
                          context: context,
                          title: 'Sukses',
                          message: 'Tautan perjalanan berhasil disalin.',
                          buttonText: 'Continue',
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: _ShareOption(
                      icon: Icons.download_rounded,
                      label: 'Unduh Foto',
                      backgroundColor: AppColors.pageBackgroundAlt,
                      iconColor: AppColors.slateTextDark,
                      onTap: () => _copyPhotoLink(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: selected.isEmpty ? null : _sendToSelected,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    disabledBackgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    disabledForegroundColor: AppColors.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Kirim Secara Terpisah',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendToSelected() {
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    viewModel.incrementShareCount(widget.post.id);
    viewModel.clearShareTargets();
    Navigator.of(context).pop();
    FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message: 'Perjalanan ${widget.post.title} berhasil dibagikan.',
      buttonText: 'Continue',
    );
  }

  String get _postLink => 'https://viaja.app/feeds/${widget.post.id}';

  void _shareToChannel(BuildContext context, String channel) {
    final text =
        '${widget.post.title} oleh ${widget.post.author} di ${widget.post.location}. Lihat perjalanannya di Viaja! $_postLink';
    Clipboard.setData(ClipboardData(text: text));
    ref
        .read(feedsViewModelProvider.notifier)
        .incrementShareCount(widget.post.id);
    Navigator.of(context).pop();
    FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message:
          'Teks bagikan disalin ke clipboard. Tempel di $channel untuk membagikan perjalanan ini.',
      buttonText: 'Continue',
    );
  }

  void _copyPhotoLink(BuildContext context) {
    final photoPath = widget.post.images.isNotEmpty
        ? widget.post.images.first
        : widget.post.imagePath;
    Clipboard.setData(
      ClipboardData(
        text: '$_postLink/foto?src=${Uri.encodeComponent(photoPath)}',
      ),
    );
    Navigator.of(context).pop();
    FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message: 'Tautan foto disalin ke clipboard. Buka tautan di peramban untuk mengunduh foto.',
      buttonText: 'Continue',
    );
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color iconColor;
  final Gradient? gradient;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    this.backgroundColor = AppColors.pageBackgroundAlt,
    required this.iconColor,
    this.gradient,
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
              color: gradient == null ? backgroundColor : null,
              gradient: gradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 23),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextDark,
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
        color: AppColors.slateTextLight,
      ),
    );
  }
}
