import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

class ExplorationHeaderWidget extends ConsumerStatefulWidget {
  final VoidCallback? onFilterTap;
  final ValueChanged<RegionItem>? onRegionSelected;
  final RegionDropdownController? regionDropdownController;

  /// Opens the free place search (e.g. "Tembalang").
  final VoidCallback? onSearchPlaceTap;

  /// Leaves the searched place and returns to the region before it.
  final VoidCallback? onClearSearchedPlace;

  /// Called when a place is picked from the unified region/place search panel.
  final ValueChanged<GeoPlace>? onPlaceSelected;
  final LatLng? searchNear;
  final List<LocalSearchHit> Function(String query)? localSearch;
  final ValueChanged<LocalSearchHit>? onLocalSelected;

  const ExplorationHeaderWidget({
    super.key,
    this.onFilterTap,
    this.onRegionSelected,
    this.regionDropdownController,
    this.onSearchPlaceTap,
    this.onClearSearchedPlace,
    this.onPlaceSelected,
    this.searchNear,
    this.localSearch,
    this.onLocalSelected,
  });

  @override
  ConsumerState<ExplorationHeaderWidget> createState() =>
      _ExplorationHeaderWidgetState();
}

class _ExplorationHeaderWidgetState
    extends ConsumerState<ExplorationHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    final explorationState = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final topInset = MediaQuery.of(context).padding.top;

    final hasActiveFilters = explorationState.filters.activeFilterCount > 0;
    final selectedCategoryNames =
        explorationState.filters.selectedCategoryNames;
    final selectedRegion = ref.watch(explorationSelectedRegionProvider);

    final isWideHeader = ResponsiveLayout.isTabletOrDesktop(context);

    final regionSelector = RegionDropdownSelector(
      triggerKey: const ValueKey('exploration-header-wilayah'),
      keyPrefix: 'exploration-region',
      placeActionKeyPrefix: 'exploration',
      controller: widget.regionDropdownController,
      showTriggerBorder: false,
      items: ref.watch(explorationRegionOptionsProvider),
      selectedId: selectedRegion.id,
      selectedLabel: selectedRegion.name,
      hasSearchedPlace: ref.watch(explorationSearchedPlaceProvider) != null,
      onClearSearchedPlace: widget.onClearSearchedPlace,
      onPlaceSelected: widget.onPlaceSelected,
      searchNear: widget.searchNear,
      localSearch: widget.localSearch,
      onLocalSelected: widget.onLocalSelected,
      onSelected: (item) {
        final region = ref
            .read(explorationPickedRegionProvider.notifier)
            .selectById(item.id);
        if (region != null) widget.onRegionSelected?.call(region);
      },
    );

    final searchField = _HeaderSearchField(
      query: explorationState.searchQuery,
      onTap: () => openSearchEntry(context),
      onClear: () => viewModel.setSearchQuery(''),
    );

    final filterButton = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        key: const ValueKey('exploration-header-filter'),
        onTap: widget.onFilterTap ?? () => showExplorationFilter(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.cardBg
                    : AppColors.brandBluePastel,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 20,
                color: context.brandColor,
              ),
            ),
            if (hasActiveFilters)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmber,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.cardBg,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : AppColors.brandBlue,
        border: isDark
            ? Border(bottom: BorderSide(color: context.borderColor))
            : null,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(isWideHeader ? 18 : 28),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.brandBlue).withValues(
              alpha: isDark ? 0.28 : 0.15,
            ),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        topInset + 10,
        20,
        isWideHeader ? 12 : 16,
      ),
      child: ResponsiveCenter(
        maxWidth: 1200,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWideHeader)
              Row(
                children: [
                  Text(
                    'Eksplorasi',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: regionSelector,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: searchField),
                  const SizedBox(width: 10),
                  filterButton,
                ],
              )
            else ...[
              Text(
                'Eksplorasi',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              regionSelector,
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: searchField),
                  const SizedBox(width: 10),
                  filterButton,
                ],
              ),
            ],
            if (selectedCategoryNames.isNotEmpty) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final name in selectedCategoryNames)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: CategoryChip(
                          label: name,
                          compact: true,
                          onRemove: () =>
                              viewModel.removeCategoryNameFilter(name),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeaderSearchField extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _HeaderSearchField({
    required this.query,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.isNotEmpty;
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('exploration-header-search'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          padding: const EdgeInsets.only(left: 12, right: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: context.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasQuery ? query : 'Cari destinasi, waypoint, atau event...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: hasQuery ? FontWeight.w600 : FontWeight.w400,
                    color: hasQuery ? context.textPrimary : context.textMuted,
                  ),
                ),
              ),
              if (hasQuery)
                IconButton(
                  key: const ValueKey('exploration-header-search-clear'),
                  onPressed: onClear,
                  tooltip: 'Hapus pencarian',
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: context.textMuted,
                  ),
                )
              else
                const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
