import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/data/repositories/home_recommendation_repository.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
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
    final regions =
        ref.read(homeRecommendationRegionsProvider).value ??
        const <RegionItem>[];
    final region = regions.where((r) => r.id == id).firstOrNull;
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

/// Recommendation items of [items] within [searchedPlaceRadiusKm] of [place].
List<DestinationItem> homeItemsNearPlace(
  GeoPlace place,
  List<DestinationItem> items,
) {
  return [
    for (final item in items)
      if (DestinationCatalog.byId(item.id) case final d?)
        if (isNearPlace(place, d.latitude, d.longitude)) item,
  ];
}

double _kmFromPlaceOf(GeoPlace place, String id) {
  final d = DestinationCatalog.byId(id);
  if (d == null) return double.infinity;
  return kmFromPlace(place, d.latitude, d.longitude);
}

final homeRecommendationViewModelProvider =
    NotifierProvider<HomeRecommendationViewModel, HomeRecommendationState>(
      HomeRecommendationViewModel.new,
    );

final homeRecommendationRegionsProvider = FutureProvider<List<RegionItem>>((
  ref,
) {
  return ref.watch(missionRepositoryProvider).getRegions();
});

final homeRecommendationRegionOptionsProvider =
    Provider.family<List<RegionDropdownItem>, int>((ref, allRegionCount) {
      final regions = ref
          .watch(homeRecommendationRegionsProvider)
          .maybeWhen(
            data: (items) => items,
            orElse: () => const <RegionItem>[],
          );
      final repository = ref.watch(homeRecommendationRepositoryProvider);
      return List.unmodifiable([
        RegionDropdownItem.all(count: allRegionCount),
        for (final region in regions)
          RegionDropdownItem(
            id: region.id,
            name: region.name,
            subtitle: region.province,
            count: repository.destinationsInRegion(region).length,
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
      final pool = place != null
          ? homeItemsNearPlace(
              place,
              query.items,
            ).map(repository.withServerRating).toList()
          : region == null
          ? query.items.map(repository.withServerRating).toList()
          : repository.destinationsInRegion(region);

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
            !repository.isHiddenGem(item)) {
          return false;
        }
        return true;
      }).toList();

      if (filters.tab == HomeRecommendationTab.popular) {
        filtered.sort((a, b) {
          final byReviews = repository
              .reviewCountOf(b.id)
              .compareTo(repository.reviewCountOf(a.id));
          return byReviews != 0 ? byReviews : b.rating.compareTo(a.rating);
        });
        return List.unmodifiable(filtered);
      }

      switch (filters.sortBy) {
        case HomeRecommendationSort.distance:
          filtered.sort(
            (a, b) => place != null
                ? _kmFromPlaceOf(
                    place,
                    a.id,
                  ).compareTo(_kmFromPlaceOf(place, b.id))
                : repository
                      .distanceKmOf(a.id)
                      .compareTo(repository.distanceKmOf(b.id)),
          );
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

      return List.unmodifiable([
        for (var index = 0; index < results.length; index++)
          HomeRecommendationCard(
            item: results[index],
            isOpen: repository.isOpenAt(results[index].id, now),
            isHiddenGem: repository.isHiddenGem(results[index]),
            isVisited: visitedNames.contains(
              results[index].title.toLowerCase(),
            ),
            trendingRank: isPopular ? index + 1 : null,
          ),
      ]);
    });
