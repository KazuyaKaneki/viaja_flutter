import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

/// Destinations the user has visited: the check-ins of this session plus the
/// visits on the profile (the server sends those by name).
final explorationVisitedIdsProvider = Provider<Set<String>>((ref) {
  final visits = ref.watch(
    profileViewModelProvider.select((s) => s.destinations),
  );
  final names = {for (final v in visits) v.name.trim().toLowerCase()};
  return {
    ...ref.watch(checkedInDestinationsProvider).keys,
    for (final d in ref.watch(explorationRepositoryProvider).getAllDestinations())
      if (names.contains(d.name.trim().toLowerCase())) d.id,
  };
});

class ExplorationViewModel extends Notifier<ExplorationState> {
  /// True while "Semua Destinasi" has switched the default radius off.
  bool _radiusLiftedForAll = false;

  @override
  ExplorationState build() {
    final repository = ref.read(explorationRepositoryProvider);
    final clock = ref.read(currentTimeProvider);
    final favorites = ref.read(explorationFavoritesProvider);
    final homeState = ref.read(homeViewModelProvider);

    ref.listen<Set<String>>(explorationFavoritesProvider, (previous, next) {
      _refresh(favoriteIds: next);
    });

    ref.listen<bool>(homeViewModelProvider.select((s) => s.isGpsEnabled), (
      previous,
      next,
    ) {
      state = state.copyWith(isGpsEnabled: next);
    });

    // Listen to the sources of explorationUserLocationProvider (not the
    // derived provider itself) so updates never land during a widget build.
    ref.listen<String?>(
      homeArrivalViewModelProvider.select(
        (a) => a.isAtDestination ? a.destinationId : null,
      ),
      (previous, next) => _refresh(),
    );

    ref.listen<LatLng>(
      userLocationProvider.select((s) => s.effectiveFix.latLng),
      (previous, next) => _refresh(),
    );

    ref.listen<LatLng?>(
      explorationSearchCenterProvider,
      (previous, next) => _refresh(),
    );

    ref.listen<String>(
      explorationSelectedRegionProvider.select((r) => r.id),
      _onRegionChanged,
    );
    _radiusLiftedForAll = false;

    ref.listen(profileViewModelProvider.select((s) => s.destinations), (
      previous,
      next,
    ) {
      Future.microtask(() {
        if (ref.mounted) _refresh();
      });
    });

    ref.listen<Map<String, String>>(checkedInDestinationsProvider, (
      previous,
      next,
    ) {
      _refresh();
    });

    ref.listen<DateTime Function()>(currentTimeProvider, (previous, next) {
      _refresh();
    });

    ref.listen<ExplorationRepository>(explorationRepositoryProvider, (
      previous,
      next,
    ) {
      Future.microtask(() {
        if (ref.mounted) _refresh();
      });
    });

    const initialFilters = ExplorationFilters(
      maxRadiusKm: ExplorationFilters.defaultNearbyRadiusKm,
    );
    const initialTab = ExplorationTab.nearest;
    const initialSortBy = ExplorationSortBy.distance;

    final searchedPlace = ref.read(explorationSearchedPlaceProvider);
    final selectedRegion = ref.read(explorationSelectedRegionProvider);
    // Around a searched place, distances and order count from that place.
    final user =
        searchedPlace?.latLng ??
        ref.read(userLocationProvider).effectiveFix.latLng;
    final center = ref.read(explorationSearchCenterProvider);

    final destinations = repository.queryDestinations(
      filters: _withSearchedPlaceRadius(initialFilters, searchedPlace != null),
      tab: initialTab,
      sortBy: initialSortBy,
      query: '',
      favoriteIds: favorites,
      subFilters: const {},
      checkedInIds: ref.read(explorationVisitedIdsProvider),
      userLatitude: user.latitude,
      userLongitude: user.longitude,
      currentTime: clock(),
      centerLatitude: center?.latitude,
      centerLongitude: center?.longitude,
      regionId: _activeRegionId(
        selectedRegionId: selectedRegion.id,
        hasSearchedPlace: searchedPlace != null,
      ),
    );

    return ExplorationState(
      destinations: destinations,
      selectedDestination: null,
      tab: initialTab,
      sortBy: initialSortBy,
      viewMode: ExplorationViewMode.map,
      subFilters: const {},
      filters: initialFilters,
      searchQuery: '',
      isGpsEnabled: homeState.isGpsEnabled,
      canExpandRadius: false,
      isCompactSheetOpen: false,
      isListSheetOpen: false,
    );
  }

  /// "Semua Destinasi" means every destination, so the default nearby radius
  /// is lifted there and put back on leaving. A radius the user chose stays.
  void _onRegionChanged(String? previous, String next) {
    var filters = state.filters;
    if (next == ExplorationRegions.allRegionId &&
        filters.maxRadiusKm == ExplorationFilters.defaultNearbyRadiusKm) {
      _radiusLiftedForAll = true;
      filters = filters.copyWith(maxRadiusKm: null);
    } else if (previous == ExplorationRegions.allRegionId &&
        _radiusLiftedForAll) {
      _radiusLiftedForAll = false;
      if (filters.maxRadiusKm == null) {
        filters = filters.copyWith(
          maxRadiusKm: ExplorationFilters.defaultNearbyRadiusKm,
        );
      }
    }
    _refresh(filters: filters);
  }

  String? _activeRegionId({
    required String selectedRegionId,
    required bool hasSearchedPlace,
  }) {
    if (hasSearchedPlace ||
        selectedRegionId == ExplorationRegions.allRegionId) {
      return null;
    }
    return selectedRegionId;
  }

  /// A searched place looks [explorationSearchedPlaceRadiusKm] around, or
  /// further when the user's own radius filter is wider.
  ExplorationFilters _withSearchedPlaceRadius(
    ExplorationFilters filters,
    bool hasSearchedPlace,
  ) {
    if (!hasSearchedPlace) return filters;
    final radius = filters.maxRadiusKm;
    if (radius != null && radius >= explorationSearchedPlaceRadiusKm) {
      return filters;
    }
    return filters.copyWith(maxRadiusKm: explorationSearchedPlaceRadiusKm);
  }

  void setListSheetOpen(bool isOpen) {
    state = state.copyWith(isListSheetOpen: isOpen);
  }

  void selectDestination(
    ExplorationDestination destination, {
    bool openSheet = true,
  }) {
    state = state.copyWith(
      selectedDestination: () => destination,
      isCompactSheetOpen: openSheet,
    );
  }

  void markArrivedAtDestination(String destinationId) {
    state = state.copyWith(activeArrivedDestinationId: () => destinationId);
    _refresh();
  }

  void openDetailSheet(ExplorationDestination destination) {
    state = state.copyWith(
      selectedDestination: () => destination,
      isCompactSheetOpen: true,
    );
  }

  void clearSelectedDestination() {
    state = state.copyWith(
      selectedDestination: () => null,
      isCompactSheetOpen: false,
    );
  }

  void setTab(ExplorationTab tab) {
    _refresh(tab: tab);
  }

  void setSortBy(ExplorationSortBy sortBy) {
    _refresh(sortBy: sortBy);
  }

  void setViewMode(ExplorationViewMode viewMode) {
    state = state.copyWith(viewMode: viewMode);
  }

  void setSearchQuery(String query) {
    _refresh(searchQuery: query);
  }

  void showSearchResults({required String query, ExplorationTab? tab}) {
    _refresh(
      searchQuery: query.trim(),
      tab: tab,
      viewMode: ExplorationViewMode.list,
      selectedDestination: () => null,
      isCompactSheetOpen: false,
    );
    state = state.copyWith(isListSheetOpen: false);
  }

  void toggleSubFilter(ExplorationSubFilter subFilter) {
    final updated = Set<ExplorationSubFilter>.from(state.subFilters);
    if (updated.contains(subFilter)) {
      updated.remove(subFilter);
    } else {
      updated.add(subFilter);
    }
    _refresh(subFilters: Set.unmodifiable(updated));
  }

  void applyFilters(ExplorationFilters filters) {
    final radius = filters.maxRadiusKm;
    final canExpand = radius != null && radius < 20.0;
    _refresh(filters: filters, canExpandRadius: canExpand);
  }

  void removeCategoryNameFilter(String categoryName) {
    final updated = Set<String>.from(state.filters.selectedCategoryNames)
      ..remove(categoryName);
    applyFilters(
      state.filters.copyWith(selectedCategoryNames: Set.unmodifiable(updated)),
    );
  }

  void resetFilters() {
    _refresh(
      filters: const ExplorationFilters(),
      searchQuery: '',
      canExpandRadius: false,
    );
  }

  void expandRadius() {
    final current = state.filters.maxRadiusKm;
    final updated = state.filters.copyWith(
      maxRadiusKm: current != null && current < 20.0 ? 20.0 : null,
    );
    _refresh(filters: updated, canExpandRadius: false);
  }

  void enableGps() {
    ref.read(homeViewModelProvider.notifier).enableGps();
  }

  void checkInDestination(String destinationId) {
    ref.read(checkedInDestinationsProvider.notifier).checkIn(destinationId);
  }

  /// The destination to suggest when the list is empty or GPS is off: the
  /// nearest one the repository knows, or null when it knows none.
  ExplorationDestination? recommendedDestination() {
    final repo = ref.read(explorationRepositoryProvider);
    final user = ref.read(userLocationProvider).effectiveFix.latLng;
    final all = repo.getAllDestinations(
      currentTime: ref.read(currentTimeProvider)(),
      userLatitude: user.latitude,
      userLongitude: user.longitude,
      checkedInIds: ref.read(explorationVisitedIdsProvider),
    );
    if (all.isEmpty) return null;
    return all.reduce(
      (a, b) =>
          (a.distanceMeters ?? double.infinity) <=
              (b.distanceMeters ?? double.infinity)
          ? a
          : b,
    );
  }

  /// Selects [recommendedDestination] and opens its sheet.
  void selectRecommendation() {
    final recommended = recommendedDestination();
    if (recommended == null) return;
    if (state.destinations.isEmpty) {
      _refresh(
        filters: const ExplorationFilters(),
        searchQuery: '',
        selectedDestination: () => recommended,
        isCompactSheetOpen: true,
      );
    } else {
      selectDestination(recommended);
    }
  }

  void _refresh({
    ExplorationFilters? filters,
    ExplorationTab? tab,
    ExplorationSortBy? sortBy,
    ExplorationViewMode? viewMode,
    Set<ExplorationSubFilter>? subFilters,
    String? searchQuery,
    bool? canExpandRadius,
    ExplorationDestination? Function()? selectedDestination,
    bool? isCompactSheetOpen,
    Set<String>? favoriteIds,
    Set<String>? checkedInIds,
  }) {
    final effectiveFilters = filters ?? state.filters;
    final effectiveTab = tab ?? state.tab;
    final effectiveSortBy = sortBy ?? state.sortBy;
    final effectiveSubFilters = subFilters ?? state.subFilters;
    final effectiveQuery = searchQuery ?? state.searchQuery;
    final Set<String> effectiveFavorites =
        favoriteIds ?? ref.read(explorationFavoritesProvider);

    final repository = ref.read(explorationRepositoryProvider);
    final clock = ref.read(currentTimeProvider);
    final homeState = ref.read(homeViewModelProvider);
    final isGpsEnabled = homeState.isGpsEnabled;
    final searchedPlace = ref.read(explorationSearchedPlaceProvider);
    final selectedRegion = ref.read(explorationSelectedRegionProvider);
    final user =
        searchedPlace?.latLng ??
        ref.read(userLocationProvider).effectiveFix.latLng;
    final center = ref.read(explorationSearchCenterProvider);
    final Set<String> effectiveCheckedInIds =
        checkedInIds ?? ref.read(explorationVisitedIdsProvider);

    final newDestinations = repository.queryDestinations(
      filters: _withSearchedPlaceRadius(effectiveFilters, searchedPlace != null),
      tab: effectiveTab,
      sortBy: effectiveSortBy,
      query: effectiveQuery,
      favoriteIds: effectiveFavorites,
      subFilters: effectiveSubFilters,
      checkedInIds: effectiveCheckedInIds,
      userLatitude: user.latitude,
      userLongitude: user.longitude,
      currentTime: clock(),
      centerLatitude: center?.latitude,
      centerLongitude: center?.longitude,
      regionId: _activeRegionId(
        selectedRegionId: selectedRegion.id,
        hasSearchedPlace: searchedPlace != null,
      ),
    );

    final currentSelected = selectedDestination != null
        ? selectedDestination()
        : state.selectedDestination;
    // Keep a selection that was already outside the list (opened from a
    // detail page or a pin); drop one that the new filters just hid.
    final bool wasOffList =
        currentSelected != null &&
        !state.destinations.any((d) => d.id == currentSelected.id);
    final ExplorationDestination? matchedSelected = currentSelected == null
        ? null
        : newDestinations
                  .where((d) => d.id == currentSelected.id)
                  .firstOrNull ??
              (wasOffList ||
                      repository.getDestinationById(currentSelected.id) == null
                  ? currentSelected
                  : null);

    state = state.copyWith(
      destinations: newDestinations,
      filters: effectiveFilters,
      tab: effectiveTab,
      sortBy: effectiveSortBy,
      viewMode: viewMode ?? state.viewMode,
      subFilters: effectiveSubFilters,
      searchQuery: effectiveQuery,
      isGpsEnabled: isGpsEnabled,
      canExpandRadius: canExpandRadius ?? state.canExpandRadius,
      selectedDestination: () => matchedSelected,
      isCompactSheetOpen: matchedSelected != null
          ? (isCompactSheetOpen ?? state.isCompactSheetOpen)
          : false,
    );
  }
}

final explorationViewModelProvider =
    NotifierProvider<ExplorationViewModel, ExplorationState>(
      ExplorationViewModel.new,
    );
