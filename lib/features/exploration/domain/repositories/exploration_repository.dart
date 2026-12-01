import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';

abstract class ExplorationRepository {
  double get userLatitude;
  double get userLongitude;

  List<ExplorationDestination> getAllDestinations({
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  });

  List<ExplorationDestination> queryDestinations({
    required ExplorationFilters filters,
    required ExplorationTab tab,
    required ExplorationSortBy sortBy,
    String query = '',
    Set<String> favoriteIds = const {},
    Set<ExplorationSubFilter> subFilters = const {},
    Set<String> checkedInIds = const {},
    double? userLatitude,
    double? userLongitude,
    DateTime? currentTime,
    double? centerLatitude,
    double? centerLongitude,
    String? regionId,
  });

  ExplorationDestination? getDestinationById(
    String id, {
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  });

  List<ExplorationWaypointTask> getMissionWaypoints(String missionId);
}
