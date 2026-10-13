enum ExplorationTab {
  nearest,
  popular;

  String get label {
    switch (this) {
      case ExplorationTab.nearest:
        return 'Terdekat';
      case ExplorationTab.popular:
        return 'Populer';
    }
  }
}
