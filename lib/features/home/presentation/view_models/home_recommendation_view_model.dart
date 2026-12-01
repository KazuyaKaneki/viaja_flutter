import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/data/repositories/home_recommendation_repository.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/utils/home_destination_pool.dart';

import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

enum HomeRecommendationTab { nearest, popular }

enum HomeRecommendationSort { distance, rating, xp }

enum HomeRecommendationSubFilter { favorite, visited, hiddenGems }

extension HomeRecommendationSortLabel on HomeRecommendationSort {
  String get label {
    switch (this) {
      case HomeRecommendationSort.distance:
        return 'Jarak';
      case HomeRecommendationSort.rating:
        return 'Rating';
      case HomeRecommendationSort.xp:
        return 'XP';
    }
  }
}

class HomeRecommendationState {
  final RegionItem? selectedRegion;
  final HomeRecommendationTab tab;
  final HomeRecommendationSort sortBy;
  final Set<HomeRecommendationSubFilter> subFilters;

  const HomeRecommendationState({
    this.selectedRegion,
    this.tab = HomeRecommendationTab.nearest,
    this.sortBy = HomeRecommendationSort.distance,
    this.subFilters = const {},
  });

  String get regionLabel => selectedRegion?.name ?? 'Semua Wilayah';

  String get selectedRegionId => selectedRegion?.id ?? RegionDropdownItem.allId;

  HomeRecommendationState copyWith({
    RegionItem? selectedRegion,
    bool clearRegion = false,
    HomeRecommendationTab? tab,
    HomeRecommendationSort? sortBy,
    Set<HomeRecommendationSubFilter>? subFilters,
  }) {
    return HomeRecommendationState(
      selectedRegion: clearRegion
          ? null
          : (selectedRegion ?? this.selectedRegion),
      tab: tab ?? this.tab,
      sortBy: sortBy ?? this.sortBy,
      subFilters: subFilters ?? this.subFilters,
    );
  }
}

class HomeRecommendationViewModel extends Notifier<HomeRecommendationState> {
  @override
  HomeRecommendationState build() => const HomeRecommendationState();

  void selectRegion(RegionItem? region) {
    state = region == null
        ? state.copyWith(clearRegion: true)
        : state.copyWith(selectedRegion: region);
  }

  void selectRegionById(String id) {
    if (id == RegionDropdownItem.allId) {
      selectRegion(null);
      return;
    }
    final pool = ref.read(homeSourceDestinationsProvider).values.toList();
    final expRegions = ExplorationRegions.build(pool).map((r) => r.toItem());
    final futureRegions =
        ref.read(homeRecommendationRegionsProvider).value ??
        const <RegionItem>[];
    final region =
        expRegions.where((r) => r.id == id).firstOrNull ??
        futureRegions.where((r) => r.id == id).firstOrNull;
    if (region != null) selectRegion(region);
  }

  void setTab(HomeRecommendationTab tab) => state = state.copyWith(tab: tab);

  void setSortBy(HomeRecommendationSort sortBy) =>
      state = state.copyWith(sortBy: sortBy);

  void toggleSubFilter(HomeRecommendationSubFilter filter) {
    final updated = Set<HomeRecommendationSubFilter>.from(state.subFilters);
    if (!updated.remove(filter)) updated.add(filter);
    state = state.copyWith(subFilters: Set.unmodifiable(updated));
  }

  void toggleFavorite(String destinationId) {
    ref.read(explorationFavoritesProvider.notifier).toggle(destinationId);
  }
}

/// Place searched for on Beranda; leaves the other pages untouched.
final homeSearchedPlaceProvider =
    NotifierProvider<SearchedPlaceNotifier, GeoPlace?>(
      SearchedPlaceNotifier.new,
    );

/// Every destination Eksplorasi knows (catalog and server-only ones), by id;
/// within [searchedPlaceRadiusKm] of the searched place when one is set.
final homeSourceDestinationsProvider =
    Provider<Map<String, ExplorationDestination>>((ref) {
      final place = ref.watch(homeSearchedPlaceProvider);
      final destinations = homeDestinationPool(
        ref.watch(explorationRepositoryProvider).getAllDestinations(),
      );
      return {
        for (final d in destinations)
          if (place == null || isNearPlace(place, d.latitude, d.longitude))
            d.id: d,
      };
    });

DestinationItem _itemFromExploration(ExplorationDestination d) {
  final category = switch (d.category) {
    ExplorationCategory.wisataBudaya => 'Budaya',
    ExplorationCategory.bahari => 'Bahari',
    _ => 'Alam',
  };
  return DestinationItem(
    id: d.id,
    title: d.name,
    location: d.regionLabel ?? d.address,
    rating: d.rating,
    xpReward: d.xpReward,
    imagePath: d.assetPath ?? '',
    category: category,
  );
}

final homeRecommendationViewModelProvider =
    NotifierProvider<HomeRecommendationViewModel, HomeRecommendationState>(
      HomeRecommendationViewModel.new,
    );

final homeRecommendationRegionsProvider = FutureProvider<List<RegionItem>>((
  ref,
) async {
  final pool = homeDestinationPool(
    ref.watch(explorationRepositoryProvider).getAllDestinations(),
  );
  return ExplorationRegions.build(pool).map((r) => r.toItem()).toList();
});

final homeRecommendationRegionOptionsProvider =
    Provider.family<List<RegionDropdownItem>, int>((ref, allRegionCount) {
      final pool = homeDestinationPool(
        ref.watch(explorationRepositoryProvider).getAllDestinations(),
      );
      final expRegions = ExplorationRegions.build(pool);
      final totalCount = pool.isNotEmpty ? pool.length : allRegionCount;

      return List.unmodifiable([
        RegionDropdownItem.all(count: totalCount),
        for (final region in expRegions)
          RegionDropdownItem(
            id: region.id,
            name: region.name,
            subtitle: region.province,
            count: region.destinationCount,
          ),
      ]);
    });

final homeVisitedDestinationNamesProvider = Provider<Set<String>>((ref) {
  return ref.watch(
    profileViewModelProvider.select(
      (s) => {for (final d in s.destinations) d.name.toLowerCase()},
    ),
  );
});

@immutable
class HomeRecommendationQuery {
  final List<DestinationItem> items;

  const HomeRecommendationQuery(this.items);

  List<String> get _ids => [for (final item in items) item.id];

  @override
  bool operator ==(Object other) =>
      other is HomeRecommendationQuery && listEquals(other._ids, _ids);

  @override
  int get hashCode => Object.hashAll(_ids);
}

final homeRecommendationResultsProvider =
    Provider.family<List<DestinationItem>, HomeRecommendationQuery>((
      ref,
      query,
    ) {
      final filters = ref.watch(homeRecommendationViewModelProvider);
      final repository = ref.watch(homeRecommendationRepositoryProvider);
      final favorites = ref.watch(explorationFavoritesProvider);
      final visitedNames = ref.watch(homeVisitedDestinationNamesProvider);

      final place = ref.watch(homeSearchedPlaceProvider);
      final region = filters.selectedRegion;
      final source = ref.watch(homeSourceDestinationsProvider);
      final regionIdMap = ExplorationRegions.regionIdMap(
        source.values.toList(),
      );
      final isCatalog = DestinationCatalog.byId;
      bool isHiddenGem(DestinationItem item) => isCatalog(item.id) != null
          ? repository.isHiddenGem(item)
          : source[item.id]?.isHiddenGem ?? false;
      int reviewCount(String id) => isCatalog(id) != null
          ? repository.reviewCountOf(id)
          : source[id]?.reviewCount ?? 0;
      double km(String id) {
        final d = source[id];
        if (d == null) {
          return place != null ? double.infinity : repository.distanceKmOf(id);
        }
        if (place != null) return kmFromPlace(place, d.latitude, d.longitude);
        return HaversineDistanceCalculator.calculateDistanceMeters(
              repository.origin.latitude,
              repository.origin.longitude,
              d.latitude,
              d.longitude,
            ) /
            1000;
      }

      bool inRegion(ExplorationDestination d) =>
          place != null ||
          region == null ||
          regionIdMap[d.id] == region.id ||
          repository.isInRegion(d.regionLabel ?? d.address, region.id);

      // With sample data the fixed catalog list passed in is the base and
      // server-only destinations join it; otherwise only Eksplorasi's list.
      final base = place == null && SampleData.enabled
          ? (region == null
                ? query.items.map(repository.withServerRating).toList()
                : repository.destinationsInRegion(region))
          : <DestinationItem>[];
      final existingIds = {for (final item in base) item.id};
      final pool = [
        ...base,
        for (final d in source.values)
          if (!existingIds.contains(d.id) &&
              ((place != null || !SampleData.enabled) ||
                  region != null ||
                  DestinationCatalog.byId(d.id) == null))
            if (inRegion(d)) _itemFromExploration(d),
      ];

      final filtered = pool.where((item) {
        final subFilters = filters.subFilters;
        if (subFilters.contains(HomeRecommendationSubFilter.favorite) &&
            !favorites.contains(item.id)) {
          return false;
        }
        if (subFilters.contains(HomeRecommendationSubFilter.visited) &&
            !visitedNames.contains(item.title.toLowerCase())) {
          return false;
        }
        if (subFilters.contains(HomeRecommendationSubFilter.hiddenGems) &&
            !isHiddenGem(item)) {
          return false;
        }
        return true;
      }).toList();

      if (filters.tab == HomeRecommendationTab.popular) {
        filtered.sort((a, b) {
          final byReviews = reviewCount(b.id).compareTo(reviewCount(a.id));
          return byReviews != 0 ? byReviews : b.rating.compareTo(a.rating);
        });
        return List.unmodifiable(filtered);
      }

      switch (filters.sortBy) {
        case HomeRecommendationSort.distance:
          filtered.sort((a, b) => km(a.id).compareTo(km(b.id)));
        case HomeRecommendationSort.rating:
          filtered.sort((a, b) => b.rating.compareTo(a.rating));
        case HomeRecommendationSort.xp:
          filtered.sort((a, b) => b.xpReward.compareTo(a.xpReward));
      }
      return List.unmodifiable(filtered);
    });

final homeRecommendationCardsProvider =
    Provider.family<List<HomeRecommendationCard>, HomeRecommendationQuery>((
      ref,
      query,
    ) {
      final results = ref.watch(homeRecommendationResultsProvider(query));
      final isPopular = ref.watch(
        homeRecommendationViewModelProvider.select(
          (s) => s.tab == HomeRecommendationTab.popular,
        ),
      );
      final repository = ref.watch(homeRecommendationRepositoryProvider);
      final visitedNames = ref.watch(homeVisitedDestinationNamesProvider);
      final now = ref.watch(homeClockProvider)();
      final source = ref.watch(homeSourceDestinationsProvider);

      return List.unmodifiable([
        for (var index = 0; index < results.length; index++)
          HomeRecommendationCard(
            item: results[index],
            isOpen:
                repository.isOpenAt(results[index].id, now) ??
                source[results[index].id]?.isOpen,
            isHiddenGem: DestinationCatalog.byId(results[index].id) != null
                ? repository.isHiddenGem(results[index])
                : source[results[index].id]?.isHiddenGem ?? false,
            isVisited: visitedNames.contains(
              results[index].title.toLowerCase(),
            ),
            trendingRank: isPopular ? index + 1 : null,
          ),
      ]);
    });
