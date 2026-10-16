import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/stamp_button.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class FeedPostCard extends StatelessWidget {
  final FeedPost post;
  final bool isLiked;
  final bool isSaved;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback? onAuthorTap;

  const FeedPostCard({
    required this.post,
    required this.isLiked,
    required this.isSaved,
    required this.commentCount,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
    this.onAuthorTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: Offset(0, 4),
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
            onAuthorTap: onAuthorTap,
          ),
          _PostPhoto(post: post),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StampButton(
                      isStamped: isLiked,
                      count: post.likesCount,
                      onTap: onLike,
                    ),
                    const SizedBox(width: 8),
                    _InteractionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      color: AppColors.slateTextMuted,
                      semanticsLabel: 'Komentar, $commentCount',
                      onTap: onComment,
                    ),
                    const SizedBox(width: 14),
                    _InteractionButton(
                      icon: Icons.send_outlined,
                      color: AppColors.slateTextMuted,
                      onTap: onShare,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onSave,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: isSaved
                            ? AppColors.brandBlue
                            : AppColors.slateTextMuted,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  post.handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  post.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  children: post.hashtags
                      .map(
                        (hashtag) => Text(
                          hashtag,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 4),
                Text(
                  post.timeAgo,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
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
}

class _PostAuthor extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback? onAuthorTap;

  const _PostAuthor({
    required this.post,
    required this.onSave,
    required this.onShare,
    this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 9),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAuthorTap,
            child: FeedAvatar(imagePath: post.avatarPath, size: 36),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: onAuthorTap,
                        child: Text(
                          post.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyDarkText,
                          ),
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
                const SizedBox(height: 1),
                GestureDetector(
                  onTap: onAuthorTap,
                  child: Text(
                    post.handle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 12,
                      color: AppColors.brandBlue,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        post.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'Simpan postingan') {
                onSave();
              } else if (action == 'Bagikan postingan') {
                onShare();
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FeedReportPostView(post: post),
                  ),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Simpan postingan', child: Text('Simpan')),
              PopupMenuItem(value: 'Bagikan postingan', child: Text('Bagikan')),
              PopupMenuItem(value: 'Laporkan postingan', child: Text('Laporkan')),
            ],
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
}

class _PostPhoto extends StatefulWidget {
  final FeedPost post;

  const _PostPhoto({required this.post});

  @override
  State<_PostPhoto> createState() => _PostPhotoState();
}

class _PostPhotoState extends State<_PostPhoto> {
  int _currentPhotoIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.post.allImages;
    final hasMultipleImages = images.length > 1;

    return AspectRatio(
      aspectRatio: 1.66,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!hasMultipleImages)
            Image.asset(
              images.isNotEmpty ? images.first : widget.post.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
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
              itemCount: images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPhotoIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Image.asset(
                  images[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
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
                  '${_currentPhotoIndex + 1}/${images.length}',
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
              bottom: widget.post.completedMission != null ? 40 : 10,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final isActive = index == _currentPhotoIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: isActive ? 14 : 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.cardWhite
                            : AppColors.cardWhite.withValues(alpha: 0.5),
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
                        label: 'Misi Selesai · ${widget.post.completedMission!.name}',
                        backgroundColor: AppColors.photoOverlayDark,
                        textColor: AppColors.cardWhite,
                        fontSize: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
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
                        horizontal: 8,
                        vertical: 4,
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
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final String? semanticsLabel;
  final Color color;
  final VoidCallback onTap;

  const _InteractionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Icon(icon, color: color, size: 21),
        ),
      ),
    );
  }
}
