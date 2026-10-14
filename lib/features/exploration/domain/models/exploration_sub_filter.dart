enum ExplorationSubFilter {
  favorite,
  visited,
  hiddenGems;

  String get label {
    switch (this) {
      case ExplorationSubFilter.favorite:
        return '❤ Favorit';
      case ExplorationSubFilter.visited:
        return '✓ Sudah Dikunjungi';
      case ExplorationSubFilter.hiddenGems:
        return '✨ Hidden Gems';
    }
  }
}
