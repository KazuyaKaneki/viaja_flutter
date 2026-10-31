import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationHeaderWidget extends ConsumerStatefulWidget {
  final VoidCallback? onFilterTap;
  final ValueChanged<RegionItem>? onRegionSelected;
  final RegionDropdownController? regionDropdownController;

  /// Opens the free place search (e.g. "Tembalang").
  final VoidCallback? onSearchPlaceTap;

  /// Leaves the searched place and returns to the region before it.
  final VoidCallback? onClearSearchedPlace;

  const ExplorationHeaderWidget({
    super.key,
    this.onFilterTap,
    this.onRegionSelected,
    this.regionDropdownController,
    this.onSearchPlaceTap,
    this.onClearSearchedPlace,
  });

  @override
  ConsumerState<ExplorationHeaderWidget> createState() =>
      _ExplorationHeaderWidgetState();
}

class _ExplorationHeaderWidgetState
    extends ConsumerState<ExplorationHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    final userProgress = ref.watch(userProgressProvider);
    final explorationState = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final topInset = MediaQuery.of(context).padding.top;

    final xpFormatted = userProgress.compactTotalXp;
    final hasActiveFilters = explorationState.filters.activeFilterCount > 0;
    final selectedCategories = explorationState.filters.selectedCategories;
    final selectedRegion = ref.watch(explorationSelectedRegionProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, topInset + 10, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Eksplorasi',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                    letterSpacing: -0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: AppColors.rewardAmber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      xpFormatted,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RegionDropdownSelector(
            triggerKey: const ValueKey('exploration-header-wilayah'),
            keyPrefix: 'exploration-region',
            controller: widget.regionDropdownController,
            showTriggerBorder: false,
            items: ref.watch(explorationRegionOptionsProvider),
            selectedId: selectedRegion.id,
            selectedLabel: selectedRegion.name,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ref.watch(explorationSearchedPlaceProvider) != null)
                  _PlaceActionButton(
                    key: const ValueKey('exploration-searched-place-clear'),
                    icon: Icons.my_location_rounded,
                    tooltip: 'Kembali ke wilayah semula',
                    onTap: widget.onClearSearchedPlace,
                  ),
                _PlaceActionButton(
                  key: const ValueKey('exploration-search-place'),
                  icon: Icons.travel_explore_rounded,
                  tooltip: 'Cari tempat lain',
                  onTap: widget.onSearchPlaceTap,
                ),
              ],
            ),
            onSelected: (item) {
              final region = ref
                  .read(explorationPickedRegionProvider.notifier)
                  .selectById(item.id);
              if (region != null) widget.onRegionSelected?.call(region);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeaderSearchField(
                  query: explorationState.searchQuery,
                  onTap: () => openSearchEntry(context),
                  onClear: () => viewModel.setSearchQuery(''),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  key: const ValueKey('exploration-header-filter'),
                onTap:
                    widget.onFilterTap ?? () => showExplorationFilter(context),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: AppColors.brandBlue,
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
                              color: AppColors.cardWhite,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                ),
              ),
            ],
          ),
          if (selectedCategories.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: selectedCategories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Material(
                             color: Colors.transparent,
                             child: InkWell(
                               borderRadius: BorderRadius.circular(16),
                               onTap: () => viewModel.removeCategoryFilter(category),
                      child: ViajaChip(
                        label: '${category.label}  ✕',
                        backgroundColor: AppColors.cardWhite,
                        textColor: AppColors.brandBlue,
                        fontSize: 11,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                             ),
                           ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _PlaceActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      icon: Icon(icon, size: 20, color: AppColors.brandBlue),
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
      color: AppColors.cardWhite,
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
              const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.slateTextMuted,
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
                    color: hasQuery
                        ? AppColors.slateTextDark
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
              if (hasQuery)
                IconButton(
                  key: const ValueKey('exploration-header-search-clear'),
                  onPressed: onClear,
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.slateTextMuted,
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
