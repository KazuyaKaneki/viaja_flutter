import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';

class ExplorationDestination {
  final String id;
  final String name;
  final String category;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryHexColor;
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

  /// "City, Province" for grouping into regions (server destinations);
  /// null means the region is read from [address].
  final String? regionLabel;
  final String description;
  final List<String> safetyRules;
  final String weatherText;
  final String uvIndexText;
  final String bestTimeText;
  final List<String> hashtags;
  final ExplorationMission? mission;
  final double? distanceMeters;
  final String? assetPath;

  /// Extra photos from the server (`visual_spots`), after the cover.
  final List<String> galleryUrls;
  final int? serverId;
  final int checkInRadiusMeters;
  final int checkInCount;

  /// Structured hours, prices, access and safety info from the server.
  final DestinationInfo? info;

  const ExplorationDestination({
    required this.id,
    required this.name,
    this.category = '',
    this.categoryName,
    this.categoryIcon,
    this.categoryHexColor,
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
    this.galleryUrls = const [],
    required this.address,
    this.regionLabel,
    required this.description,
    this.safetyRules = const [],
    this.weatherText = '',
    this.uvIndexText = '',
    this.bestTimeText = '',
    this.hashtags = const [],
    this.mission,
    this.distanceMeters,
    this.assetPath,
    this.serverId,
    this.checkInRadiusMeters = 100,
    this.checkInCount = 0,
    this.info,
  });

  /// Weekly hours from the server, or read from the [openingHours] text.
  WeeklySchedule? get schedule =>
      info?.schedule ?? WeeklySchedule.parseText(openingHours);

  /// Whether any opening hours are known, so Buka/Tutup can be shown.
  bool get hasKnownHours => schedule != null;

  /// Cheapest entry price in rupiah (0 = free) from the server, or read
  /// from the [ticketPrice] text; null when unknown.
  int? get ticketPriceValue {
    final known = info?.ticketPriceMin;
    if (known != null) return known;
    final text = ticketPrice.toLowerCase();
    if (text.contains('gratis')) return 0;
    final match = RegExp(r'rp\s*([\d.]+)').firstMatch(text);
    if (match == null) return null;
    return int.tryParse(match.group(1)!.replaceAll('.', ''));
  }

  int get walkingMinutes {
    final meters = distanceMeters ?? 0.0;
    if (meters <= 0.0) return 1;
    return (meters / 80.0).ceil();
  }

  /// Cover first, then the gallery, without repeats; what the photo gallery
  /// shows and what [photosCount] counts for server destinations.
  List<String> get photoUrls {
    final cover = assetPath?.trim() ?? '';
    return [
      if (cover.isNotEmpty) cover,
      ...galleryUrls.where((url) => url.trim().isNotEmpty && url != cover),
    ];
  }

  /// Effective check-in count shown on cards (at least 1 when visited locally).
  int get displayCheckInCount =>
      isVisited && checkInCount < 1 ? 1 : checkInCount;

  /// Exact category label from backend/catalog.
  String get displayCategory {
    final custom = categoryName?.trim();
    return (custom != null && custom.isNotEmpty) ? custom : category.trim();
  }

  ExplorationDestination copyWith({
    String? id,
    String? name,
    String? category,
    String? categoryName,
    String? categoryIcon,
    String? categoryHexColor,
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
    List<String>? galleryUrls,
    String? address,
    String? regionLabel,
    String? description,
    List<String>? safetyRules,
    String? weatherText,
    String? uvIndexText,
    String? bestTimeText,
    List<String>? hashtags,
    ExplorationMission? mission,
    double? distanceMeters,
    String? assetPath,
    int? serverId,
    int? checkInRadiusMeters,
    int? checkInCount,
    DestinationInfo? info,
  }) {
    return ExplorationDestination(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryHexColor: categoryHexColor ?? this.categoryHexColor,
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
      galleryUrls: galleryUrls ?? this.galleryUrls,
      address: address ?? this.address,
      regionLabel: regionLabel ?? this.regionLabel,
      description: description ?? this.description,
      safetyRules: safetyRules ?? this.safetyRules,
      weatherText: weatherText ?? this.weatherText,
      uvIndexText: uvIndexText ?? this.uvIndexText,
      bestTimeText: bestTimeText ?? this.bestTimeText,
      hashtags: hashtags ?? this.hashtags,
      mission: mission ?? this.mission,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      assetPath: assetPath ?? this.assetPath,
      serverId: serverId ?? this.serverId,
      checkInRadiusMeters: checkInRadiusMeters ?? this.checkInRadiusMeters,
      checkInCount: checkInCount ?? this.checkInCount,
      info: info ?? this.info,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      if (categoryName != null) 'categoryName': categoryName,
      if (categoryIcon != null) 'categoryIcon': categoryIcon,
      if (categoryHexColor != null) 'categoryHexColor': categoryHexColor,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'reviewCount': reviewCount,
      'xpReward': xpReward,
      'isOpen': isOpen,
      'openingHours': openingHours,
      'ticketPrice': ticketPrice,
      'isVerified': isVerified,
      if (trendingRank != null) 'trendingRank': trendingRank,
      'isVisited': isVisited,
      'isHiddenGem': isHiddenGem,
      'photosCount': photosCount,
      if (galleryUrls.isNotEmpty) 'galleryUrls': galleryUrls,
      'address': address,
      if (regionLabel != null) 'regionLabel': regionLabel,
      'description': description,
      'safetyRules': safetyRules,
      'weatherText': weatherText,
      'uvIndexText': uvIndexText,
      'bestTimeText': bestTimeText,
      'hashtags': hashtags,
      if (mission != null) 'mission': mission!.toJson(),
      if (distanceMeters != null) 'distanceMeters': distanceMeters,
      if (assetPath != null) 'assetPath': assetPath,
      if (serverId != null) 'serverId': serverId,
      'checkInRadiusMeters': checkInRadiusMeters,
      'checkInCount': checkInCount,
      if (info != null) 'info': info!.toJson(),
    };
  }

  factory ExplorationDestination.fromJson(Map<String, dynamic> json) {
    return ExplorationDestination(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? '',
      categoryName: json['categoryName'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      categoryHexColor: json['categoryHexColor'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: (json['reviewCount'] as num).toInt(),
      xpReward: (json['xpReward'] as num).toInt(),
      isOpen: json['isOpen'] as bool? ?? true,
      openingHours: json['openingHours'] as String? ?? '',
      ticketPrice: json['ticketPrice'] as String? ?? '',
      isVerified: json['isVerified'] as bool? ?? false,
      trendingRank: (json['trendingRank'] as num?)?.toInt(),
      isVisited: json['isVisited'] as bool? ?? false,
      isHiddenGem: json['isHiddenGem'] as bool? ?? false,
      photosCount: (json['photosCount'] as num?)?.toInt() ?? 0,
      galleryUrls:
          (json['galleryUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      address: json['address'] as String? ?? '',
      regionLabel: json['regionLabel'] as String?,
      description: json['description'] as String? ?? '',
      safetyRules:
          (json['safetyRules'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      weatherText: json['weatherText'] as String? ?? '',
      uvIndexText: json['uvIndexText'] as String? ?? '',
      bestTimeText: json['bestTimeText'] as String? ?? '',
      hashtags:
          (json['hashtags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      mission: json['mission'] != null
          ? ExplorationMission.fromJson(json['mission'] as Map<String, dynamic>)
          : null,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      assetPath: json['assetPath'] as String?,
      serverId: (json['serverId'] as num?)?.toInt(),
      checkInRadiusMeters:
          (json['checkInRadiusMeters'] as num?)?.toInt() ?? 100,
      checkInCount: (json['checkInCount'] as num?)?.toInt() ?? 0,
      info: json['info'] is Map<String, dynamic>
          ? DestinationInfo.fromJson(json['info'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationDestination &&
        other.id == id &&
        other.name == name &&
        other.category == category &&
        other.categoryName == categoryName &&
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
        other.checkInCount == checkInCount &&
        _sameList(other.galleryUrls, galleryUrls) &&
        other.address == address &&
        other.regionLabel == regionLabel &&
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
    Object.hash(category, categoryName),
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
    Object.hash(photosCount, checkInCount),
    Object.hashAll(galleryUrls),
    address,
    regionLabel,
    mission,
  );

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
