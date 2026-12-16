import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_near.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_card_popular.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationBottomSheet extends ConsumerStatefulWidget {
  static const double sheetCardListBottomBuffer = 10.0;

  final List<ExplorationDestination> destinations;
  final ValueChanged<ExplorationDestination>? onDestinationSelected;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final DraggableScrollableController? controller;
  final VoidCallback? onClose;
  final bool docked;

  const ExplorationBottomSheet({
    super.key,
    required this.destinations,
    this.onDestinationSelected,
    this.initialChildSize = 0.45,
    this.minChildSize = 0.0,
    this.maxChildSize = 0.75,
    this.controller,
    this.onClose,
    this.docked = false,
  });

  @override
  ConsumerState<ExplorationBottomSheet> createState() =>
      _ExplorationBottomSheetState();
}

class _ExplorationBottomSheetState
    extends ConsumerState<ExplorationBottomSheet> {
  late double _effectiveMaxSize;
  late List<double> _snapSizes;
  bool _hasTriggeredClose = false;
  DraggableScrollableController? _internalController;

  DraggableScrollableController get _effectiveController =>
      widget.controller ??
      (_internalController ??= DraggableScrollableController());

  @override
  void initState() {
    super.initState();
    _effectiveMaxSize = widget.maxChildSize.clamp(0.50, 0.92);
    _snapSizes = widget.minChildSize <= 0.05
        ? List<double>.unmodifiable([0.0, 0.20, 0.45, _effectiveMaxSize])
        : List<double>.unmodifiable([
            widget.minChildSize,
            0.45,
            _effectiveMaxSize,
          ]);
    widget.controller?.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ExplorationBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
    }
    final nextMaxSize = widget.maxChildSize.clamp(0.50, 0.92);
    if ((nextMaxSize - _effectiveMaxSize).abs() > 0.0005) {
      _effectiveMaxSize = nextMaxSize;
      _snapSizes = widget.minChildSize <= 0.05
          ? List<double>.unmodifiable([0.0, 0.20, 0.45, _effectiveMaxSize])
          : List<double>.unmodifiable([
              widget.minChildSize,
              0.45,
              _effectiveMaxSize,
            ]);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    final ctrl = widget.controller;
    if (ctrl == null || !ctrl.isAttached) return;
    if (ctrl.size > 0.05) {
      _hasTriggeredClose = false;
    } else if (!_hasTriggeredClose) {
      _hasTriggeredClose = true;
      widget.onClose?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final favorites = ref.watch(explorationFavoritesProvider);
    final favoritesNotifier = ref.read(explorationFavoritesProvider.notifier);

    if (widget.docked) {
      return _buildSurface(
        context,
        scrollController: null,
        state: state,
        viewModel: viewModel,
        favorites: favorites,
        favoritesNotifier: favoritesNotifier,
      );
    }

    return DraggableScrollableSheet(
      controller: _effectiveController,
      initialChildSize: widget.initialChildSize.clamp(
        widget.minChildSize,
        _effectiveMaxSize,
      ),
      minChildSize: widget.minChildSize,
      maxChildSize: _effectiveMaxSize,
      snap: true,
      snapSizes: _snapSizes,
      builder: (context, scrollController) => _buildSurface(
        context,
        scrollController: scrollController,
        state: state,
        viewModel: viewModel,
        favorites: favorites,
        favoritesNotifier: favoritesNotifier,
      ),
    );
  }

  Widget _buildSurface(
    BuildContext context, {
    required ScrollController? scrollController,
    required dynamic state,
    required ExplorationViewModel viewModel,
    required Set<String> favorites,
    required dynamic favoritesNotifier,
  }) {
        return ClippedSheetSurface(
          color: context.cardBg,
          borderRadius: widget.docked
              ? BorderRadius.circular(20)
              : const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
          child: Column(
            children: [
              if (widget.docked)
                const SizedBox(height: 16)
              else
                ExplorationSheetDragRegion(
                  key: const ValueKey('exploration-bottom-sheet-drag-region'),
                  controller: _effectiveController,
                  snapSizes: _snapSizes,
                  minSize: widget.minChildSize,
                  maxSize: _effectiveMaxSize,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 12),
                    child: Center(
                      child: Container(
                        key: const ValueKey(
                          'exploration-bottom-sheet-drag-handle',
                        ),
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.borderLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Destinasi di sekitar',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ViajaChip(
                                  label: '${widget.destinations.length}',
                                  backgroundColor: context.isDarkMode
                                      ? context.brandColor.withValues(alpha: 0.16)
                                      : AppColors.brandBluePastel,
                                  textColor: context.isDarkMode
                                      ? context.brandColor
                                      : AppColors.brandBlueDark,
                                  fontSize: 11,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              key: const ValueKey('bottom-sheet-list-button'),
                            onTap: () {
                              viewModel.setViewMode(ExplorationViewMode.list);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: context.isDarkMode
                                    ? context.brandColor.withValues(alpha: 0.16)
                                    : AppColors.brandBluePastel,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: context.brandColor,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.format_list_bulleted_rounded,
                                    size: 14,
                                    color: context.brandColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Daftar',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: context.brandColor,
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
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: context.pageBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildTabButton(
                                  label: 'Terdekat',
                                  isActive: state.tab == ExplorationTab.nearest,
                                  onTap: () =>
                                      viewModel.setTab(ExplorationTab.nearest),
                                ),
                                _buildTabButton(
                                  label: 'Populer',
                                  isActive: state.tab == ExplorationTab.popular,
                                  onTap: () =>
                                      viewModel.setTab(ExplorationTab.popular),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (state.tab == ExplorationTab.nearest)
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: PopupMenuButton<ExplorationSortBy>(
                                  initialValue: state.sortBy,
                                  onSelected: viewModel.setSortBy,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.pageBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Urutkan: ${_getSortByLabel(state.sortBy)}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: context.textSecondary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 16,
                                          color: context.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: ExplorationSortBy.distance,
                                      child: Text('Jarak'),
                                    ),
                                    const PopupMenuItem(
                                      value: ExplorationSortBy.rating,
                                      child: Text('Rating'),
                                    ),
                                    const PopupMenuItem(
                                      value: ExplorationSortBy.xp,
                                      child: Text('XP'),
                                    ),
                                    const PopupMenuItem(
                                      value: ExplorationSortBy.cheapest,
                                      child: Text('Termurah'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildSubFilterChip(
                              label: 'Favorit',
                              icon: Icons.favorite_rounded,
                              isActive: state.subFilters.contains(
                                ExplorationSubFilter.favorite,
                              ),
                              onTap: () => viewModel.toggleSubFilter(
                                ExplorationSubFilter.favorite,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildSubFilterChip(
                              label: 'Sudah Dikunjungi',
                              icon: Icons.check_circle_rounded,
                              isActive: state.subFilters.contains(
                                ExplorationSubFilter.visited,
                              ),
                              onTap: () => viewModel.toggleSubFilter(
                                ExplorationSubFilter.visited,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildSubFilterChip(
                              label: 'Hidden Gems',
                              icon: Icons.auto_awesome_rounded,
                              isActive: state.subFilters.contains(
                                ExplorationSubFilter.hiddenGems,
                              ),
                              onTap: () => viewModel.toggleSubFilter(
                                ExplorationSubFilter.hiddenGems,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (widget.destinations.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 32,
                    ),
                    child: Center(
                      child: Text(
                        state.subFilters.contains(ExplorationSubFilter.favorite)
                            ? 'Belum ada destinasi favorit'
                            : 'Tidak ada destinasi untuk filter ini',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: context.textMuted,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    AppDimensions.bottomNavbarHeight +
                        ExplorationBottomSheet.sheetCardListBottomBuffer +
                        MediaQuery.viewPaddingOf(context).bottom +
                        16,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final destination = widget.destinations[index];
                      if (state.tab == ExplorationTab.nearest) {
                        return ExplorationSheetCardNear(
                          destination: destination,
                          isFavorite: favorites.contains(destination.id),
                          onTap: () {
                            viewModel.selectDestination(destination);
                            widget.onDestinationSelected?.call(destination);
                          },
                          onFavoriteTap: () {
                            favoritesNotifier.toggle(destination.id);
                          },
                          onShareTap: () =>
                              ExplorationShareText.shareDestination(
                                context,
                                destination,
                              ),
                        );
                      } else {
                        return ExplorationSheetCardPopular(
                          destination: destination,
                          rank: destination.trendingRank ?? 0,
                          isFavorite: favorites.contains(destination.id),
                          onTap: () {
                            viewModel.selectDestination(destination);
                            widget.onDestinationSelected?.call(destination);
                          },
                          onFavoriteTap: () {
                            favoritesNotifier.toggle(destination.id);
                          },
                          onShareTap: () =>
                              ExplorationShareText.shareDestination(
                                context,
                                destination,
                              ),
                        );
                      }
                    }, childCount: widget.destinations.length),
                  ),
                ),
            ],
          ),
              ),
            ],
          ),
        );
  }

  Widget _buildTabButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
             color: Colors.transparent,
             child: InkWell(
               borderRadius: BorderRadius.circular(16),
               onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandBlue : AppColors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.cardWhite : context.textMuted,
          ),
        ),
      ),
             ),
           );
  }

  Widget _buildSubFilterChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
             color: Colors.transparent,
             child: InkWell(
               borderRadius: BorderRadius.circular(16),
               onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive
              ? (context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel)
              : context.pageBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? context.brandColor : context.borderColor,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isActive
                  ? (context.isDarkMode
                      ? context.brandColor
                      : AppColors.brandBlueDark)
                  : context.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? (context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark)
                    : context.textMuted,
              ),
            ),
          ],
        ),
      ),
             ),
           );
  }

  String _getSortByLabel(ExplorationSortBy sortBy) {
    switch (sortBy) {
      case ExplorationSortBy.distance:
        return 'Jarak';
      case ExplorationSortBy.rating:
        return 'Rating';
      case ExplorationSortBy.xp:
        return 'XP';
      case ExplorationSortBy.cheapest:
        return 'Termurah';
    }
  }
}
