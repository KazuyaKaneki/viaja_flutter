import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

/// Result of a place search: the places, or [failed] when the server (or its
/// providers) could not answer, so the UI can say so instead of "not found".
class GeoSearchResult {
  final List<GeoPlace> places;
  final bool failed;

  const GeoSearchResult(this.places, {this.failed = false});
}

/// Calls the Laravel proxy for free-text place search.
class GeoSearchService {
  /// Shortest query the server accepts.
  static const int minQueryLength = 3;

  final ApiClient _client;

  GeoSearchService(this._client);

  Future<GeoSearchResult> search(String query, {LatLng? near}) async {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) return const GeoSearchResult([]);
    try {
      final response = await _client.get(
        ApiConstants.geoSearch,
        queryParameters: {
          'q': trimmed,
          if (near != null) 'lat': near.latitude,
          if (near != null) 'lng': near.longitude,
        },
      );
      final data = response is Map ? response['data'] : null;
      if (data is! List) return const GeoSearchResult([], failed: true);
      final places = data
          .map(GeoPlace.tryParse)
          .whereType<GeoPlace>()
          .toList();
      // The server answers 200 with an empty list and this message when both
      // providers are down; a real "no match" carries the success message.
      final unavailable =
          places.isEmpty &&
          response is Map &&
          '${response['message']}'.contains('tidak tersedia');
      return GeoSearchResult(places, failed: unavailable);
    } catch (_) {
      return const GeoSearchResult([], failed: true);
    }
  }
}

final geoSearchServiceProvider = Provider<GeoSearchService>(
  (ref) => GeoSearchService(ref.watch(apiClientProvider)),
);
