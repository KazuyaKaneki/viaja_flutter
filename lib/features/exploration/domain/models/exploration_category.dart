enum ExplorationCategory {
  gunungAlam,
  wisataBudaya,
  kuliner,
  bahari;

  String get label {
    switch (this) {
      case ExplorationCategory.gunungAlam:
        return 'Gunung & Alam';
      case ExplorationCategory.wisataBudaya:
        return 'Wisata Budaya';
      case ExplorationCategory.kuliner:
        return 'Kuliner';
      case ExplorationCategory.bahari:
        return 'Bahari';
    }
  }
}
