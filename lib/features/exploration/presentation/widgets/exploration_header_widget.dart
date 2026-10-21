import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationHeaderWidget extends ConsumerStatefulWidget {
  final VoidCallback? onFilterTap;
  final ValueChanged<RegionItem>? onRegionSelected;
  final RegionDropdownController? regionDropdownController;

  const ExplorationHeaderWidget({
    super.key,
    this.onFilterTap,
    this.onRegionSelected,
    this.regionDropdownController,
  });

  @override
  ConsumerState<ExplorationHeaderWidget> createState() =>
      _ExplorationHeaderWidgetState();
}

class _ExplorationHeaderWidgetState
    extends ConsumerState<ExplorationHeaderWidget> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDefaultFilterModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (context) => const ExplorationFilterModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProgress = ref.watch(userProgressProvider);
    final explorationState = ref.watch(explorationViewModelProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final topInset = MediaQuery.of(context).padding.top;

    final xpFormatted =
        '${(userProgress.currentXp / 1000).toStringAsFixed(1).replaceAll('.', ',')}k XP';
    final hasActiveFilters = explorationState.filters.activeFilterCount > 0;
    final selectedCategories = explorationState.filters.selectedCategories;
    final selectedRegion = ref.watch(explorationSelectedRegionProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            items: ref.watch(
              explorationRegionOptionsProvider(
                explorationState.destinations.length,
              ),
            ),
            selectedId: selectedRegion.id,
            selectedLabel: selectedRegion.name,
            onSelected: (item) {
              final region = ref
                  .read(explorationSelectedRegionProvider.notifier)
                  .selectById(item.id);
              if (region != null) widget.onRegionSelected?.call(region);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowLight,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: viewModel.setSearchQuery,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.slateTextDark,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari destinasi, waypoint, atau event...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.slateTextMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.slateTextMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                key: const ValueKey('exploration-header-filter'),
                onTap: widget.onFilterTap ??
                    () => _openDefaultFilterModal(context),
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
                    child: GestureDetector(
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
