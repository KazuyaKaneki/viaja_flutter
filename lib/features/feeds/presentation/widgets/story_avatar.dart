import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_story_card.dart';

/// Story bubble shared by the Feeds story bar and the Home "Dari Teman"
/// section: round avatar with a blue ring (grey once viewed) and the name
/// underneath. [showAddBadge] adds the amber "+" used by the own story.
/// When [useCardStyle] is true (used in redesigned Feeds), delegates visual
/// presentation to [FeedStoryCard] while preserving [StoryAvatar] semantics.
class StoryAvatar extends StatelessWidget {
  static const double itemWidth = 68;
  static const double avatarSize = 56;

  final String imagePath;
  final String name;
  final bool showRing;
  final bool isViewed;
  final bool showAddBadge;
  final bool emphasizeName;
  final bool useCardStyle;
  final String? coverImagePath;
  final bool isOwnStory;
  final bool hasStoryItems;
  final VoidCallback onTap;

  const StoryAvatar({
    super.key,
    required this.imagePath,
    required this.name,
    required this.onTap,
    this.showRing = true,
    this.isViewed = false,
    this.showAddBadge = false,
    this.emphasizeName = false,
    this.useCardStyle = false,
    this.coverImagePath,
    this.isOwnStory = false,
    this.hasStoryItems = true,
  });

  @override
  Widget build(BuildContext context) {
    if (useCardStyle) {
      return FeedStoryCard(
        name: name,
        coverImagePath: coverImagePath ?? imagePath,
        avatarPath: imagePath,
        isOwnStory: isOwnStory,
        hasStoryItems: hasStoryItems,
        isViewed: isViewed,
        onTap: onTap,
      );
    }

    return SizedBox(
      width: itemWidth,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(36),
        child: Column(
          children: [
            SizedBox(
              width: avatarSize + 6,
              height: avatarSize + 6,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FeedAvatar(
                    imagePath: imagePath,
                    size: avatarSize,
                    showStoryRing: showRing,
                    isViewed: isViewed,
                  ),
                  if (showAddBadge)
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 17,
                        height: 17,
                        decoration: BoxDecoration(
                          color: AppColors.rewardAmber,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.cardBg,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 11,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: emphasizeName ? FontWeight.w600 : FontWeight.w500,
                color: context.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
