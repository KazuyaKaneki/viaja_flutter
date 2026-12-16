import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/mention_text.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_badge_attachment_card.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedPostCard extends StatelessWidget {
  final FeedPost post;
  final bool isLiked;
  final bool isSaved;
  final int commentCount;
  final int? shareCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback? onDelete;
  final VoidCallback? onAuthorTap;

  const FeedPostCard({
    required this.post,
    required this.isLiked,
    required this.isSaved,
    required this.commentCount,
    this.shareCount,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
    this.onDelete,
    this.onAuthorTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: context.borderColor) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.slateTextDark.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PostAuthor(
            post: post,
            onSave: onSave,
            onShare: onShare,
            onDelete: onDelete,
            onAuthorTap: onAuthorTap,
          ),
          if (post.allImages.isNotEmpty)
            _PostPhoto(
              post: post,
              onDoubleTap: () {
                HapticFeedback.lightImpact();
                onLike();
              },
            ),
          if (post.badge != null)
            GestureDetector(
              onDoubleTap: () {
                HapticFeedback.lightImpact();
                onLike();
              },
              child: post.allImages.isEmpty
                  ? FeedBadgeAttachmentCard(badge: post.badge!, isHero: true)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: FeedBadgeAttachmentCard(badge: post.badge!),
                    ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StampButton(
                      isStamped: isLiked,
                      count: post.likesCount,
                      onTap: onLike,
                      usePillSurface: true,
                      minTouchTarget: 40,
                      iconSize: 17,
                    ),
                    const SizedBox(width: 8),
                    _InteractionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      count: commentCount,
                      color: AppColors.slateTextMuted,
                      usePillSurface: true,
                      semanticsLabel: 'Komentar, $commentCount',
                      onTap: onComment,
                    ),
                    const SizedBox(width: 8),
                    _InteractionButton(
                      icon: Icons.send_outlined,
                      count: shareCount ?? post.sharesCount,
                      color: AppColors.slateTextMuted,
                      usePillSurface: true,
                      semanticsLabel:
                          'Bagikan, ${shareCount ?? post.sharesCount}',
                      onTap: onShare,
                    ),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: isSaved ? 'Hapus dari tersimpan' : 'Simpan',
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        child: InkWell(
                          onTap: onSave,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 36,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isSaved
                                  ? (context.isDarkMode
                                        ? context.brandColor.withValues(
                                            alpha: 0.16,
                                          )
                                        : AppColors.brandBluePastel)
                                  : context.subtleBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: isSaved
                                  ? context.brandColor
                                  : context.textMuted,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (post.caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  MentionRichText(
                    post.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.45,
                      color: context.textPrimary,
                    ),
                  ),
                ],
                if (post.hashtags.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: post.hashtags
                        .map(
                          (hashtag) => InkWell(
                            onTap: () => _openSearch(context, hashtag),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 2,
                              ),
                              child: Text(
                                hashtag,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandBlue,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  post.timeAgo,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openSearch(BuildContext context, String query) {
    final location = Uri(
      path: AppRoutes.feedsSearch,
      queryParameters: query.isEmpty ? null : {'q': query},
    ).toString();
    AppNav.push(
      context,
      location,
      builder: (_) => FeedsSearchView(initialQuery: query),
    );
  }
}

class _PostAuthor extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback? onDelete;
  final VoidCallback? onAuthorTap;

  const _PostAuthor({
    required this.post,
    required this.onSave,
    required this.onShare,
    this.onDelete,
    this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onAuthorTap,
              child: FeedAvatar(imagePath: post.avatarPath, size: 38),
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
                      flex: 3,
                      child: GestureDetector(
                        onTap: onAuthorTap,
                        child: Text(
                          post.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ViajaChip(
                      label: post.level,
                      backgroundColor: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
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
                    if (post.handle.trim().isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 2,
                        child: GestureDetector(
                          onTap: onAuthorTap,
                          child: Text(
                            post.handle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (post.location.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () {
                        final query = post.location.split(',').first.trim();
                        final location = Uri(
                          path: AppRoutes.feedsSearch,
                          queryParameters: query.isEmpty ? null : {'q': query},
                        ).toString();
                        AppNav.push(
                          context,
                          location,
                          builder: (_) => FeedsSearchView(initialQuery: query),
                        );
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.subtleBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 12,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                post.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slateTextMedium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'Hapus postingan') {
                _confirmDelete(context);
              } else {
                AppNav.pushPage(
                  context,
                  AppRoutes.feedReportPost,
                  extra: post,
                  builder: (_) => FeedReportPostView(post: post),
                );
              }
            },
            itemBuilder: (context) {
              if (post.authorId == 'kamu') {
                return [
                  PopupMenuItem(
                    value: 'Hapus postingan',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppColors.badgeRed,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Hapus Postingan',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.badgeRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ];
              }
              return [
                PopupMenuItem(
                  value: 'Laporkan postingan',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.flag_outlined,
                        size: 16,
                        color: AppColors.badgeRed,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Laporkan',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.badgeRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.slateTextMuted,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showViajaDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Postingan?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ctx.textPrimary,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus postingan perjalanan ini?',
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
                color: AppColors.slateTextMuted,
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
      if (confirmed == true && onDelete != null) {
        onDelete!();
      }
    });
  }
}

class _PostPhoto extends StatefulWidget {
  final FeedPost post;
  final VoidCallback? onDoubleTap;

  const _PostPhoto({required this.post, this.onDoubleTap});

  @override
  State<_PostPhoto> createState() => _PostPhotoState();
}

class _PostPhotoState extends State<_PostPhoto> {
  static const double _fallbackAspectRatio = 4 / 3;
  static const double _minAspectRatio = 0.8;
  static const double _maxAspectRatio = 1.77;
  static final Map<String, double> _aspectRatioCache = {};

  int _currentPhotoIndex = 0;
  late final PageController _pageController;
  late double _resolvedAspectRatio;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _resolvedAspectRatio = _initialRatioFor(widget.post);
    _resolvePrimaryImageRatio();
  }

  @override
  void didUpdateWidget(covariant _PostPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldPrimary = _primaryImagePath(oldWidget.post);
    final newPrimary = _primaryImagePath(widget.post);
    if (oldPrimary != newPrimary) {
      _resolvedAspectRatio = _initialRatioFor(widget.post);
      _resolvePrimaryImageRatio();
    }
  }

  @override
  void dispose() {
    _detachImageListener();
    _pageController.dispose();
    super.dispose();
  }

  String _primaryImagePath(FeedPost post) {
    final images = post.allImages;
    return images.isNotEmpty ? images.first : post.imagePath;
  }

  double _initialRatioFor(FeedPost post) {
    final path = _primaryImagePath(post);
    return _aspectRatioCache[path] ?? _fallbackAspectRatio;
  }

  void _detachImageListener() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _resolvePrimaryImageRatio() {
    _detachImageListener();
    final path = _primaryImagePath(widget.post);
    if (path.trim().isEmpty || _aspectRatioCache.containsKey(path)) return;

    try {
      final provider = FeedMediaPickerHelper.getImageProviderForMeasurement(
        path,
      );
      final stream = provider.resolve(ImageConfiguration.empty);
      _imageStream = stream;
      _imageListener = ImageStreamListener((imageInfo, synchronousCall) {
        try {
          final width = imageInfo.image.width.toDouble();
          final height = imageInfo.image.height.toDouble();
          if (width > 0 && height > 0) {
            final clamped = (width / height)
                .clamp(_minAspectRatio, _maxAspectRatio)
                .toDouble();
            _aspectRatioCache[path] = clamped;
            if (mounted && (clamped - _resolvedAspectRatio).abs() > 0.01) {
              setState(() {
                _resolvedAspectRatio = clamped;
              });
            }
          }
        } catch (_) {
          // A web `<img>`-drawn image exposes no `dart:ui.Image`; keep the
          // fallback ratio instead of failing the whole image stream.
          if (kIsWeb) _aspectRatioCache[path] = _fallbackAspectRatio;
        }
      }, onError: (error, stackTrace) {});
      stream.addListener(_imageListener!);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.post.allImages;
    final displayImages = images.isNotEmpty ? images : [widget.post.imagePath];
    final hasMultipleImages = displayImages.length > 1;
    final hasBottomOverlay =
        hasMultipleImages || widget.post.completedMission != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: GestureDetector(
            onDoubleTap: widget.onDoubleTap,
            child: AspectRatio(
              aspectRatio: _resolvedAspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasMultipleImages)
                    _buildTappablePhoto(
                      context,
                      displayImages.first,
                      0,
                      errorPlaceholder: Container(
                        color: AppColors.brandBluePastel,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.landscape_rounded,
                          color: AppColors.brandBlue,
                          size: 48,
                        ),
                      ),
                    )
                  else
                    PageView.builder(
                      controller: _pageController,
                      itemCount: displayImages.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPhotoIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return _buildTappablePhoto(
                          context,
                          displayImages[index],
                          index,
                          errorPlaceholder: Container(
                            color: AppColors.brandBluePastel,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.landscape_rounded,
                              color: AppColors.brandBlue,
                              size: 48,
                            ),
                          ),
                        );
                      },
                    ),
                  if (hasBottomOverlay)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 68,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.slateTextDark.withValues(alpha: 0.77),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (hasMultipleImages)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.photoOverlayDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_currentPhotoIndex + 1}/${displayImages.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ),
                  if (hasMultipleImages)
                    Positioned(
                      bottom: widget.post.completedMission != null ? 44 : 10,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(displayImages.length, (
                            index,
                          ) {
                            final isActive = index == _currentPhotoIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 2.5,
                              ),
                              width: isActive ? 14 : 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.cardWhite
                                    : AppColors.cardWhite.withValues(
                                        alpha: 0.5,
                                      ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  if (widget.post.completedMission != null)
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: ViajaChip(
                                icon: Icons.flag_rounded,
                                iconColor: AppColors.infoCyan,
                                label:
                                    'Misi Selesai · ${widget.post.completedMission!.name}',
                                backgroundColor: AppColors.photoOverlayDark,
                                textColor: AppColors.cardWhite,
                                fontSize: 10,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ViajaChip(
                              label: '+${widget.post.completedMission!.xp} XP',
                              backgroundColor: AppColors.rewardAmberPastel,
                              textColor: AppColors.rewardAmberText,
                              fontSize: 10,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTappablePhoto(
    BuildContext context,
    String path,
    int index, {
    required Widget errorPlaceholder,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showFeedPhotoViewer(
        context,
        widget.post.allImages.isEmpty
            ? [widget.post.imagePath]
            : widget.post.allImages,
        index,
      ),
      child: ColoredBox(
        color: context.subtleBg,
        child: SizedBox.expand(
          child: FeedMediaPickerHelper.buildImageWidget(
            path,
            fit: BoxFit.cover,
            errorPlaceholder: errorPlaceholder,
          ),
        ),
      ),
    );
  }
}

void _showFeedPhotoViewer(
  BuildContext context,
  List<String> images,
  int initialIndex,
) {
  final reducedMotion = AppMotion.isReducedMotion(context);
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup foto',
    barrierColor: Colors.black,
    transitionDuration: reducedMotion
        ? const Duration(milliseconds: 140)
        : AppMotion.dialogDuration,
    pageBuilder: (context, animation, secondaryAnimation) =>
        _FeedPhotoViewer(images: images, initialIndex: initialIndex),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
        reverseCurve: AppMotion.easeOut,
      );
      final fade = FadeTransition(opacity: curved, child: child);
      if (reducedMotion) return fade;
      return ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
        child: fade,
      );
    },
  );
}

class _FeedPhotoViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FeedPhotoViewer({required this.images, required this.initialIndex});

  @override
  State<_FeedPhotoViewer> createState() => _FeedPhotoViewerState();
}

class _FeedPhotoViewerState extends State<_FeedPhotoViewer> {
  late int _currentIndex = widget.initialIndex;
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) => InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: SizedBox.expand(
                child: FeedMediaPickerHelper.buildImageWidget(
                  widget.images[index],
                  fit: BoxFit.contain,
                  errorPlaceholder: const Icon(
                    Icons.broken_image_rounded,
                    color: Colors.white70,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: 'Tutup foto',
                onPressed: () => AppNav.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ),
          if (widget.images.length > 1)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${_currentIndex + 1}/${widget.images.length}',
                      style: const TextStyle(color: Colors.white),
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

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final int? count;
  final String? semanticsLabel;
  final Color color;
  final VoidCallback onTap;
  final bool usePillSurface;

  const _InteractionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.count,
    this.semanticsLabel,
    this.usePillSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final rowContent = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: usePillSurface ? 17 : 21),
        if (count != null) ...[
          const SizedBox(width: 5),
          Text(
            AppNumberFormatter.formatCompact(count!),
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: usePillSurface ? 0 : 48,
          minHeight: usePillSurface ? 40 : 48,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(usePillSurface ? 999 : 24),
          child: usePillSurface
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: context.subtleBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: rowContent,
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: rowContent,
                ),
        ),
      ),
    );
  }
}
