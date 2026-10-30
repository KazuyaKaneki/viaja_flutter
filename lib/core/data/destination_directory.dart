import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

class DestinationRemoteRepository {
  static const int pageSize = 100;
  static const int maxPages = 20;

  final ApiClient _client;

  DestinationRemoteRepository(this._client);

  /// The list as the server sent it on the last [fetchAll], kept so the
  /// directory can cache it.
  List<Map<String, dynamic>>? lastRaw;

  Future<List<RemoteDestination>> fetchAll() async {
    final raw = await fetchAllRaw();
    lastRaw = raw;
    return raw.map(RemoteDestination.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> fetchAllRaw() async {
    final result = <Map<String, dynamic>>[];
    var page = 1;
    while (page <= maxPages) {
      final response = await _client.get(
        ApiConstants.destinations,
        queryParameters: {'page': page, 'per_page': pageSize},
      );
      if (response is! Map<String, dynamic>) break;
      final data = response['data'];
      if (data is! List) break;
      result.addAll(data.whereType<Map<String, dynamic>>());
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

/// Last destination list from the server, kept for offline starts.
class DestinationCache {
  const DestinationCache._();

  static const String key = 'destination_directory_cache';

  static Future<void> save(List<Map<String, dynamic>> raw) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(raw));
    } catch (_) {
      // A cache that cannot be written only costs the offline start.
    }
  }

  static Future<List<RemoteDestination>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(key);
      if (text == null) return const [];
      final decoded = jsonDecode(text);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RemoteDestination.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

class DestinationDirectoryNotifier extends Notifier<DestinationOverlay> {
  @override
  DestinationOverlay build() {
    Future.microtask(restoreCached);
    return const DestinationOverlay.empty();
  }

  /// Fills the directory from the cache while the server has not answered.
  Future<void> restoreCached() async {
    final cached = await DestinationCache.load();
    if (!ref.mounted || cached.isEmpty || !state.isEmpty) return;
    state = DestinationOverlay.build(cached);
  }

  Future<bool> refresh() async {
    try {
      final repository = ref.read(destinationRemoteRepositoryProvider);
      final remote = await repository.fetchAll();
      if (remote.isEmpty) return false;
      final raw = repository.lastRaw;
      if (raw != null) await DestinationCache.save(raw);
      if (!ref.mounted) return true;
      state = DestinationOverlay.build(remote);
      return true;
    } catch (_) {
      await restoreCached();
      return false;
    }
  }
}

final destinationDirectoryProvider =
    NotifierProvider<DestinationDirectoryNotifier, DestinationOverlay>(
      DestinationDirectoryNotifier.new,
    );
