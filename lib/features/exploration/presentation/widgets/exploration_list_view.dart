import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_empty_filter_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_gps_disabled_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_other_region_results.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';

class ExplorationListView extends ConsumerWidget {
  final double headerHeight;
  final ValueChanged<ExplorationDestination> onDestinationSelected;

  const ExplorationListView({
    super.key,
    required this.headerHeight,
    required this.onDestinationSelected,
  });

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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.brandBlue : AppColors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isActive ? AppColors.cardWhite : AppColors.slateTextMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortDropdown(
    BuildContext context,
    ExplorationSortBy currentSort,
    ValueChanged<ExplorationSortBy> onChanged,
  ) {
    return PopupMenuButton<ExplorationSortBy>(
      initialValue: currentSort,
      onSelected: onChanged,
      color: context.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.borderColor),
      ),
      elevation: 4,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ExplorationSortBy.distance,
          child: Text(
            'Jarak',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: currentSort == ExplorationSortBy.distance
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: currentSort == ExplorationSortBy.distance
                  ? context.brandColor
                  : context.textPrimary,
            ),
          ),
        ),
        PopupMenuItem(
          value: ExplorationSortBy.rating,
          child: Text(
            'Rating',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: currentSort == ExplorationSortBy.rating
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: currentSort == ExplorationSortBy.rating
                  ? context.brandColor
                  : context.textPrimary,
            ),
          ),
        ),
        PopupMenuItem(
          value: ExplorationSortBy.xp,
          child: Text(
            'XP',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: currentSort == ExplorationSortBy.xp
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: currentSort == ExplorationSortBy.xp
                  ? context.brandColor
                  : context.textPrimary,
            ),
          ),
        ),
        PopupMenuItem(
          value: ExplorationSortBy.cheapest,
          child: Text(
            'Termurah',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: currentSort == ExplorationSortBy.cheapest
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: currentSort == ExplorationSortBy.cheapest
                  ? context.brandColor
                  : context.textPrimary,
            ),
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                currentSort.label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: context.textMuted,
            ),
          ],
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
    return Builder(
      builder: (context) => Material(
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
                  : context.cardBg,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(explorationViewModelProvider);
    final syncState = ref.watch(destinationDirectorySyncProvider);
    final viewModel = ref.read(explorationViewModelProvider.notifier);
    final favorites = ref.watch(explorationFavoritesProvider);
    final destinations = state.destinations;
    final query = state.searchQuery;
    final otherRegion = query.isEmpty
        ? const <Destination>[]
        : ref.watch(explorationOtherRegionResultsProvider(query));

    return Container(
      color: context.pageBg,
      child: Stack(
        children: [
          Positioned.fill(
            top: headerHeight,
            child: ResponsiveCenter(
              maxWidth: 1200,
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(destinationDirectoryProvider.notifier).refresh(),
                child: Builder(
                  builder: (context) {
                    final columns = ResponsiveLayout.gridColumns(
                      context,
                      mobile: 1,
                      tablet: 2,
                      desktop: 3,
                    );
                    final showDestinationGrid =
                        (state.isGpsEnabled || query.isNotEmpty) &&
                        destinations.isNotEmpty;
                    final rowCount = showDestinationGrid
                        ? (destinations.length / columns).ceil()
                        : 0;
                    final headerItems = <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      query.isEmpty
                                          ? 'Destinasi di sekitar'
                                          : 'Hasil "$query"',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: context.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ViajaChip(
                                    label:
                                        '${destinations.length + otherRegion.length}',
                                    backgroundColor: context.isDarkMode
                                        ? context.brandColor.withValues(
                                            alpha: 0.16,
                                          )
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
                                key: const ValueKey('list-view-map-button'),
                                onTap: () => viewModel.setViewMode(
                                  ExplorationViewMode.map,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.isDarkMode
                                        ? context.brandColor.withValues(
                                            alpha: 0.16,
                                          )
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
                                        Icons.map_outlined,
                                        size: 14,
                                        color: context.brandColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Peta',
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
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: context.cardBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: context.borderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildTabButton(
                                    label: 'Terdekat',
                                    isActive:
                                        state.tab == ExplorationTab.nearest,
                                    onTap: () => viewModel.setTab(
                                      ExplorationTab.nearest,
                                    ),
                                  ),
                                  _buildTabButton(
                                    label: 'Populer',
                                    isActive:
                                        state.tab == ExplorationTab.popular,
                                    onTap: () => viewModel.setTab(
                                      ExplorationTab.popular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (state.tab == ExplorationTab.nearest)
                              Flexible(
                                child: _buildSortDropdown(
                                  context,
                                  state.sortBy,
                                  viewModel.setSortBy,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      const SizedBox(height: 16),
                      // A text search needs no GPS: it shows its results anyway.
                      if (!state.isGpsEnabled && query.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: ExplorationGpsDisabledCard(
                            showBottomPill: false,
                            totalDestinationsCount: destinations.length,
                            onEnableGpsTap: viewModel.enableGps,
                            onSettingsTap: () {
                              final access = ref
                                  .read(userLocationProvider)
                                  .access;
                              ref
                                  .read(locationServiceProvider)
                                  .openSettings(access);
                            },
                            onRecommendationTap: () =>
                                viewModel.selectRecommendation(),
                          ),
                        )
                      else if (destinations.isEmpty)
                        if (otherRegion.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                            child: Text(
                              'Tidak ada hasil di sekitar wilayah ini.',
                              key: const ValueKey(
                                'exploration-search-no-nearby',
                              ),
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                          )
                        else if (state.subFilters.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 48,
                            ),
                            child: Center(
                              child: Text(
                                state.subFilters.contains(
                                      ExplorationSubFilter.favorite,
                                    )
                                    ? 'Belum ada destinasi favorit'
                                    : 'Tidak ada destinasi untuk filter ini',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                            ),
                          )
                        else if (destinations.isEmpty &&
                            query.isEmpty &&
                            state.filters.isDefault &&
                            state.subFilters.isEmpty &&
                            syncState.isLoading)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 48,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const ViajaLottie(
                                    asset: ViajaLottieAssets.loadingPaperplane,
                                    width: 96,
                                    height: 96,
                                    fallback: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.brandBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Memuat destinasi...',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.slateTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (destinations.isEmpty &&
                            query.isEmpty &&
                            state.filters.isDefault &&
                            state.subFilters.isEmpty &&
                            syncState.hasError)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 40,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.cloud_off_rounded,
                                    size: 36,
                                    color: AppColors.slateTextMuted,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Gagal memuat destinasi',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Periksa koneksi internetmu lalu coba lagi.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: context.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: () => ref
                                        .read(
                                          destinationDirectoryProvider.notifier,
                                        )
                                        .refresh(),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Coba lagi'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: ExplorationEmptyFilterCard(
                              currentRadiusKm: state.filters.maxRadiusKm,
                              onResetTap: viewModel.resetFilters,
                              searchQuery: query,
                              onClearSearchTap: () =>
                                  viewModel.setSearchQuery(''),
                              onExpandRadiusTap: viewModel.expandRadius,
                              recommendationName: viewModel
                                  .recommendedDestination()
                                  ?.name,
                              onRecommendationTap: () =>
                                  viewModel.selectRecommendation(),
                            ),
                          )
                      else
                        const SizedBox.shrink(),
                    ];
                    final otherRegionItem = otherRegion.isNotEmpty ? 1 : 0;
                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 16, 0, 96),
                      itemCount:
                          headerItems.length + rowCount + otherRegionItem,
                      itemBuilder: (context, index) {
                        if (index < headerItems.length) {
                          return headerItems[index];
                        }
                        final rowIndex = index - headerItems.length;
                        if (rowIndex < rowCount) {
                          return _buildDestinationRow(
                            context,
                            ref: ref,
                            destinations: destinations,
                            columns: columns,
                            rowIndex: rowIndex,
                            showPopularRank:
                                state.tab == ExplorationTab.popular,
                            favorites: favorites,
                          );
                        }
                        return ExplorationOtherRegionResults(
                          destinations: otherRegion,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  key: const ValueKey('list-view-floating-map-button'),
                  onTap: () => viewModel.setViewMode(ExplorationViewMode.map),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowMedium,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.map_rounded,
                          size: 16,
                          color: AppColors.cardWhite,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Lihat di Peta',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationRow(
    BuildContext context, {
    required WidgetRef ref,
    required List<ExplorationDestination> destinations,
    required int columns,
    required int rowIndex,
    required bool showPopularRank,
    required Set<String> favorites,
  }) {
    final start = rowIndex * columns;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var col = 0; col < columns; col++)
          Expanded(
            child: (start + col < destinations.length)
                ? _buildDestinationCard(
                    context,
                    ref: ref,
                    destination: destinations[start + col],
                    rank: showPopularRank
                        ? destinations[start + col].trendingRank
                        : null,
                    favorites: favorites,
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _buildDestinationCard(
    BuildContext context, {
    required WidgetRef ref,
    required ExplorationDestination destination,
    required int? rank,
    required Set<String> favorites,
  }) {
    return ExplorationListCard(
      destination: destination,
      rank: rank,
      isFavorite: favorites.contains(destination.id),
      onFavoriteToggle: () {
        ref.read(explorationFavoritesProvider.notifier).toggle(destination.id);
      },
      onShareTap: () =>
          ExplorationShareText.shareDestination(context, destination),
      onDetailTap: () => onDestinationSelected(destination),
    );
  }
}
