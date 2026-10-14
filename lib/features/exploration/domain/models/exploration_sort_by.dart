enum ExplorationSortBy {
  distance,
  rating,
  xp;

  String get label {
    switch (this) {
      case ExplorationSortBy.distance:
        return 'Urutkan: Jarak';
      case ExplorationSortBy.rating:
        return 'Urutkan: Rating';
      case ExplorationSortBy.xp:
        return 'Urutkan: XP';
    }
  }
}
