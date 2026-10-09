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
}
