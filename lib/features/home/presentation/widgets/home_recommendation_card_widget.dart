import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';

class HomeRecommendationCardWidget extends StatelessWidget {
  static const double width = 198;
  static const double height = 244;
  static const double photoHeight = 244;

  final HomeRecommendationCard card;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  /// When set, the card fills its parent width (used by the desktop grid).
  final double? widthOverride;
  final double? heightOverride;

  const HomeRecommendationCardWidget({
    super.key,
    required this.card,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.widthOverride,
    this.heightOverride,
  });

  @override
  Widget build(BuildContext context) {
    final item = card.item;
    return Material(
      color: AppColors.coastalSkyDeep,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey('home-reco-card-${item.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: widthOverride ?? width,
          height: heightOverride ?? height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                DestinationImage(
                  imagePath: item.imagePath,
                  fit: BoxFit.cover,
                  iconSize: 44,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.recoPosterR2Scrim,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_buildTopOverlay(), _buildBottomOverlay()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopOverlay() {
    final item = card.item;
    final rank = card.trendingRank;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              if (rank != null)
                _TrendingCapsule(
                  key: ValueKey('home-reco-trending-${item.id}'),
                  rank: rank,
                ),
              if (card.isHiddenGem)
                Container(
                  key: ValueKey('home-reco-hidden-gem-${card.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.coastalSkyLight,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Hidden Gem',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.coastalNavy,
                    ),
                  ),
                ),
              if (card.isVisited)
                Container(
                  key: ValueKey('home-reco-visited-${card.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statMintPastel.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 11,
                        color: AppColors.statMintText,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Dikunjungi',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statMintText,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Material(
          color: AppColors.white.withValues(alpha: 0.92),
          shape: CircleBorder(
            side: BorderSide(
              color: isFavorite
                  ? AppColors.homeFavRoseBorder
                  : AppColors.slateBorder,
            ),
          ),
          child: InkWell(
            key: ValueKey('home-reco-favorite-${item.id}'),
            customBorder: const CircleBorder(),
            onTap: onFavoriteTap,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 16,
                color: isFavorite
                    ? AppColors.homeFavRose
                    : AppColors.slateTextMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomOverlay() {
    final item = card.item;
    final isOpen = card.isOpen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Flexible(
              child: Text(
                item.location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.coastalSkyLight,
                ),
              ),
            ),
            if (isOpen != null) ...[
              Text(
                ' · ',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.coastalSkyLight,
                ),
              ),
              Container(
                key: ValueKey('home-reco-status-${card.id}'),
                child: Text(
                  isOpen ? 'Buka' : 'Tutup',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.coastalSkyLight,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.coastalSkyDeep.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.27),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 12,
                    color: AppColors.leagueGoldPedestalStart,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    item.rating.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.briefingAmberPillBg,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '+${item.xpReward} XP',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.briefingAmberText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrendingCapsule extends StatelessWidget {
  final int rank;

  const _TrendingCapsule({super.key, required this.rank});

  LinearGradient? get _gradient {
    switch (rank) {
      case 2:
        return AppColors.trendingSecondGradient;
      case 3:
        return AppColors.trendingThirdGradient;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _gradient;
    final backgroundColor = rank == 1
        ? AppColors.streakOrangeDark
        : AppColors.slateTextDark.withValues(alpha: 0.76);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? backgroundColor : null,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '#$rank Trending',
        style: GoogleFonts.poppins(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
    );
  }
}
