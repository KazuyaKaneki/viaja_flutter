import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/category_popup_selector.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';

class FeedOtherUserGalleryPreview extends ConsumerStatefulWidget {
  final List<FeedOtherUserPhoto> photos;
  final List<String>? categories;

  /// Called with the photo and its new liked state (server photos sync the
  /// like through this); null keeps the like on this screen only.
  final void Function(FeedOtherUserPhoto photo, bool liked)? onLikeChanged;

  const FeedOtherUserGalleryPreview({
    super.key,
    required this.photos,
    this.categories,
    this.onLikeChanged,
  });

  @override
  ConsumerState<FeedOtherUserGalleryPreview> createState() =>
      _FeedOtherUserGalleryPreviewState();
}

class _FeedOtherUserGalleryPreviewState
    extends ConsumerState<FeedOtherUserGalleryPreview> {
  late String _selectedFilter;
  late List<FeedOtherUserPhoto> _currentPhotos;

  @override
  void initState() {
    super.initState();
    _currentPhotos = List.from(widget.photos);
    _selectedFilter = 'Semua Foto (${_currentPhotos.length})';
  }

  @override
  void didUpdateWidget(covariant FeedOtherUserGalleryPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photos != widget.photos) {
      _currentPhotos = List.from(widget.photos);
      _selectedFilter = 'Semua Foto (${_currentPhotos.length})';
    }
  }

  void _onPhotoTap(FeedOtherUserPhoto photo) {
    _FeedOtherPhotoDetailSheet.show(
      context,
      photo: photo,
      onLikeToggle: () {
        setState(() {
          final index = _currentPhotos.indexWhere((p) => p.id == photo.id);
          if (index != -1) {
            final target = _currentPhotos[index];
            final wasLiked = target.isLikedByUser;
            widget.onLikeChanged?.call(target, !wasLiked);
            _currentPhotos[index] = target.copyWith(
              isLikedByUser: !wasLiked,
              likesCount: wasLiked
                  ? target.likesCount - 1
                  : target.likesCount + 1,
            );
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAllSelected =
        _selectedFilter.startsWith('Semua') || _selectedFilter == 'Semua';
    final displayedPhotos = isAllSelected
        ? _currentPhotos
        : _currentPhotos
              .where((p) => p.categoryTag == _selectedFilter)
              .toList();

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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${displayedPhotos.length} Foto',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Builder(
              builder: (context) {
                final List<String> categories =
                    widget.categories ??
                    (ref.watch(categoryNamesProvider) ?? const <String>[]);
                final publicCategories =
                    ref.watch(publicCategoriesProvider).asData?.value ??
                    const [];
                final byName = {
                  for (final c in publicCategories)
                    c.name.trim().toLowerCase(): c,
                };
                return CategoryPopupSelector<String>(
                  key: const ValueKey('feed-gallery-category-selector'),
                  options: [
                    CategoryPopupOption(
                      value: 'Semua',
                      label: 'Semua Foto (${_currentPhotos.length})',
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
                          icon: byName[category.trim().toLowerCase()]?.icon,
                          hexColor:
                              byName[category.trim().toLowerCase()]?.hexColor,
                        ),
                  ],
              selectedValues: [isAllSelected ? 'Semua' : _selectedFilter],
              allLabel: 'Semua Foto (${_currentPhotos.length})',
              onChanged: (values) => setState(() {
                final value = values.firstOrNull ?? 'Semua';
                _selectedFilter = value == 'Semua'
                    ? 'Semua Foto (${_currentPhotos.length})'
                    : value;
              }),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (displayedPhotos.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada foto untuk kategori ini',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedPhotos.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveLayout.gridColumns(
                  context,
                  mobile: 3,
                  tablet: 4,
                  desktop: 4,
                ),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                return _buildPhotoThumbnail(displayedPhotos[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(FeedOtherUserPhoto photo) {
    return InkWell(
      onTap: () => _onPhotoTap(photo),
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            feedPathImage(
              photo.imagePath,
              fallback: Container(
                color: AppColors.slateDivider,
                child: const Icon(
                  Icons.image_rounded,
                  color: AppColors.slateTextLight,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.transparent,
                    AppColors.transparent,
                    AppColors.black.withValues(alpha: 0.65),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 6,
              left: 6,
              right: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      photo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        photo.isLikedByUser
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 10,
                        color: photo.isLikedByUser
                            ? AppColors.socialPink
                            : AppColors.cardWhite,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${photo.likesCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedOtherPhotoDetailSheet extends StatefulWidget {
  final FeedOtherUserPhoto photo;
  final VoidCallback? onLikeToggle;

  const _FeedOtherPhotoDetailSheet({required this.photo, this.onLikeToggle});

  static Future<void> show(
    BuildContext context, {
    required FeedOtherUserPhoto photo,
    VoidCallback? onLikeToggle,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 600),
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) =>
          _FeedOtherPhotoDetailSheet(photo: photo, onLikeToggle: onLikeToggle),
    );
  }

  @override
  State<_FeedOtherPhotoDetailSheet> createState() =>
      _FeedOtherPhotoDetailSheetState();
}

class _FeedOtherPhotoDetailSheetState
    extends State<_FeedOtherPhotoDetailSheet> {
  late bool _isLiked;
  late int _likesCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.photo.isLikedByUser;
    _likesCount = widget.photo.likesCount;
  }

  void _handleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likesCount = _isLiked ? _likesCount + 1 : _likesCount - 1;
    });
    widget.onLikeToggle?.call();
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
                  CategoryChip(label: widget.photo.categoryTag),
                  IconButton(
                    onPressed: () => AppNav.pop(context),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.slateTextMuted,
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: feedPathImage(
                    widget.photo.imagePath,
                    fallback: Container(
                      color: AppColors.slateDivider,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          size: 48,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.photo.title,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.photo.location,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.slateTextLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 13,
                              color: AppColors.slateTextLight,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              widget.photo.date,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _handleLike,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isLiked
                            ? AppColors.socialPink.withValues(alpha: 0.12)
                            : AppColors.slateDivider,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: _isLiked
                                ? AppColors.socialPink
                                : AppColors.slateTextMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$_likesCount',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _isLiked
                                  ? AppColors.socialPink
                                  : AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.photo.caption.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.pageBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.photo.caption,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.slateTextMedium,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
