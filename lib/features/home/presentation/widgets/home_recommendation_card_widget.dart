import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class HomeRecommendationCardWidget extends StatelessWidget {
  static const double width = 210;
  static const double height = 220;
  static const double photoHeight = 105;

  final HomeRecommendationCard card;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const HomeRecommendationCardWidget({
    super.key,
    required this.card,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final item = card.item;
    return InkWell(
      key: ValueKey('home-reco-card-${item.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhoto(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _buildPrimaryChips(),
                  const SizedBox(height: 5),
                  _buildInfoChips(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final item = card.item;
    final rank = card.trendingRank;
    return SizedBox(
      height: photoHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: DestinationImage(
              imagePath: item.imagePath,
              fit: BoxFit.cover,
              iconSize: 40,
            ),
          ),
          Positioned(
            top: 6,
            left: 6,
            child: Material(
              color: AppColors.cardWhite.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('home-reco-favorite-${item.id}'),
                customBorder: const CircleBorder(),
                onTap: onFavoriteTap,
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 16,
                    color: isFavorite
                        ? AppColors.socialPink
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.cardWhite.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 13,
                    color: AppColors.rewardAmber,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    item.rating.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (rank != null)
            Positioned(
              left: 8,
              bottom: 8,
              child: _TrendingCapsule(
                key: ValueKey('home-reco-trending-${item.id}'),
                rank: rank,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPrimaryChips() {
    final isOpen = card.isOpen;
    return Row(
      children: [
        if (isOpen != null) ...[
          Flexible(
            child: ViajaChip(
              key: ValueKey('home-reco-status-${card.id}'),
              label: isOpen ? 'Buka' : 'Tutup',
              icon: Icons.schedule_rounded,
              backgroundColor: isOpen
                  ? AppColors.successGreenPastel
                  : AppColors.errorRedPastel,
              textColor: isOpen
                  ? AppColors.successGreenText
                  : AppColors.errorRedText,
              fontSize: 9,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            ),
          ),
          const SizedBox(width: 5),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.rewardAmberPastel,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '+${card.item.xpReward} XP',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.rewardAmberDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChips() {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          if (card.isHiddenGem)
            Flexible(
              child: ViajaChip(
                key: ValueKey('home-reco-hidden-gem-${card.id}'),
                label: 'Hidden Gems',
                icon: Icons.auto_awesome_rounded,
                backgroundColor: AppColors.missionPurplePastel,
                textColor: AppColors.missionPurpleText,
                fontSize: 9,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              ),
            ),
          if (card.isHiddenGem && card.isVisited) const SizedBox(width: 4),
          if (card.isVisited)
            Flexible(
              child: ViajaChip(
                key: ValueKey('home-reco-visited-${card.id}'),
                label: 'Sudah Dikunjungi',
                icon: Icons.check_circle_rounded,
                backgroundColor: AppColors.brandBluePastel,
                textColor: AppColors.brandBlueDark,
                fontSize: 9,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrendingCapsule extends StatelessWidget {
  final int rank;

  const _TrendingCapsule({super.key, required this.rank});

  LinearGradient? get _gradient {
    switch (rank) {
      case 1:
        return AppColors.trendingFirstGradient;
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null
            ? AppColors.slateTextDark.withValues(alpha: 0.76)
            : null,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 12,
            color: AppColors.cardWhite,
          ),
          const SizedBox(width: 3),
          Text(
            '#$rank Trending',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
        ],
      ),
    );
  }
}
