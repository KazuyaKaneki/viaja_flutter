import 'package:viaja_app/core/data/destination_info.dart';

class CatalogMission {
  final String id;
  final String title;
  final int xpReward;
  final int waypointCount;

  const CatalogMission({
    required this.id,
    required this.title,
    required this.xpReward,
    required this.waypointCount,
  });
}

class CatalogDestination {
  final String id;
  final String name;
  final String location;
  final String category;
  final double latitude;
  final double longitude;
  final double _rating;
  final int _reviewCount;

  /// True once [rating] and [reviewCount] come from the server's reviews.
  final bool hasServerStats;
  final int xpReward;
  final String openingHours;
  final String ticketPrice;
  final int ticketPriceValue;
  final String imagePath;
  final CatalogMission? mission;

  /// Structured hours, prices and access from the server, when known.
  final DestinationInfo? info;

  const CatalogDestination({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this._rating,
    required this._reviewCount,
    this.hasServerStats = false,
    required this.xpReward,
    required this.openingHours,
    required this.ticketPrice,
    this.ticketPriceValue = 0,
    required this.imagePath,
    this.mission,
    this.info,
  });

  double get rating => hasServerStats ? _rating : 0;

  int get reviewCount => hasServerStats ? _reviewCount : 0;

  CatalogDestination copyWith({
    String? name,
    String? location,
    String? category,
    double? latitude,
    double? longitude,
    int? xpReward,
    double? rating,
    int? reviewCount,
    String? openingHours,
    String? ticketPrice,
    int? ticketPriceValue,
    String? imagePath,
    DestinationInfo? info,
  }) {
    return CatalogDestination(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? _rating,
      reviewCount: reviewCount ?? _reviewCount,
      hasServerStats: hasServerStats || rating != null || reviewCount != null,
      xpReward: xpReward ?? this.xpReward,
      openingHours: openingHours ?? this.openingHours,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      ticketPriceValue: ticketPriceValue ?? this.ticketPriceValue,
      imagePath: imagePath ?? this.imagePath,
      mission: mission,
      info: info ?? this.info,
    );
  }
}

class DestinationCatalog {
  DestinationCatalog._();

  static const double simulatedUserLatitude = -2.548926;
  static const double simulatedUserLongitude = 118.014863;

  static const String categoryBudaya = 'Wisata Budaya';
  static const String categoryAlam = 'Alam';
  static const String categoryBahari = 'Bahari & Pantai';
}
