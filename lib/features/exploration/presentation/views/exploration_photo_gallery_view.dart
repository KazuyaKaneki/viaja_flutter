import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

class ExplorationPhotoGalleryView extends StatefulWidget {
  final ExplorationDestination destination;

  const ExplorationPhotoGalleryView({super.key, required this.destination});

  static List<String> galleryImagesFor(ExplorationDestination destination) {
    return destination.photoUrls;
  }

  @override
  State<ExplorationPhotoGalleryView> createState() =>
      _ExplorationPhotoGalleryViewState();
}

class _ExplorationPhotoGalleryViewState
    extends State<ExplorationPhotoGalleryView> {
  late final PageController _pageController;
  int _currentIndex = 0;
  bool _showGrid = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final images = ExplorationPhotoGalleryView.galleryImagesFor(destination);
    final total = images.isEmpty ? 0 : images.length;

    return Scaffold(
      key: const ValueKey('exploration-photo-gallery'),
      backgroundColor: AppColors.slateTextDark,
      body: SafeArea(
        child: Column(
          children: [
            ResponsiveCenter(
              maxWidth: 1200,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      key: const ValueKey('photo-gallery-close-button'),
                      onPressed: () => AppNav.maybePop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            destination.name,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '$total foto',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slateTextLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (total > 1)
                      IconButton(
                        tooltip: _showGrid ? 'Tampilan Layar Penuh' : 'Tampilan Grid',
                        onPressed: () => setState(() => _showGrid = !_showGrid),
                        icon: Icon(
                          _showGrid
                              ? Icons.fullscreen_rounded
                              : Icons.grid_view_rounded,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    if (total > 0 && !_showGrid)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mapPhotoOverlay,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_currentIndex + 1} / $total',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: images.isEmpty
                  ? _buildEmptyState()
                  : _showGrid
                  ? _buildGridGallery(context, images)
                  : ResponsiveCenter(
                      maxWidth: 1200,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: images.length,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) {
                          return InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 4.0,
                            child: Center(
                              child: Image(
                                image: destinationImageProvider(images[index]),
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildEmptyState(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildGridGallery(BuildContext context, List<String> images) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= ResponsiveLayout.wideDesktopBreakpoint
        ? 5
        : ResponsiveLayout.gridColumns(
            context,
            mobile: 2,
            tablet: 3,
            desktop: 4,
          );
    return ResponsiveCenter(
      maxWidth: 1200,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveLayout.horizontalPadding(context),
        vertical: 8,
      ),
      child: GridView.builder(
        itemCount: images.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemBuilder: (context, index) {
          final isSelected = index == _currentIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _currentIndex = index;
                _showGrid = false;
              });
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_pageController.hasClients) {
                  _pageController.jumpToPage(index);
                }
              });
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandBlue
                      : AppColors.white.withValues(alpha: 0.2),
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image(
                  image: destinationImageProvider(images[index]),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.image_outlined,
            size: 48,
            color: AppColors.slateTextLight,
          ),
          const SizedBox(height: 10),
          Text(
            'Belum ada foto untuk destinasi ini',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.cardWhite,
            ),
          ),
        ],
      ),
    );
  }
}
