import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/core/widgets/region_place_actions.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/home/data/repositories/home_recommendation_repository.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendation_card_widget.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

class HomeRecommendationsWidget extends ConsumerWidget {
  final String title;
  final List<DestinationItem> items;

  const HomeRecommendationsWidget({
    super.key,
    this.title = 'Rekomendasi Wisata',
    required this.items,
  });

  static List<DestinationItem> catalogItems(List<String> ids) {
    return [
      for (final id in ids)
        HomeRecommendationRepository.itemFromCatalog(
          DestinationCatalog.require(id),
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(homeRecommendationViewModelProvider);
    final viewModel = ref.read(homeRecommendationViewModelProvider.notifier);
    final cards = ref.watch(
      homeRecommendationCardsProvider(HomeRecommendationQuery(items)),
    );
    final favorites = ref.watch(explorationFavoritesProvider);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => openExplorationResults(
                    context,
                    ref,
                    query: '',
                    tab: ExplorationTab.nearest,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Lihat Semua →',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: _buildRegionSelector(context, ref, filters, viewModel),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.slateDivider,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTabButton(
                        key: const ValueKey('home-reco-tab-nearest'),
                        label: 'Terdekat',
                        isActive: filters.tab == HomeRecommendationTab.nearest,
                        onTap: () =>
                            viewModel.setTab(HomeRecommendationTab.nearest),
                      ),
                      _buildTabButton(
                        key: const ValueKey('home-reco-tab-popular'),
                        label: 'Populer',
                        isActive: filters.tab == HomeRecommendationTab.popular,
                        onTap: () =>
                            viewModel.setTab(HomeRecommendationTab.popular),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (filters.tab == HomeRecommendationTab.nearest)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: PopupMenuButton<HomeRecommendationSort>(
                        key: const ValueKey('home-reco-sort'),
                        initialValue: filters.sortBy,
                        onSelected: viewModel.setSortBy,
                        itemBuilder: (context) => [
                          for (final sort in HomeRecommendationSort.values)
                            PopupMenuItem(value: sort, child: Text(sort.label)),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.slateDivider,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'Urutan: ${filters.sortBy.label}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slateTextMedium,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: AppColors.slateTextMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                _buildSubFilterChip(
                  key: const ValueKey('home-reco-chip-favorite'),
                  label: 'Favorit',
                  icon: Icons.favorite_rounded,
                  isActive: filters.subFilters.contains(
                    HomeRecommendationSubFilter.favorite,
                  ),
                  onTap: () => viewModel.toggleSubFilter(
                    HomeRecommendationSubFilter.favorite,
                  ),
                ),
                const SizedBox(width: 8),
                _buildSubFilterChip(
                  key: const ValueKey('home-reco-chip-visited'),
                  label: 'Sudah Dikunjungi',
                  icon: Icons.check_circle_rounded,
                  isActive: filters.subFilters.contains(
                    HomeRecommendationSubFilter.visited,
                  ),
                  onTap: () => viewModel.toggleSubFilter(
                    HomeRecommendationSubFilter.visited,
                  ),
                ),
                const SizedBox(width: 8),
                _buildSubFilterChip(
                  key: const ValueKey('home-reco-chip-hidden-gems'),
                  label: 'Hidden Gems',
                  icon: Icons.auto_awesome_rounded,
                  isActive: filters.subFilters.contains(
                    HomeRecommendationSubFilter.hiddenGems,
                  ),
                  onTap: () => viewModel.toggleSubFilter(
                    HomeRecommendationSubFilter.hiddenGems,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (cards.isEmpty)
            _buildEmptyState(ref.watch(homeSearchedPlaceProvider) != null)
          else
            SizedBox(
              height: HomeRecommendationCardWidget.height,
              child: ListView.separated(
                key: const ValueKey('home-reco-list'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                itemCount: cards.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return HomeRecommendationCardWidget(
                    card: card,
                    isFavorite: favorites.contains(card.id),
                    onFavoriteTap: () => viewModel.toggleFavorite(card.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            DestinationDetailView(destinationId: card.id),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRegionSelector(
    BuildContext context,
    WidgetRef ref,
    HomeRecommendationState filters,
    HomeRecommendationViewModel viewModel,
  ) {
    final place = ref.watch(homeSearchedPlaceProvider);
    return RegionDropdownSelector(
      triggerKey: const ValueKey('home-reco-wilayah'),
      keyPrefix: 'home-region',
      items: ref.watch(homeRecommendationRegionOptionsProvider(items.length)),
      selectedId: place == null
          ? filters.selectedRegionId
          : searchedPlaceRegionId,
      selectedLabel: place?.fullName ?? filters.regionLabel,
      trailing: RegionPlaceActions(
        keyPrefix: 'home',
        hasPlace: place != null,
        onSearchTap: () => showPlaceSearchSheet(
          context,
          near: ref.read(userLocationProvider).effectiveFix.latLng,
          onPlaceSelected: (picked) =>
              ref.read(homeSearchedPlaceProvider.notifier).select(picked),
        ),
        onClear: () => ref.read(homeSearchedPlaceProvider.notifier).clear(),
      ),
      onSelected: (item) {
        ref.read(homeSearchedPlaceProvider.notifier).clear();
        viewModel.selectRegionById(item.id);
      },
    );
  }

  Widget _buildTabButton({
    required Key key,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isActive ? AppColors.brandBlue : AppColors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.cardWhite : AppColors.slateTextMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubFilterChip({
    required Key key,
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isActive ? AppColors.brandBluePastel : AppColors.cardWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? AppColors.brandBlue : AppColors.slateBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isActive
                    ? AppColors.brandBlueDark
                    : AppColors.slateTextMuted,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? AppColors.brandBlueDark
                      : AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool nearPlace) {
    return Container(
      key: const ValueKey('home-reco-empty'),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.travel_explore_rounded,
            size: 28,
            color: AppColors.slateTextLight,
          ),
          const SizedBox(height: 6),
          Text(
            nearPlace
                ? 'Belum ada destinasi di sekitar sini'
                : 'Belum ada destinasi yang cocok',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            nearPlace
                ? 'Coba cari tempat lain atau matikan beberapa filter.'
                : 'Coba ganti wilayah atau matikan beberapa filter.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
