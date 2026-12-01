import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

const List<String> kCanonicalDestinationCategoryNames = [];

List<DestinationCategory> _parseCategoriesResponse(dynamic raw) {
  List<dynamic>? items;
  if (raw is List) {
    items = raw;
  } else if (raw is Map<String, dynamic>) {
    final data = raw['data'];
    if (data is List) {
      items = data;
    } else if (data is Map<String, dynamic> && data['data'] is List) {
      items = data['data'] as List;
    }
  }
  if (items == null) return const [];
  return items
      .whereType<Map<String, dynamic>>()
      .map(DestinationCategory.fromJson)
      .where((c) => c.name.trim().isNotEmpty)
      .toList(growable: false);
}

/// Public destination categories fetched from `/api/categories` without
/// touching contributor-only endpoints.
final publicCategoriesProvider = FutureProvider<List<DestinationCategory>>((
  ref,
) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.getAllPages(ApiConstants.categories);
  return _parseCategoriesResponse(response);
});

/// Live category names loaded from the backend database (`/api/categories`).
/// Never returns hardcoded fallback categories; returns an empty list when none exist.
final categoryNamesProvider = Provider<List<String>>((ref) {
  final categories =
      ref.watch(publicCategoriesProvider).asData?.value ??
      const <DestinationCategory>[];
  return [
    for (final category in categories)
      if (category.name.trim().isNotEmpty) category.name.trim(),
  ];
});

/// Destination categories shown in Exploration filters and forms, loaded from
/// the backend database (`/api/categories`). Returns empty when none exist.
final filterCategoryNamesProvider = Provider<List<String>>((ref) {
  return ref.watch(categoryNamesProvider);
});
