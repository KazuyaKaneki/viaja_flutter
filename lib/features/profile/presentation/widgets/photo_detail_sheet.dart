import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';

class PhotoDetailSheet extends StatelessWidget {
  final ProfilePhoto photo;
  final VoidCallback? onLikeToggle;
  final VoidCallback? onDelete;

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
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      photo.categoryTag,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandBlueDark,
                      ),
                    ),
                  ),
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
                                  'Foto "${photo.title}" akan dihapus dari galeri profil Anda.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.slateTextMedium,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(false),
                                    child: Text(
                                      'Batal',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.slateTextMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(true),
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
                              onDelete!();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Foto "${photo.title}" berhasil dihapus.',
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
                        onPressed: () => Navigator.of(context).pop(),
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
                    Navigator.of(context).pop();
                    final rawName = photo.location.contains(',')
                        ? photo.location.split(',').first.trim()
                        : photo.title;
                    final matchedDest = DestinationCatalog.all.where((d) {
                      final name = d.name.toLowerCase();
                      final raw = rawName.toLowerCase();
                      return name.contains(raw) || raw.contains(name) || photo.title.toLowerCase().contains(name);
                    }).firstOrNull;
                    final destName = matchedDest?.name ?? rawName;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FeedCreatePostView(
                          initialDestinationName: destName,
                          initialLocation: photo.location,
                          initialSpot: 'Spot: ${photo.title}',
                          initialImagePath: photo.imagePath,
                          initialCaption: photo.caption,
                        ),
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
                  onPressed: () => Navigator.of(context).pop(),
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
