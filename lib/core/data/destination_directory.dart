import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

class DestinationRemoteRepository {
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
    return _client.getAllPages(ApiConstants.destinations);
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

class DestinationDirectorySyncState {
  final bool isLoading;
  final bool hasError;

  const DestinationDirectorySyncState({
    this.isLoading = false,
    this.hasError = false,
  });
}

class DestinationDirectorySyncNotifier
    extends Notifier<DestinationDirectorySyncState> {
  @override
  DestinationDirectorySyncState build() =>
      const DestinationDirectorySyncState();

  void setLoading() {
    state = const DestinationDirectorySyncState(isLoading: true);
  }

  void setSuccess() {
    state = const DestinationDirectorySyncState();
  }

  void setError() {
    state = const DestinationDirectorySyncState(hasError: true);
  }
}

final destinationDirectorySyncProvider =
    NotifierProvider<
      DestinationDirectorySyncNotifier,
      DestinationDirectorySyncState
    >(DestinationDirectorySyncNotifier.new);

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
    ref.read(destinationDirectorySyncProvider.notifier).setLoading();
    try {
      final repository = ref.read(destinationRemoteRepositoryProvider);
      final remote = await repository.fetchAll();
      final raw = repository.lastRaw;
      if (raw != null) await DestinationCache.save(raw);
      if (!ref.mounted) return true;
      state = DestinationOverlay.build(remote);
      ref.read(destinationDirectorySyncProvider.notifier).setSuccess();
      return true;
    } catch (_) {
      await restoreCached();
      if (ref.mounted) {
        ref.read(destinationDirectorySyncProvider.notifier).setError();
      }
      return false;
    }
  }
}

final destinationDirectoryProvider =
    NotifierProvider<DestinationDirectoryNotifier, DestinationOverlay>(
      DestinationDirectoryNotifier.new,
    );
