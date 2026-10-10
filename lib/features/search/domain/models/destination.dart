class Destination {
  final String id;
  final String name;
  final String location;
  final String description;
  final String about;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String imagePath;
  final String category;
  final List<String> tags;
  final int xpReward;
  final String coordinates;
  final String trekDuration;
  final String adventureCategory;
  final String difficulty;
  final int ticketPriceValue;
  final String openingHours;
  final String ticketPrice;
  final List<String> facilities;

  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.about,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.imagePath,
    required this.category,
    required this.tags,
    required this.xpReward,
    this.coordinates = '',
    this.trekDuration = '',
    this.adventureCategory = 'Gunung & Alam',
    this.difficulty = 'Sedang',
    this.ticketPriceValue = 0,
    required this.openingHours,
    required this.ticketPrice,
    required this.facilities,
  });
}
