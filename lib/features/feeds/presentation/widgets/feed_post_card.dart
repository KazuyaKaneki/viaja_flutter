import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';

class FeedPostCard extends StatelessWidget {
  final FeedPost post;
  final bool isLiked;
  final bool isSaved;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  const FeedPostCard({
    required this.post,
    required this.isLiked,
    required this.isSaved,
    required this.commentCount,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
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
          _PostAuthor(post: post, onSave: onSave, onShare: onShare),
          _PostPhoto(post: post),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _InteractionButton(
                      icon: isLiked
                          ? Icons.front_hand_rounded
                          : Icons.front_hand_outlined,
                      label: _formatCount(post.likesCount + (isLiked ? 1 : 0)),
                      color: AppColors.coralAccent,
                      labelColor: AppColors.slateTextDark,
                      onTap: onLike,
                    ),
                    const SizedBox(width: 14),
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

  String _formatCount(int count) {
    if (count >= 1000) {
      final formatted = (count / 1000).toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}k';
    }
    return count.toString();
  }
}

class _PostAuthor extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onSave;
  final VoidCallback onShare;

  const _PostAuthor({
    required this.post,
    required this.onSave,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 9),
      child: Row(
        children: [
          FeedAvatar(imagePath: post.avatarPath, size: 36),
          const SizedBox(width: 9),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        post.level,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlueDark,
                        ),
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Laporan diterima')),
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

class _PostPhoto extends StatelessWidget {
  final FeedPost post;

  const _PostPhoto({required this.post});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.66,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            post.imagePath,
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
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.navyDarkText.withValues(alpha: 0.76),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 14,
                    color: AppColors.rewardAmber,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    post.questLabel.replaceAll('  ', ' '),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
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
  final String? label;
  final String? semanticsLabel;
  final Color color;
  final Color? labelColor;
  final VoidCallback onTap;

  const _InteractionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.label,
    this.semanticsLabel,
    this.labelColor,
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 21),
              if (label != null) ...[
                const SizedBox(width: 5),
                Text(
                  label!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: labelColor ?? color,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
