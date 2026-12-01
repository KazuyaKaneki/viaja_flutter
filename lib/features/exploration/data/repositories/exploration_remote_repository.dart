import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/data/services/exploration_api_service.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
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
    String? regionId,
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
      regionId: regionId,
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

  Future<List<ExplorationDestination>> searchDestinationsOnline({
    required String query,
    String? category,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final rawList = await apiService.searchDestinations(
        query: query,
        category: category,
        latitude: latitude,
        longitude: longitude,
      );
      if (rawList.isEmpty) return const [];
      return rawList.map((json) {
        final remote = RemoteDestination.fromJson(json);
        final catalogDest = DestinationCatalog.all.firstWhere(
          (c) =>
              c.id == remote.slug ||
              c.name.toLowerCase() == remote.name.toLowerCase(),
          orElse: () => CatalogDestination(
            id: remote.catalogStyleId,
            name: remote.name,
            location: remote.locationLabel,
            imagePath: remote.coverImageUrl ?? '',
            category: remote.categoryName,
            latitude: remote.latitude ?? 0.0,
            longitude: remote.longitude ?? 0.0,
            xpReward: remote.xpReward,
            rating: remote.rating ?? 0.0,
            reviewCount: remote.reviewCount ?? 0,
            openingHours: remote.info?.hoursText(DateTime.now()) ?? '',
            ticketPrice: remote.info?.ticketSummary ?? 'Belum ada info',
          ),
        );
        final distanceM = json['distance_meters'] != null
            ? (json['distance_meters'] as num).toDouble()
            : null;
        return ExplorationDestination(
          id: catalogDest.id,
          name: remote.name.isNotEmpty ? remote.name : catalogDest.name,
          category: ExplorationCategory.values.firstWhere(
            (c) => c.label.toLowerCase() == remote.categoryName.toLowerCase(),
            orElse: () => ExplorationCategory.wisataBudaya,
          ),
          categoryName: remote.categoryName.trim().isNotEmpty
              ? remote.categoryName.trim()
              : null,
          latitude: remote.latitude ?? catalogDest.latitude,
          longitude: remote.longitude ?? catalogDest.longitude,
          rating: remote.rating ?? catalogDest.rating,
          reviewCount: remote.reviewCount ?? catalogDest.reviewCount,
          xpReward: remote.xpReward,
          isOpen: true,
          openingHours:
              remote.info?.hoursText(DateTime.now()) ?? catalogDest.openingHours,
          ticketPrice: remote.info?.ticketSummary ?? catalogDest.ticketPrice,
          address: remote.address ?? remote.locationLabel,
          description: remote.description ?? '',
          assetPath: remote.coverImageUrl ?? catalogDest.imagePath,
          serverId: remote.id,
          checkInCount: remote.visitsCount ?? 0,
          distanceMeters: distanceM,
          info: remote.info,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}

final explorationRemoteRepositoryProvider =
    Provider<ExplorationRemoteRepository>((ref) {
      final apiService = ref.watch(explorationApiServiceProvider);
      return ExplorationRemoteRepository(apiService: apiService);
    });
