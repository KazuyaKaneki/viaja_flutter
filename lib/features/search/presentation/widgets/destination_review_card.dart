import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/rating_stars.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class DestinationReviewCard extends StatelessWidget {
  final DestinationReview review;
  final VoidCallback? onDelete;

  const DestinationReviewCard({
    required this.review,
    this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: AppPathImage(
                  path: review.avatarPath,
                  width: 38,
                  height: 38,
                  fallback: Container(
                    width: 38,
                    height: 38,
                    color: context.isDarkMode
                        ? AppColors.brandBlue.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    child: Icon(
                      Icons.person_rounded,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: GoogleFonts.poppins(
                        color: context.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      review.dateLabel,
                      style: GoogleFonts.poppins(
                        color: context.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating),
              if (review.isCurrentUser && onDelete != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.badgeRed,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 11),
          Text(
            review.message,
            style: GoogleFonts.poppins(
              color: context.textSecondary,
              fontSize: 11,
              height: 1.55,
            ),
          ),
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 11),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: review.photos.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AppPathImage(
                    path: review.photos[index],
                    width: 86,
                    height: 72,
                    fallback: Container(
                      width: 86,
                      height: 72,
                      color: context.dividerColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
