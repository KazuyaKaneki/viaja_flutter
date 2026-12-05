class ExplorationFilters {
  static const double defaultSliderRadiusKm = 10.0;
  static const double defaultNearbyRadiusKm = 50.0;

  final Set<String> selectedCategoryNames;

  /// Maximum search radius in km; `null` means unrestricted within the
  /// active region (Bebas).
  final double? maxRadiusKm;
  final bool onlyOpenNow;
  final double minRating;

  /// Highest cheapest-entry price in rupiah; 0 means free only, null any.
  final int? maxTicketPrice;

  const ExplorationFilters({
    this.selectedCategoryNames = const {},
    this.maxRadiusKm,
    this.onlyOpenNow = false,
    this.minRating = 0.0,
    this.maxTicketPrice,
  });

  int get activeFilterCount {
    var count = 0;
    if (selectedCategoryNames.isNotEmpty) {
      count += 1;
    }
    if (maxRadiusKm != null) count += 1;
    if (onlyOpenNow) count += 1;
    if (minRating > 0.0) count += 1;
    if (maxTicketPrice != null) count += 1;
    return count;
  }

  bool get isDefault => activeFilterCount == 0;

  ExplorationFilters copyWith({
    Set<String>? selectedCategoryNames,
    Object? maxRadiusKm = _keep,
    bool? onlyOpenNow,
    double? minRating,
    Object? maxTicketPrice = _keep,
  }) {
    return ExplorationFilters(
      selectedCategoryNames:
          selectedCategoryNames ?? this.selectedCategoryNames,
      maxRadiusKm: identical(maxRadiusKm, _keep)
          ? this.maxRadiusKm
          : maxRadiusKm as double?,
      onlyOpenNow: onlyOpenNow ?? this.onlyOpenNow,
      minRating: minRating ?? this.minRating,
      maxTicketPrice: identical(maxTicketPrice, _keep)
          ? this.maxTicketPrice
          : maxTicketPrice as int?,
    );
  }

  static const Object _keep = Object();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationFilters &&
        other.maxRadiusKm == maxRadiusKm &&
        other.onlyOpenNow == onlyOpenNow &&
        other.minRating == minRating &&
        other.maxTicketPrice == maxTicketPrice &&
        other.selectedCategoryNames.length == selectedCategoryNames.length &&
        other.selectedCategoryNames.containsAll(selectedCategoryNames);
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(selectedCategoryNames),
    maxRadiusKm,
    onlyOpenNow,
    minRating,
    maxTicketPrice,
  );
}
