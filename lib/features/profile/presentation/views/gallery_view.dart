import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_upload_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/category_popup_selector.dart';

class GalleryView extends ConsumerStatefulWidget {
  const GalleryView({super.key});

  @override
  ConsumerState<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends ConsumerState<GalleryView> {
  Widget _buildAvatar(String path) {
    return AppPathImage(
      path: path,
      filterQuality: FilterQuality.high,
      fallback: const Icon(Icons.person, color: AppColors.brandBlue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final categories = ref.watch(categoryNamesProvider);
    final publicCategories =
        ref.watch(publicCategoriesProvider).asData?.value ?? const [];
    final categoryByName = {
      for (final c in publicCategories) c.name.trim().toLowerCase(): c,
    };
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final profile = state.userProfile;
    final isTwoColumn = state.galleryLayoutMode == GalleryLayoutMode.twoColumn;
    final totalLikes = state.photos.fold<int>(
      0,
      (sum, photo) => sum + photo.likesCount,
    );

    final displayedPhotos = state.photos.where((p) {
      if (state.selectedPhotoFilter.startsWith('Semua') ||
          state.selectedPhotoFilter == 'Semua') {
        return true;
      }
      return p.categoryTag == state.selectedPhotoFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
          ),
        ),
        title: Text(
          'Galeri Foto',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await viewModel.refreshServerPhotos();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveLayout.horizontalPadding(context),
            vertical: 14,
          ),
          child: ResponsiveCenter(
            maxWidth: 1120,
            child: Column(
              children: [
              Container(
                padding: const EdgeInsets.all(16),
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
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.brandBlue,
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: _buildAvatar(profile.avatarPath),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            profile.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.slateTextDark,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          size: 13,
                                          color: AppColors.brandBlue,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '@${profile.username}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.slateTextMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandBluePastel,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        profile.levelTitle,
                                        style: GoogleFonts.poppins(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.brandBlueDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            PhotoUploadSheet.showForProfile(context, viewModel);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandBlue,
                            foregroundColor: AppColors.cardWhite,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.camera_alt, size: 14),
                          label: Text(
                            '+ Unggah',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatsMetricBox(
                            icon: Icons.camera_alt_outlined,
                            value: '${profile.photosCount}',
                            label: 'Foto Unggah',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatsMetricBox(
                            icon: Icons.groups_outlined,
                            value: AppNumberFormatter.formatCompact(
                              profile.followersCount,
                            ),
                            label: 'Pengikut',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatsMetricBox(
                            icon: Icons.favorite_border_rounded,
                            value: AppNumberFormatter.formatCompact(totalLikes),
                            label: 'Total Suka',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      viewModel.setSelectedSort(val);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'Terbaru',
                        child: Text('Urutkan: Terbaru'),
                      ),
                      const PopupMenuItem(
                        value: 'Terlama',
                        child: Text('Urutkan: Terlama'),
                      ),
                      const PopupMenuItem(
                        value: 'Terpopuler',
                        child: Text('Urutkan: Terpopuler'),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.slateDivider),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.swap_vert_rounded,
                            size: 16,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Urutkan: ${state.selectedSort}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.slateDivider),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                viewModel.setGalleryLayoutMode(
                                  GalleryLayoutMode.twoColumn,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isTwoColumn
                                      ? AppColors.brandBlue
                                      : AppColors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.grid_view_rounded,
                                  size: 16,
                                  color: isTwoColumn
                                      ? AppColors.cardWhite
                                      : AppColors.slateTextMuted,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                viewModel.setGalleryLayoutMode(
                                  GalleryLayoutMode.masonry,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: !isTwoColumn
                                      ? AppColors.brandBlue
                                      : AppColors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.view_agenda_rounded,
                                  size: 16,
                                  color: !isTwoColumn
                                      ? AppColors.cardWhite
                                      : AppColors.slateTextMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CategoryPopupSelector<String>(
                        key: const ValueKey(
                          'profile-gallery-category-selector',
                        ),
                        compact: true,
                        options: [
                          CategoryPopupOption(
                            value: 'Semua',
                            label: 'Semua Foto (${state.photos.length})',
                          ),
                          if (categories.isEmpty)
                            const CategoryPopupOption(
                              value: '__empty__',
                              label: 'Tidak ada kategori',
                              enabled: false,
                            )
                          else
                            for (final category in categories)
                              CategoryPopupOption(
                                value: category,
                                label: category,
                                icon: categoryByName[
                                        category.trim().toLowerCase()]
                                    ?.icon,
                                hexColor: categoryByName[
                                        category.trim().toLowerCase()]
                                    ?.hexColor,
                              ),
                        ],
                        selectedValues: [
                          state.selectedPhotoFilter.startsWith('Semua')
                              ? 'Semua'
                              : state.selectedPhotoFilter,
                        ],
                        allLabel: 'Semua Foto (${state.photos.length})',
                        onChanged: (values) => viewModel.setSelectedPhotoFilter(
                          values.firstOrNull ?? 'Semua',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (displayedPhotos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      state.photos.isEmpty
                          ? 'Tidak ada foto'
                          : 'Tidak ada foto ${state.selectedPhotoFilter}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ),
                )
              else if (isTwoColumn)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ResponsiveLayout.gridColumns(
                      context,
                      mobile: 2,
                      tablet: 3,
                      desktop: 4,
                    ),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: displayedPhotos.length,
                  itemBuilder: (context, index) {
                    return _buildPhotoCard(
                      displayedPhotos[index],
                      height: 200,
                      onTap: () {
                        PhotoDetailSheet.show(
                          context,
                          photo: displayedPhotos[index],
                          onLikeToggle: () {
                            viewModel.togglePhotoLike(
                              displayedPhotos[index].id,
                            );
                          },
                          onDelete: () => viewModel.deletePhoto(
                            displayedPhotos[index].id,
                          ),
                        );
                      },
                      onLikeTap: () {
                        viewModel.togglePhotoLike(displayedPhotos[index].id);
                      },
                    );
                  },
                )
              else if (ResponsiveLayout.isTabletOrDesktop(context))
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: displayedPhotos.length,
                  itemBuilder: (context, index) {
                    return _buildPhotoCard(
                      displayedPhotos[index],
                      height: 210,
                      onTap: () {
                        PhotoDetailSheet.show(
                          context,
                          photo: displayedPhotos[index],
                          onLikeToggle: () {
                            viewModel.togglePhotoLike(
                              displayedPhotos[index].id,
                            );
                          },
                          onDelete: () => viewModel.deletePhoto(
                            displayedPhotos[index].id,
                          ),
                        );
                      },
                      onLikeTap: () {
                        viewModel.togglePhotoLike(displayedPhotos[index].id);
                      },
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayedPhotos.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildPhotoCard(
                      displayedPhotos[index],
                      height: 210,
                      onTap: () {
                        PhotoDetailSheet.show(
                          context,
                          photo: displayedPhotos[index],
                          onLikeToggle: () {
                            viewModel.togglePhotoLike(
                              displayedPhotos[index].id,
                            );
                          },
                          onDelete: () => viewModel.deletePhoto(
                            displayedPhotos[index].id,
                          ),
                        );
                      },
                      onLikeTap: () {
                        viewModel.togglePhotoLike(displayedPhotos[index].id);
                      },
                    );
                  },
                ),
              const SizedBox(height: 24),
              if (displayedPhotos.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.slateDivider),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandBluePastel,
                        ),
                        child: const Icon(
                          Icons.explore_rounded,
                          size: 22,
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Semua Cerita Tertangkap Sempurna',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jelajahi destinasi baru di peta untuk membuka spot foto berikutnya.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsMetricBox({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.slateDivider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: AppColors.brandBlue),
              const SizedBox(width: 4),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: AppColors.slateTextLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoImage(String path) {
    return AppPathImage(
      path: path,
      filterQuality: FilterQuality.high,
      fallback: Container(
        color: AppColors.slateDivider,
        child: const Icon(Icons.image, color: AppColors.slateTextLight),
      ),
    );
  }

  Widget _buildPhotoCard(
    ProfilePhoto photo, {
    required double height,
    required VoidCallback onTap,
    required VoidCallback onLikeTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPhotoImage(photo.imagePath),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.transparent,
                      AppColors.black.withValues(alpha: 0.1),
                      AppColors.black.withValues(alpha: 0.8),
                    ],
                    stops: const [0.4, 0.65, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: onLikeTap,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          photo.isLikedByUser
                              ? Icons.favorite
                              : Icons.favorite_border_rounded,
                          size: 11,
                          color: AppColors.badgeRed,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          photo.likesCount.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      photo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 10,
                          color: AppColors.cardWhite,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            photo.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: AppColors.cardWhite.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      photo.date,
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        color: AppColors.cardWhite.withValues(alpha: 0.75),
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
