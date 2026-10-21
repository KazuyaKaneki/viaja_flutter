import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';

class SearchDestinationCard extends StatelessWidget {
  final Destination destination;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onOpen;

  const SearchDestinationCard({
    required this.destination,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.slateBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 190,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Image.asset(
                        destination.imagePath,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: AppColors.brandBluePastel),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _RatingBadge(
                        rating: destination.rating,
                        reviewCount: destination.reviewCount,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Material(
                        color: AppColors.slateTextDark.withValues(alpha: 0.72),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onFavoriteTap,
                          child: SizedBox(
                            width: 34,
                            height: 34,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite
                                  ? AppColors.socialPink
                                  : AppColors.cardWhite,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Row(
                        children: [
                          _ImageMetaBadge(
                            icon: Icons.location_on_outlined,
                            label: destination.coordinates,
                          ),
                          if (destination.trekDuration.isNotEmpty) ...[
                            const SizedBox(width: 5),
                            _ImageMetaBadge(
                              icon: Icons.access_time_rounded,
                              label: destination.trekDuration,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: const _ExplorerAvatars(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            destination.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: AppColors.slateTextDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppNumberFormatter.formatDistanceKm(
                                destination.distanceKm,
                              ),
                              style: GoogleFonts.poppins(
                                color: AppColors.brandBlue,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'JARAK TEMPUH',
                              style: GoogleFonts.poppins(
                                color: AppColors.slateTextMuted,
                                fontSize: 7,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.35,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: AppColors.slateTextMuted,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      destination.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: AppColors.slateTextMedium,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 5,
                            children: destination.tags.take(2).map((tag) {
                              final isLevel = tag.toLowerCase().startsWith(
                                'level',
                              );
                              return _DestinationTag(
                                label: tag,
                                background: isLevel
                                    ? AppColors.durationPastel
                                    : AppColors.pageBackground,
                                foreground: isLevel
                                    ? AppColors.durationText
                                    : AppColors.slateTextMedium,
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(width: 5),
                        _ExperienceBadge(xpReward: destination.xpReward),
                      ],
                    ),
                    const SizedBox(height: 11),
                    SizedBox(
                      width: double.infinity,
                      height: 35,
                      child: FilledButton(
                        onPressed: onOpen,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandBlue,
                          foregroundColor: AppColors.cardWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lihat Detail',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, size: 15),
                          ],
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
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const _RatingBadge({required this.rating, required this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.slateTextDark.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: AppColors.rewardAmber,
            size: 14,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: GoogleFonts.poppins(
              color: AppColors.cardWhite,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '($reviewCount ulasan)',
            style: GoogleFonts.poppins(
              color: AppColors.cardWhite,
              fontSize: 8,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageMetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ImageMetaBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.slateTextDark.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.brandBlueLight, size: 12),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: AppColors.cardWhite,
              fontSize: 7,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplorerAvatars extends StatelessWidget {
  const _ExplorerAvatars();

  static const _avatarPaths = [
    'assets/images/feeds/avatar_farel.png',
    'assets/images/feeds/avatar_nduy.png',
    'assets/images/feeds/avatar_rakhuy_explorer.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final path in _avatarPaths)
          Container(
            margin: const EdgeInsets.only(left: 0),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardWhite, width: 1.2),
              image: DecorationImage(
                image: AssetImage(path),
                fit: BoxFit.cover,
              ),
            ),
          ),
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.slateTextDark.withValues(alpha: 0.8),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardWhite, width: 1.2),
          ),
          child: Text(
            '+5',
            style: GoogleFonts.poppins(
              color: AppColors.cardWhite,
              fontSize: 6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DestinationTag extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _DestinationTag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: foreground,
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ExperienceBadge extends StatelessWidget {
  final int xpReward;

  const _ExperienceBadge({required this.xpReward});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: AppColors.rewardAmberText,
            size: 12,
          ),
          const SizedBox(width: 3),
          Text(
            '+${AppNumberFormatter.formatThousands(xpReward)} XP',
            style: GoogleFonts.poppins(
              color: AppColors.rewardAmberText,
              fontSize: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
