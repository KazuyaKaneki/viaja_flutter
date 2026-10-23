import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

/// The user's favorite destinations on the server, by server id.
class FavoriteDestinationRemoteRepository {
  static const int maxPages = 10;

  final ApiClient _client;

  FavoriteDestinationRemoteRepository(this._client);

  /// GET /api/me/favorite-destinations (15 per page).
  Future<Set<int>> fetchServerIds() async {
    final ids = <int>{};
    for (var page = 1; page <= maxPages; page++) {
      final response = await _client.get(
        ApiConstants.favoriteDestinations,
        queryParameters: {'page': '$page'},
      );
      if (response is! Map<String, dynamic>) {
        throw const FormatException('Respons favorit tidak dikenali');
      }
      for (final item in (response['data'] as List? ?? const [])) {
        if (item is! Map<String, dynamic>) continue;
        final id = item['id'];
        final parsed = id is num ? id.toInt() : int.tryParse('$id');
        if (parsed != null) ids.add(parsed);
      }
      final lastPage = response['last_page'];
      if (lastPage is! num || page >= lastPage) break;
    }
    return ids;
  }

  Future<void> setFavorite(int serverDestinationId, bool favorite) async {
    final path = ApiConstants.destinationFavorite('$serverDestinationId');
    if (favorite) {
      await _client.post(path);
    } else {
      await _client.delete(path);
    }
  }
}

final favoriteDestinationRemoteRepositoryProvider =
    Provider<FavoriteDestinationRemoteRepository>((ref) {
      return FavoriteDestinationRemoteRepository(ref.watch(apiClientProvider));
    });
