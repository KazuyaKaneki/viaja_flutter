import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';

class ExplorationState {
  final List<ExplorationDestination> destinations;
  final ExplorationDestination? selectedDestination;
  final ExplorationTab tab;
  final ExplorationSortBy sortBy;
  final ExplorationViewMode viewMode;
  final Set<ExplorationSubFilter> subFilters;
  final ExplorationFilters filters;
  final String searchQuery;
  final bool isGpsEnabled;
  final bool canExpandRadius;
  final bool isCompactSheetOpen;
  final bool isListSheetOpen;
  final String? activeArrivedDestinationId;

  const ExplorationState({
    this.destinations = const [],
    this.selectedDestination,
    this.tab = ExplorationTab.nearest,
    this.sortBy = ExplorationSortBy.distance,
    this.viewMode = ExplorationViewMode.map,
    this.subFilters = const {},
    this.filters = const ExplorationFilters(),
    this.searchQuery = '',
    this.isGpsEnabled = true,
    this.canExpandRadius = true,
    this.isCompactSheetOpen = false,
    this.isListSheetOpen = false,
    this.activeArrivedDestinationId,
  });

  int get activeFilterCount => filters.activeFilterCount;
  bool get hasActiveFilters => filters.activeFilterCount > 0;

  ExplorationState copyWith({
    List<ExplorationDestination>? destinations,
    ExplorationDestination? Function()? selectedDestination,
    ExplorationTab? tab,
    ExplorationSortBy? sortBy,
    ExplorationViewMode? viewMode,
    Set<ExplorationSubFilter>? subFilters,
    ExplorationFilters? filters,
    String? searchQuery,
    bool? isGpsEnabled,
    bool? canExpandRadius,
    bool? isCompactSheetOpen,
    bool? isListSheetOpen,
    String? Function()? activeArrivedDestinationId,
  }) {
    return ExplorationState(
      destinations: destinations ?? this.destinations,
      selectedDestination: selectedDestination != null
          ? selectedDestination()
          : this.selectedDestination,
      tab: tab ?? this.tab,
      sortBy: sortBy ?? this.sortBy,
      viewMode: viewMode ?? this.viewMode,
      subFilters: subFilters ?? this.subFilters,
      filters: filters ?? this.filters,
      searchQuery: searchQuery ?? this.searchQuery,
      isGpsEnabled: isGpsEnabled ?? this.isGpsEnabled,
      canExpandRadius: canExpandRadius ?? this.canExpandRadius,
      isCompactSheetOpen: isCompactSheetOpen ?? this.isCompactSheetOpen,
      isListSheetOpen: isListSheetOpen ?? this.isListSheetOpen,
      activeArrivedDestinationId: activeArrivedDestinationId != null
          ? activeArrivedDestinationId()
          : this.activeArrivedDestinationId,
    );
  }
}
