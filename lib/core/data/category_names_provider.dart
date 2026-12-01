import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';

/// Live category names loaded from the backend database (`/api/categories`).
/// Never returns hardcoded fallback categories; returns an empty list when none exist.
final categoryNamesProvider = Provider<List<String>>((ref) {
  final categories = ref.watch(
    contributorViewModelProvider.select((state) => state.categories),
  );
  return [
    for (final category in categories)
      if (category.name.trim().isNotEmpty) category.name.trim(),
  ];
});
