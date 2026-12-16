import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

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

  Widget _buildPhotoContent(BuildContext context, String path) {
    return AppPathImage(
      path: path,
      filterQuality: FilterQuality.high,
      fallback: Container(
        color: context.dividerColor,
        child: Icon(
          Icons.image,
          size: 40,
          color: context.textMuted,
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
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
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
                    color: context.borderColor,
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
                            final confirm = await showViajaDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: ctx.cardBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: Text(
                                  'Hapus Foto?',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: ctx.textPrimary,
                                  ),
                                ),
                                content: Text(
                                  'Foto "${photo.title}" akan dihapus dari galeri profil kamu.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: ctx.textSecondary,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => AppNav.pop(ctx, false),
                                    child: Text(
                                      'Batal',
                                      style: GoogleFonts.poppins(
                                        color: ctx.textSecondary,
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
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 11,
                  child: _buildPhotoContent(context, photo.imagePath),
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
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 13,
                              color: context.brandColor,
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
                                  color: context.textSecondary,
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
                            ? (context.isDarkMode
                                  ? AppColors.socialPink.withValues(alpha: 0.16)
                                  : AppColors.socialPinkPastel)
                            : context.subtleBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: photo.isLikedByUser
                              ? AppColors.socialPink.withValues(alpha: 0.4)
                              : context.borderColor,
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
                                : context.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${photo.likesCount}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: photo.isLikedByUser
                                  ? AppColors.badgeRed
                                  : context.textPrimary,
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
                  color: context.subtleBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.dividerColor),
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
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          photo.date,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      photo.caption,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: context.textSecondary,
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
                child: OutlinedButton(
                  onPressed: () => AppNav.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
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
