import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

class DestinationRemoteRepository {
  static const int pageSize = 100;
  static const int maxPages = 20;

  final ApiClient _client;

  DestinationRemoteRepository(this._client);

  Future<List<RemoteDestination>> fetchAll() async {
    final result = <RemoteDestination>[];
    var page = 1;
    while (page <= maxPages) {
      final response = await _client.get(
        ApiConstants.destinations,
        queryParameters: {'page': page, 'per_page': pageSize},
      );
      if (response is! Map<String, dynamic>) break;
      final data = response['data'];
      if (data is! List) break;
      result.addAll(
        data.whereType<Map<String, dynamic>>().map(RemoteDestination.fromJson),
      );
      final lastPage = response['last_page'];
      if (lastPage is! num || page >= lastPage.toInt()) break;
      page++;
    }
    return result;
  }
}

final destinationRemoteRepositoryProvider =
    Provider<DestinationRemoteRepository>((ref) {
      return DestinationRemoteRepository(ref.watch(apiClientProvider));
    });

class DestinationDirectoryNotifier extends Notifier<DestinationOverlay> {
  @override
  DestinationOverlay build() => const DestinationOverlay.empty();

  Future<bool> refresh() async {
    try {
      final remote = await ref
          .read(destinationRemoteRepositoryProvider)
          .fetchAll();
      if (remote.isEmpty) return false;
      state = DestinationOverlay.build(remote);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final destinationDirectoryProvider =
    NotifierProvider<DestinationDirectoryNotifier, DestinationOverlay>(
      DestinationDirectoryNotifier.new,
    );
