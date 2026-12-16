import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';

/// Vertical photo-preview story card used exclusively in the Feeds story strip
/// (`feeds_main_view.dart`). Home continues using [StoryAvatar] unchanged.
class FeedStoryCard extends StatelessWidget {
  static const double itemWidth = 82;
  static const double itemHeight = 112;
  static const double cardRadius = 16;

  final String name;
  final String coverImagePath;
  final String avatarPath;
  final bool isOwnStory;
  final bool hasStoryItems;
  final bool isViewed;
  final VoidCallback onTap;

  const FeedStoryCard({
    super.key,
    required this.name,
    required this.coverImagePath,
    required this.avatarPath,
    required this.onTap,
    this.isOwnStory = false,
    this.hasStoryItems = true,
    this.isViewed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOwnStory && !hasStoryItems) {
      return SizedBox(
        width: itemWidth,
        height: itemHeight,
        child: Material(
          color: context.isDarkMode
              ? AppColors.brandBlue.withValues(alpha: 0.16)
              : AppColors.brandBluePastel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius),
            side: BorderSide(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.4)
                  : const Color(0xFFBAE6FD),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(cardRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.brandBlue,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.add_rounded,
                      color: AppColors.cardWhite,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: itemWidth,
      height: itemHeight,
      child: Material(
        color: context.isDarkMode
            ? context.subtleBg
            : AppColors.brandBluePastel,
        borderRadius: BorderRadius.circular(cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(cardRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FeedMediaPickerHelper.buildImageWidget(
                coverImagePath.isNotEmpty ? coverImagePath : avatarPath,
                fit: BoxFit.cover,
                errorPlaceholder: Container(
                  color: context.isDarkMode
                      ? AppColors.brandBlue.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.landscape_rounded,
                    color: context.brandColor,
                    size: 28,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.35, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.slateTextDark.withValues(alpha: 0.80),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: FeedAvatar(
                  imagePath: avatarPath,
                  size: 26,
                  showStoryRing: true,
                  isViewed: isViewed,
                ),
              ),
              Positioned(
                left: 8,
                right: isOwnStory ? 28 : 8,
                bottom: 8,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
              if (isOwnStory)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.rewardAmber,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.cardWhite,
                        width: 1.8,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.add_rounded,
                      size: 12,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Companion card in the Feeds story strip that opens [FeedsSearchView]
/// so users can discover and follow other travelers.
class FeedAddFriendStoryCard extends StatelessWidget {
  final VoidCallback onTap;

  const FeedAddFriendStoryCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: FeedStoryCard.itemWidth,
      height: FeedStoryCard.itemHeight,
      child: Material(
        color: context.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FeedStoryCard.cardRadius),
          side: BorderSide(color: context.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FeedStoryCard.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.brandBlue.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 17,
                    color: context.brandColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tambah',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
