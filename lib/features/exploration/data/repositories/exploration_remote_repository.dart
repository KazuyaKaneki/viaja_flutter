import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/data/services/exploration_api_service.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';

class ExplorationRemoteRepository implements ExplorationRepository {
  final ExplorationApiService apiService;
  final ExplorationRepository _fallbackRepository;

  ExplorationRemoteRepository({
    required this.apiService,
    ExplorationRepository? fallbackRepository,
  }) : _fallbackRepository =
           fallbackRepository ?? const ExplorationRepositoryImpl();

  @override
  double get userLatitude => _fallbackRepository.userLatitude;

  @override
  double get userLongitude => _fallbackRepository.userLongitude;

  @override
  List<ExplorationDestination> getAllDestinations({
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    return _fallbackRepository.getAllDestinations(
      currentTime: currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    );
  }

  @override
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
  }) {
    return _fallbackRepository.queryDestinations(
      filters: filters,
      tab: tab,
      sortBy: sortBy,
      query: query,
      favoriteIds: favoriteIds,
      subFilters: subFilters,
      checkedInIds: checkedInIds,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      currentTime: currentTime,
      centerLatitude: centerLatitude,
      centerLongitude: centerLongitude,
    );
  }

  @override
  ExplorationDestination? getDestinationById(
    String id, {
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    return _fallbackRepository.getDestinationById(
      id,
      currentTime: currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    );
  }

  @override
  List<ExplorationWaypointTask> getMissionWaypoints(String missionId) {
    return _fallbackRepository.getMissionWaypoints(missionId);
  }

  Future<WaypointCurrentResponse> getCurrentWaypoint(
    String missionId, {
    required int userId,
  }) {
    return apiService.getCurrentWaypoint(missionId, userId: userId);
  }

  Future<WaypointVerifyResponse> verifyWaypoint(
    String missionId, {
    required int userId,
    required int stepId,
    required String qrHash,
    required double latitude,
    required double longitude,
  }) {
    return apiService.verifyWaypoint(
      missionId,
      userId: userId,
      stepId: stepId,
      qrHash: qrHash,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<dynamic> getDestinations({
    int page = 1,
    int perPage = 15,
    Map<String, dynamic>? additionalFilters,
  }) {
    return apiService.getDestinations(
      page: page,
      perPage: perPage,
      additionalFilters: additionalFilters,
    );
  }
}

final explorationRemoteRepositoryProvider =
    Provider<ExplorationRemoteRepository>((ref) {
      final apiService = ref.watch(explorationApiServiceProvider);
      return ExplorationRemoteRepository(apiService: apiService);
    });
