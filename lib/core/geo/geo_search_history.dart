import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/geo/geo_place.dart';

/// The last places the user searched for, newest first, kept on the device.
class GeoSearchHistoryNotifier extends Notifier<List<GeoPlace>> {
  static const String storageKey = 'geo_search_history';
  static const int maxEntries = 10;

  int _generation = 0;

  @override
  List<GeoPlace> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final gen = _generation;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted || gen != _generation) return;
      final raw = prefs.getString(storageKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final loaded = decoded
          .map(GeoPlace.tryParse)
          .whereType<GeoPlace>()
          .take(maxEntries)
          .toList();
      if (!ref.mounted || gen != _generation) return;
      // A place added while loading wins over the stored copy of itself.
      state = [
        ...state,
        ...loaded.where((p) => !state.contains(p)),
      ].take(maxEntries).toList();
    } catch (_) {
      // History is a convenience; a broken store just starts empty.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        storageKey,
        jsonEncode([for (final p in state) p.toJson()]),
      );
    } catch (_) {}
  }

  /// Puts [place] first; an older entry for the same place moves up and the
  /// list never grows past [maxEntries].
  Future<void> add(GeoPlace place) async {
    _generation++;
    state = [
      place,
      ...state.where((p) => p != place),
    ].take(maxEntries).toList();
    await _save();
  }

  Future<void> clear() async {
    _generation++;
    state = const [];
    await _save();
  }

  Future<void> remove(GeoPlace place) async {
    _generation++;
    state = state.where((p) => p != place).toList();
    await _save();
  }
}

final geoSearchHistoryProvider =
    NotifierProvider<GeoSearchHistoryNotifier, List<GeoPlace>>(
      GeoSearchHistoryNotifier.new,
    );
