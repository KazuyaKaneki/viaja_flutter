import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

/// Canonical destination categories seeded in the backend (`CoreDataSeeder`).
const List<String> kCanonicalDestinationCategoryNames = [
  'Gunung & Pendakian',
  'Bahari & Kepulauan',
  'Budaya & Candi',
  'Kuliner Nusantara',
  'Hutan Lindung & Rimba',
  'Danau & Air Terjun',
  'Desa Wisata Adat',
  'Gua & Formasi Karst',
  'Taman Nasional Satwa',
  'Sejarah & Benteng',
  'Pemandian Air Panas',
  'Pulau Eksotis Terluar',
  'Savana & Padang Stepa',
  'Ekowisata Mangrove',
  'Agrowisata Perkebunan',
];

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
  try {
    final apiClient = ref.watch(apiClientProvider);
    final response = await apiClient.get(
      '${ApiConstants.categories}?per_page=100',
    );
    return _parseCategoriesResponse(response);
  } catch (_) {
    return const <DestinationCategory>[];
  }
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

/// Destination categories shown in Exploration filters and forms, using live
/// backend names when available and falling back to canonical categories offline.
final filterCategoryNamesProvider = Provider<List<String>>((ref) {
  final liveNames = ref.watch(categoryNamesProvider);
  return liveNames.isNotEmpty ? liveNames : kCanonicalDestinationCategoryNames;
});
