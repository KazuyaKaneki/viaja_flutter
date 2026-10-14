import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';

class ExplorationDestination {
  final String id;
  final String name;
  final ExplorationCategory category;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final int xpReward;
  final bool isOpen;
  final String openingHours;
  final String ticketPrice;
  final bool isVerified;
  final int? trendingRank;
  final bool isVisited;
  final bool isHiddenGem;
  final int photosCount;
  final String address;
  final String description;
  final List<String> safetyRules;
  final String weatherText;
  final String uvIndexText;
  final String bestTimeText;
  final List<String> hashtags;
  final ExplorationMission? mission;
  final double? distanceMeters;
  final String? assetPath;

  const ExplorationDestination({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.xpReward,
    required this.isOpen,
    required this.openingHours,
    required this.ticketPrice,
    this.isVerified = false,
    this.trendingRank,
    this.isVisited = false,
    this.isHiddenGem = false,
    this.photosCount = 0,
    required this.address,
    required this.description,
    this.safetyRules = const [],
    this.weatherText = '',
    this.uvIndexText = '',
    this.bestTimeText = '',
    this.hashtags = const [],
    this.mission,
    this.distanceMeters,
    this.assetPath,
  });

  int get walkingMinutes {
    final meters = distanceMeters ?? 0.0;
    if (meters <= 0.0) return 1;
    return (meters / 80.0).ceil();
  }

  ExplorationDestination copyWith({
    String? id,
    String? name,
    ExplorationCategory? category,
    double? latitude,
    double? longitude,
    double? rating,
    int? reviewCount,
    int? xpReward,
    bool? isOpen,
    String? openingHours,
    String? ticketPrice,
    bool? isVerified,
    int? trendingRank,
    bool? isVisited,
    bool? isHiddenGem,
    int? photosCount,
    String? address,
    String? description,
    List<String>? safetyRules,
    String? weatherText,
    String? uvIndexText,
    String? bestTimeText,
    List<String>? hashtags,
    ExplorationMission? mission,
    double? distanceMeters,
    String? assetPath,
  }) {
    return ExplorationDestination(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      xpReward: xpReward ?? this.xpReward,
      isOpen: isOpen ?? this.isOpen,
      openingHours: openingHours ?? this.openingHours,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      isVerified: isVerified ?? this.isVerified,
      trendingRank: trendingRank ?? this.trendingRank,
      isVisited: isVisited ?? this.isVisited,
      isHiddenGem: isHiddenGem ?? this.isHiddenGem,
      photosCount: photosCount ?? this.photosCount,
      address: address ?? this.address,
      description: description ?? this.description,
      safetyRules: safetyRules ?? this.safetyRules,
      weatherText: weatherText ?? this.weatherText,
      uvIndexText: uvIndexText ?? this.uvIndexText,
      bestTimeText: bestTimeText ?? this.bestTimeText,
      hashtags: hashtags ?? this.hashtags,
      mission: mission ?? this.mission,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      assetPath: assetPath ?? this.assetPath,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationDestination &&
        other.id == id &&
        other.name == name &&
        other.category == category &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.rating == rating &&
        other.reviewCount == reviewCount &&
        other.xpReward == xpReward &&
        other.isOpen == isOpen &&
        other.openingHours == openingHours &&
        other.ticketPrice == ticketPrice &&
        other.isVerified == isVerified &&
        other.trendingRank == trendingRank &&
        other.isVisited == isVisited &&
        other.isHiddenGem == isHiddenGem &&
        other.photosCount == photosCount &&
        other.address == address &&
        other.description == description &&
        other.weatherText == weatherText &&
        other.uvIndexText == uvIndexText &&
        other.bestTimeText == bestTimeText &&
        other.mission == mission;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        category,
        latitude,
        longitude,
        rating,
        reviewCount,
        xpReward,
        isOpen,
        openingHours,
        ticketPrice,
        isVerified,
        trendingRank,
        isVisited,
        isHiddenGem,
        photosCount,
        address,
        mission,
      );
}
