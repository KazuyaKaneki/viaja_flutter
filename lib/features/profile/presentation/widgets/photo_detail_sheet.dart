import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';

class PhotoDetailSheet extends StatelessWidget {
  final ProfilePhoto photo;
  final VoidCallback? onLikeToggle;
  final FutureOr<bool> Function()? onDelete;

  const PhotoDetailSheet({
    super.key,
    required this.photo,
    this.onLikeToggle,
    this.onDelete,
  });

  Widget _buildPhotoContent(String path) {
    return AppPathImage(
      path: path,
      filterQuality: FilterQuality.high,
      fallback: Container(
        color: AppColors.slateDivider,
        child: const Icon(
          Icons.image,
          size: 40,
          color: AppColors.slateTextLight,
        ),
      ),
    );
  }

  static Future<void> show(
    BuildContext context, {
    required ProfilePhoto photo,
    VoidCallback? onLikeToggle,
    FutureOr<bool> Function()? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => PhotoDetailSheet(
        photo: photo,
        onLikeToggle: onLikeToggle,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.90;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.slateBorder,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CategoryChip(label: photo.categoryTag),
                  Row(
                    children: [
                      if (onDelete != null)
                        IconButton(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppColors.cardWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: Text(
                                  'Hapus Foto?',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: AppColors.slateTextDark,
                                  ),
                                ),
                                content: Text(
                                  'Foto "${photo.title}" akan dihapus dari galeri profil kamu.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.slateTextMedium,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => AppNav.pop(ctx, false),
                                    child: Text(
                                      'Batal',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.slateTextMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => AppNav.pop(ctx, true),
                                    child: Text(
                                      'Hapus',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.badgeRed,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true && context.mounted) {
                              final deleted = await Future<bool>.value(
                                onDelete!(),
                              );
                              if (!context.mounted) return;
                              if (deleted) {
                                AppNav.pop(context);
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    deleted
                                        ? 'Foto "${photo.title}" berhasil dihapus.'
                                        : 'Gagal menghapus foto "${photo.title}". Coba lagi.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.badgeRed,
                          ),
                        ),
                      IconButton(
                        onPressed: () => AppNav.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 22,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 11,
                  child: _buildPhotoContent(photo.imagePath),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo.title,
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 13,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                photo.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: onLikeToggle,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: photo.isLikedByUser
                            ? AppColors.socialPinkPastel
                            : AppColors.pageBackgroundAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: photo.isLikedByUser
                              ? AppColors.socialPink.withValues(alpha: 0.4)
                              : AppColors.slateBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            photo.isLikedByUser
                                ? Icons.favorite
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: photo.isLikedByUser
                                ? AppColors.badgeRed
                                : AppColors.slateTextMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${photo.likesCount}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: photo.isLikedByUser
                                  ? AppColors.badgeRed
                                  : AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slateDivider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Catatan Petualangan',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        Text(
                          photo.date,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      photo.caption,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextMedium,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final destName = photo.location.contains(',')
                        ? photo.location.split(',').first.trim()
                        : photo.title;
                    final args = FeedCreatePostArgs(
                      initialDestinationName: destName,
                      initialLocation: photo.location,
                      initialSpot: 'Spot: ${photo.title}',
                      initialImagePath: photo.imagePath,
                      initialCaption: photo.caption,
                    );
                    AppNav.pop(context);
                    AppNav.push(
                      context,
                      AppRoutes.feedCreate,
                      extra: args,
                      builder: (_) => FeedCreatePostView(
                        initialDestinationName: args.initialDestinationName,
                        initialLocation: args.initialLocation,
                        initialSpot: args.initialSpot,
                        initialImagePath: args.initialImagePath,
                        initialCaption: args.initialCaption,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                  label: Text(
                    'Unggah ke Feeds',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => AppNav.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navyDarkText,
                    side: const BorderSide(color: AppColors.slateBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(
                    'Tutup Tampilan',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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
