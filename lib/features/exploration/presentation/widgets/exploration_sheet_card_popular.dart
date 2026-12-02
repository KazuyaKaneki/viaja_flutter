import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationSheetCardPopular extends StatelessWidget {
  final ExplorationDestination destination;
  final int rank;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback? onShareTap;

  const ExplorationSheetCardPopular({
    super.key,
    required this.destination,
    required this.rank,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );
    final ratingText =
        '★ ${destination.rating.toStringAsFixed(1).replaceAll('.', ',')} (${destination.reviewCountFormatted})';
    final xpText = '+${destination.xpReward} XP';

    final (LinearGradient gradient, String badgeText)? badgeConfig =
        switch (rank) {
          1 => (AppColors.trendingFirstGradient, '#1 Trending'),
          2 => (AppColors.trendingSecondGradient, '#2 Trending'),
          3 => (AppColors.trendingThirdGradient, '#3 Trending'),
          _ => null,
        };

    return Material(
             color: Colors.transparent,
             child: InkWell(
               borderRadius: BorderRadius.circular(ExplorationSheetCardDimensions.cardRadius),
               onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(
          bottom: ExplorationSheetCardDimensions.cardBottomMargin,
        ),
        padding: const EdgeInsets.all(
          ExplorationSheetCardDimensions.cardPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(
            ExplorationSheetCardDimensions.cardRadius,
          ),
          border: Border.all(color: AppColors.slateBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ExplorationGrayscaleFilter.apply(
              enabled: !destination.isOpen,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      ExplorationSheetCardDimensions.thumbnailRadius,
                    ),
                    child: SizedBox(
                      width: ExplorationSheetCardDimensions.thumbnailSize,
                      height: ExplorationSheetCardDimensions.thumbnailSize,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          destination.assetPath != null
                              ? Image(
                                  image: destinationImageProvider(
                                    destination.assetPath!,
                                  ),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildPlaceholder(),
                                )
                              : _buildPlaceholder(),
                          Positioned(
                            left: 4,
                            right: 4,
                            bottom: 4,
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Container(
                                key: ValueKey(
                                  'popular-sheet-card-coords-${destination.id}',
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mapPhotoOverlay,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    destination.coordinatesLabel,
                                    style: GoogleFonts.poppins(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.cardWhite,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (badgeConfig != null)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          gradient: badgeConfig.$1,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowMedium,
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          badgeConfig.$2,
                          style: GoogleFonts.poppins(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: ExplorationSheetCardDimensions.contentGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    destination.name,
                    style: GoogleFonts.poppins(
                      fontSize: ExplorationSheetCardDimensions.titleFontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(
                    height: ExplorationSheetCardDimensions.titleSubtitleGap,
                  ),
                  Text(
                    destination.address,
                    style: GoogleFonts.poppins(
                      fontSize: ExplorationSheetCardDimensions.subtitleFontSize,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(
                    height: ExplorationSheetCardDimensions.subtitleChipsGap,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ViajaChip(
                          label: ratingText,
                          backgroundColor: AppColors.rewardAmberPastel,
                          textColor: AppColors.rewardAmberText,
                          fontSize: ExplorationSheetCardDimensions.chipFontSize,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ExplorationSheetCardDimensions
                                .chipHorizontalPadding,
                            vertical: ExplorationSheetCardDimensions
                                .chipVerticalPadding,
                          ),
                        ),
                        const SizedBox(
                          width: ExplorationSheetCardDimensions.chipGap,
                        ),
                        ViajaChip(
                          label: xpText,
                          backgroundColor: AppColors.brandBluePastel,
                          textColor: AppColors.brandBlueDark,
                          fontSize: ExplorationSheetCardDimensions.chipFontSize,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ExplorationSheetCardDimensions
                                .chipHorizontalPadding,
                            vertical: ExplorationSheetCardDimensions
                                .chipVerticalPadding,
                          ),
                        ),
                        const SizedBox(
                          width: ExplorationSheetCardDimensions.chipGap,
                        ),
                        ViajaChip(
                          key: ValueKey(
                            'popular-sheet-card-checkins-${destination.id}',
                          ),
                          label: destination.checkInCountLabel,
                          backgroundColor: AppColors.statMintPastel,
                          textColor: AppColors.statMintText,
                          fontSize: ExplorationSheetCardDimensions.chipFontSize,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ExplorationSheetCardDimensions
                                .chipHorizontalPadding,
                            vertical: ExplorationSheetCardDimensions
                                .chipVerticalPadding,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        key: ValueKey(
                          'popular-sheet-card-share-button-${destination.id}',
                        ),
                        onTap:
                            onShareTap ??
                            () => ExplorationShareText.shareDestination(
                              context,
                              destination,
                            ),
                        child: const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Icon(
                            Icons.share_outlined,
                            size: 18,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onFavoriteTap,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isFavorite
                                ? AppColors.socialPink
                                : AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  distanceText,
                  style: GoogleFonts.poppins(
                    fontSize: ExplorationSheetCardDimensions.titleFontSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: destination.isOpen
                            ? AppColors.successGreen
                            : AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      destination.isOpen ? 'Buka' : 'Tutup',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: destination.isOpen
                            ? AppColors.successGreenDark
                            : AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
             ),
           );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: ExplorationSheetCardDimensions.thumbnailSize,
      height: ExplorationSheetCardDimensions.thumbnailSize,
      color: AppColors.pageBackground,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: ExplorationSheetCardDimensions.placeholderIconSize,
          color: AppColors.slateTextMuted,
        ),
      ),
    );
  }
}
