class DestinationItem {
  final String id;
  final String title;
  final String location;
  final double rating;
  final int xpReward;
  final String imagePath;
  final String category;
  final String? tag;

  const DestinationItem({
    required this.id,
    required this.title,
    required this.location,
    required this.rating,
    required this.xpReward,
    required this.imagePath,
    required this.category,
    this.tag,
  });

  DestinationItem copyWith({
    String? title,
    String? location,
    double? rating,
    int? xpReward,
    String? imagePath,
    String? category,
    String? tag,
  }) {
    return DestinationItem(
      id: id,
      title: title ?? this.title,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      xpReward: xpReward ?? this.xpReward,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      tag: tag ?? this.tag,
    );
  }
}
