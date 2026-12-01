import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

class SearchRepository {
  final DestinationOverlay overlay;
  final LatLng origin;
  final ApiClient? apiClient;
  final List<DestinationReview> _reviews = [];

  SearchRepository({
    this.overlay = const DestinationOverlay.empty(),
    this.origin = const LatLng(
      DestinationCatalog.simulatedUserLatitude,
      DestinationCatalog.simulatedUserLongitude,
    ),
    this.apiClient,
  });

  List<Destination> getDestinations() {
    final destinations = <Destination>[];

    for (final entry in overlay.byCatalogId.entries) {
      destinations.add(
        _buildRemote(entry.value, id: entry.key, categoryFallback: ''),
      );
    }
    for (final remote in overlay.extras) {
      destinations.add(_buildRemote(remote));
    }

    return List.unmodifiable(destinations);
  }

  Destination _buildRemote(
    RemoteDestination remote, {
    String? id,
    String categoryFallback = '',
  }) {
    final latitude = remote.latitude;
    final longitude = remote.longitude;
    final description = remote.description ?? '';
    final coverImage = DestinationPhotoAssets.resolveCover(
      remoteUrl: remote.coverImageUrl,
      id: remote.catalogStyleId,
      slug: remote.slug,
      name: remote.name,
    );
    final category = remote.categoryName.isNotEmpty
        ? remote.categoryName
        : categoryFallback;

    return Destination(
      id: id ?? remote.catalogStyleId,
      name: remote.name,
      location: remote.locationLabel,
      description: description,
      about: description,
      rating: remote.rating ?? 0,
      reviewCount: remote.reviewCount ?? 0,
      distanceKm: latitude == null || longitude == null
          ? 0
          : HaversineDistanceCalculator.calculateDistanceKm(
              origin.latitude,
              origin.longitude,
              latitude,
              longitude,
            ),
      imagePath: coverImage,
      category: category,
      tags: category.isEmpty ? const [] : [category],
      xpReward: remote.xpReward,
      coordinates: latitude == null || longitude == null
          ? ''
          : _formatCoordinates(latitude, longitude),
      openingHours: remote.info?.hoursText(DateTime.now()) ?? '',
      ticketPrice: remote.info?.ticketSummary ?? '',
      ticketPriceValue: remote.info?.ticketPriceMin ?? 0,
      facilities: const [],
      fullAddress: remote.address ?? '',
    );
  }

  static String _formatCoordinates(double latitude, double longitude) {
    final latHemisphere = latitude < 0 ? 'S' : 'N';
    final lonHemisphere = longitude < 0 ? 'W' : 'E';
    return '${_formatDms(latitude.abs())}$latHemisphere '
        '${_formatDms(longitude.abs())}$lonHemisphere';
  }

  static String _formatDms(double value) {
    final totalSeconds = (value * 3600).round();
    final degrees = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final minutesText = minutes.toString().padLeft(2, '0');
    final secondsText = seconds.toString().padLeft(2, '0');
    return "$degrees°$minutesText'$secondsText\"";
  }

  List<DestinationReview> getReviews() =>
      List.unmodifiable(_reviews.where((review) => review.isCurrentUser));

  Destination? findDestination(String id) {
    for (final destination in getDestinations()) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  void addReview(DestinationReview review) {
    _reviews.insert(0, review);
  }

  int? serverIdFor(String destinationId) =>
      overlay.serverIdForLocalId(destinationId);

  Future<List<Destination>> searchOnline(String query) async {
    final client = apiClient;
    if (client == null || query.trim().isEmpty) return const [];
    try {
      final response = await client.get(
        ApiConstants.searchDestinations,
        queryParameters: {
          'q': query.trim(),
          'latitude': origin.latitude,
          'longitude': origin.longitude,
        },
      );
      if (response is Map<String, dynamic> && response['data'] is List) {
        return (response['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map((json) => _buildRemote(RemoteDestination.fromJson(json)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}
