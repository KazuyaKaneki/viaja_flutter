import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';

void main() {
  group('ExplorationFilters Tests', () {
    test(
        'T04: ExplorationFilters default state has 0 active filters and 10km radius',
        () {
      const filters = ExplorationFilters();

      expect(filters.selectedCategories, isEmpty);
      expect(filters.maxRadiusKm, equals(10.0));
      expect(filters.onlyOpenNow, isFalse);
      expect(filters.minRating, equals(0.0));
      expect(filters.activeFilterCount, equals(0));
      expect(filters.isDefault, isTrue);
    });

    test(
        'T05: ExplorationFilters activeFilterCount calculates categories, radius, open, and rating',
        () {
      final filters1 = const ExplorationFilters().copyWith(
        selectedCategories: {ExplorationCategory.wisataBudaya},
      );
      expect(filters1.activeFilterCount, equals(1));
      expect(filters1.isDefault, isFalse);

      final filters2 = filters1.copyWith(
        maxRadiusKm: 15.0,
      );
      expect(filters2.activeFilterCount, equals(2));

      final filters3 = filters2.copyWith(
        onlyOpenNow: true,
      );
      expect(filters3.activeFilterCount, equals(3));

      final filters4 = filters3.copyWith(
        minRating: 4.5,
      );
      expect(filters4.activeFilterCount, equals(4));

      final resetFilters = const ExplorationFilters();
      expect(resetFilters.activeFilterCount, equals(0));
    });
  });
}
