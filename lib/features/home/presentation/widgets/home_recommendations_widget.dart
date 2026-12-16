import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(homeRecommendationViewModelProvider);
    final viewModel = ref.read(homeRecommendationViewModelProvider.notifier);
    final cards = ref.watch(
      homeRecommendationCardsProvider(HomeRecommendationQuery(items)),
    );
    final favorites = ref.watch(explorationFavoritesProvider);
    final hPadding = ResponsiveLayout.horizontalPadding(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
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
                      color: context.textPrimary,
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
                        color: context.brandColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: _buildRegionSelector(context, ref, filters, viewModel),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: context.dividerColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTabButton(
                        context,
                        key: const ValueKey('home-reco-tab-nearest'),
                        label: 'Terdekat',
                        isActive: filters.tab == HomeRecommendationTab.nearest,
                        onTap: () =>
                            viewModel.setTab(HomeRecommendationTab.nearest),
                      ),
                      _buildTabButton(
                        context,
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
                            color: context.dividerColor,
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
                                    color: context.textSecondary,
                                  ),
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
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: Row(
              children: [
                _buildSubFilterChip(
                  context,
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
                  context,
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
                  context,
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
            _buildEmptyState(
              context,
              ref.watch(homeSearchedPlaceProvider) != null,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoPane =
                    constraints.maxWidth >= ResponsiveLayout.twoPaneBreakpoint;
                if (!isTwoPane) {
                  return SizedBox(
                    height: HomeRecommendationCardWidget.height,
                    child: ListView.separated(
                      key: const ValueKey('home-reco-list'),
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: hPadding),
                      itemCount: cards.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) => _buildCard(
                        context,
                        viewModel,
                        favorites,
                        cards[index],
                      ),
                    ),
                  );
                }

                final columns = constraints.maxWidth >= 1180 ? 4 : 3;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPadding),
                  child: GridView.builder(
                    key: const ValueKey('home-reco-grid'),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cards.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio:
                          HomeRecommendationCardWidget.width /
                          HomeRecommendationCardWidget.height,
                    ),
                    itemBuilder: (context, index) => _buildCard(
                      context,
                      viewModel,
                      favorites,
                      cards[index],
                      expanded: true,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    HomeRecommendationViewModel viewModel,
    Set<String> favorites,
    HomeRecommendationCard card, {
    bool expanded = false,
  }) {
    return HomeRecommendationCardWidget(
      card: card,
      isFavorite: favorites.contains(card.id),
      widthOverride: expanded ? double.infinity : null,
      heightOverride: expanded ? double.infinity : null,
      onFavoriteTap: () => viewModel.toggleFavorite(card.id),
      onTap: () => AppNav.push(
        context,
        AppRoutes.destination(card.id),
        builder: (_) => DestinationDetailView(destinationId: card.id),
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
      placeActionKeyPrefix: 'home',
      items: ref.watch(homeRecommendationRegionOptionsProvider(items.length)),
      selectedId: place == null
          ? filters.selectedRegionId
          : searchedPlaceRegionId,
      selectedLabel: place?.fullName ?? filters.regionLabel,
      hasSearchedPlace: place != null,
      searchNear: ref.read(userLocationProvider).effectiveFix.latLng,
      onPlaceSelected: (picked) =>
          ref.read(homeSearchedPlaceProvider.notifier).select(picked),
      onClearSearchedPlace: () =>
          ref.read(homeSearchedPlaceProvider.notifier).clear(),
      onSelected: (item) {
        ref.read(homeSearchedPlaceProvider.notifier).clear();
        viewModel.selectRegionById(item.id);
      },
    );
  }

  Widget _buildTabButton(
    BuildContext context, {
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
              color: isActive ? AppColors.cardWhite : context.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubFilterChip(
    BuildContext context, {
    required Key key,
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isActive
          ? (context.isDarkMode
                ? context.brandColor.withValues(alpha: 0.18)
                : AppColors.brandBluePastel)
          : context.cardBg,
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
              color: isActive ? context.brandColor : context.borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isActive ? context.brandColor : context.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isActive ? context.brandColor : context.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool nearPlace) {
    return Container(
      key: const ValueKey('home-reco-empty'),
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: ResponsiveLayout.horizontalPadding(context),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.travel_explore_rounded,
            size: 28,
            color: context.textMuted,
          ),
          const SizedBox(height: 6),
          Text(
            nearPlace
                ? 'Belum ada destinasi di sekitar sini'
                : 'Belum ada destinasi yang cocok',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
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
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
