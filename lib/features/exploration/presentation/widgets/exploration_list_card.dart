import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationListCard extends StatelessWidget {
  final ExplorationDestination destination;
  final int? rank;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onDetailTap;
  final VoidCallback? onShareTap;

  static const double photoAspectRatio = 2.2;

  const ExplorationListCard({
    super.key,
    required this.destination,
    this.rank,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onDetailTap,
    this.onShareTap,
  });

  LinearGradient? _getTrendingGradient(int? rank) {
    if (rank == null) return null;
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

  Widget _buildThumbnailPlaceholder(BuildContext context) {
    return Container(
      width: double.infinity,
      color: context.pageBg,
      child: Center(
        child: Icon(
          Icons.landscape_rounded,
          size: 48,
          color: context.textMuted,
        ),
      ),
    );
  }

  Widget _buildInfoMeta(
    BuildContext context, {
    required Key valueKey,
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: context.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            key: valueKey,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _resolvedOpeningHours() {
    final serverHours =
        destination.info?.hoursText(DateTime.now())?.trim() ?? '';
    if (serverHours.isNotEmpty) return serverHours;
    final raw = destination.openingHours.trim();
    if (raw == 'Belum ada info') return '';
    return raw;
  }

  String _resolvedTicketPrice() {
    if (destination.ticketPriceValue case final price?) {
      return price == 0 ? 'Gratis' : formatRupiah(price);
    }
    final raw = destination.ticketPrice.trim();
    if (raw.isEmpty || raw == 'Belum ada info') return '';
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );
    final trendingGradient = _getTrendingGradient(rank);
    final hoursText = _resolvedOpeningHours();
    final priceText = _resolvedTicketPrice();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: photoAspectRatio,
                  child: ExplorationGrayscaleFilter.apply(
                    enabled: !destination.isOpen,
                    child: destination.assetPath != null
                        ? Image(
                            image: destinationImageProvider(
                              destination.assetPath!,
                            ),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildThumbnailPlaceholder(context),
                          )
                        : _buildThumbnailPlaceholder(context),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (trendingGradient != null &&
                                rank != null &&
                                rank! <= 3) ...[
                              Container(
                                key: ValueKey(
                                  'list-card-trending-badge-${destination.id}',
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: trendingGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '#$rank Trending',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.cardWhite,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.cardBg,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.shadowMedium,
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: AppColors.rewardAmber,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        destination.ratingSummary,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              key: ValueKey(
                                'list-card-share-button-${destination.id}',
                              ),
                              onTap:
                                  onShareTap ??
                                  () => ExplorationShareText.shareDestination(
                                    context,
                                    destination,
                                  ),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: AppColors.mapPhotoOverlay,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.share_outlined,
                                  size: 18,
                                  color: AppColors.cardWhite,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              key: ValueKey(
                                'list-card-favorite-button-${destination.id}',
                              ),
                              onTap: onFavoriteToggle,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: AppColors.mapPhotoOverlay,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: isFavorite
                                      ? AppColors.badgeRed
                                      : AppColors.cardWhite,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 10,
                  child: IgnorePointer(
                    child: Container(
                      key: ValueKey('list-card-coords-${destination.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mapPhotoOverlay,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: AppColors.cardWhite,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            destination.coordinatesLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              destination.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (destination.isVerified) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: context.brandColor,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      distanceText,
                      key: ValueKey('list-card-distance-${destination.id}'),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.brandColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        destination.address,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: context.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (destination.hasKnownHours) ...[
                      const SizedBox(width: 8),
                      ViajaChip(
                        label: destination.isOpen ? 'Buka' : 'Tutup',
                        backgroundColor: destination.isOpen
                            ? (context.isDarkMode
                                ? AppColors.successGreen.withValues(alpha: 0.16)
                                : AppColors.successGreenPastel)
                            : context.pageBg,
                        textColor: destination.isOpen
                            ? (context.isDarkMode
                                ? const Color(0xFF4ADE80)
                                : AppColors.successGreenDark)
                            : context.textMuted,
                        fontSize: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    if (hoursText.isNotEmpty)
                      _buildInfoMeta(
                        context,
                        valueKey: ValueKey('list-card-hours-${destination.id}'),
                        icon: Icons.schedule_rounded,
                        text: hoursText,
                      ),
                    if (priceText.isNotEmpty)
                      _buildInfoMeta(
                        context,
                        valueKey: ValueKey('list-card-price-${destination.id}'),
                        icon: Icons.confirmation_number_outlined,
                        text: priceText,
                      ),
                    _buildInfoMeta(
                      context,
                      valueKey: ValueKey('list-card-checkins-${destination.id}'),
                      icon: Icons.how_to_reg_rounded,
                      text: destination.checkInCountLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    CategoryChip(
                      label: destination.displayCategory,
                      icon: destination.categoryIcon,
                      hexColor: destination.categoryHexColor,
                      compact: true,
                    ),
                    ViajaChip(
                      label: '+${destination.xpReward} XP',
                      backgroundColor: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel,
                      textColor: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberText,
                      fontSize: 10,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    key: ValueKey('list-card-detail-button-${destination.id}'),
                  onTap: onDetailTap,
                  child: Container(
                    height: 44,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lihat Detail',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.cardWhite,
                        ),
                      ],
                    ),
                  ),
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
