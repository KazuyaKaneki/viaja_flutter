import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileGalleryPreview extends StatelessWidget {
  final List<ProfilePhoto> photos;
  final String selectedFilter;
  final ValueChanged<String> onFilterSelected;
  final VoidCallback onViewAllTap;
  final VoidCallback onUploadTap;
  final ValueChanged<ProfilePhoto>? onPhotoTap;

  const ProfileGalleryPreview({
    super.key,
    required this.photos,
    required this.selectedFilter,
    required this.onFilterSelected,
    required this.onViewAllTap,
    required this.onUploadTap,
    this.onPhotoTap,
  });

  Widget _buildThumbnailImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (ctx, err, stack) => Container(
          color: AppColors.slateDivider,
          child: const Icon(Icons.image, color: AppColors.slateTextLight),
        ),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (ctx, err, stack) => Container(
        color: AppColors.slateDivider,
        child: const Icon(Icons.image, color: AppColors.slateTextLight),
      ),
    );
  }

  static const List<String> categories = [
    'Gunung & Alam',
    'Wisata Budaya',
    'Bahari',
    'Kuliner',
  ];

  @override
  Widget build(BuildContext context) {
    final filterList = ['Semua Foto (${photos.length})', ...categories];
    final isAllSelected =
        selectedFilter.startsWith('Semua') || selectedFilter == 'Semua';
    final displayedPhotos = isAllSelected
        ? photos
        : photos.where((p) => p.categoryTag == selectedFilter).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateDivider),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Galeri Foto Petualangan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dokumentasi visual perjalanan & checkpoint',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onViewAllTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: AppColors.brandBlue,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filterList.map((filter) {
                final isSelected = filter.startsWith('Semua')
                    ? isAllSelected
                    : filter == selectedFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => onFilterSelected(filter),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandBlue
                            : AppColors.slateDivider,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        filter,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.cardWhite
                              : AppColors.slateTextMedium,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: displayedPhotos.isNotEmpty
                          ? _buildPhotoThumbnail(displayedPhotos[0])
                          : const SizedBox(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: displayedPhotos.length > 1
                          ? _buildPhotoThumbnail(displayedPhotos[1])
                          : const SizedBox(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: displayedPhotos.length > 2
                          ? _buildPhotoThumbnail(displayedPhotos[2])
                          : const SizedBox(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: displayedPhotos.length > 3
                          ? _buildPhotoThumbnail(displayedPhotos[3])
                          : const SizedBox(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: displayedPhotos.length > 4
                          ? _buildPhotoThumbnail(displayedPhotos[4])
                          : const SizedBox(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _buildUploadActionButton(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(ProfilePhoto photo) {
    return InkWell(
      onTap: onPhotoTap != null ? () => onPhotoTap!(photo) : null,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildThumbnailImage(photo.imagePath),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.transparent,
                    AppColors.black.withValues(alpha: 0.2),
                    AppColors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.4, 0.7, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite,
                      size: 9,
                      color: AppColors.badgeRed,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      photo.likesCount.toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 6,
              right: 6,
              bottom: 6,
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 9,
                    color: AppColors.cardWhite,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      photo.location.split(',').first.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadActionButton() {
    return InkWell(
      onTap: onUploadTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.brandBlueLight, AppColors.brandBlue],
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowBrand,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_photo_alternate_rounded,
              color: AppColors.cardWhite,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              'Unggah Foto',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '+50 XP',
              style: GoogleFonts.poppins(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
