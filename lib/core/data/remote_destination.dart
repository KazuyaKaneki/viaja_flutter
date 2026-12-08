import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';

class RemoteDestination {
  final int id;
  final String name;

  /// Stable key shared with the Flutter catalog ids (e.g. `lawang-sewu`).
  final String? slug;
  final String? plakatCode;
  final String categoryName;
  final String? categoryIcon;
  final String? categoryHexColor;
  final String? city;
  final String? province;
  final String? address;
  final String? description;
  final double? latitude;
  final double? longitude;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final int checkInRadiusMeters;
  final int xpReward;
  final String? coverImageUrl;

  /// Gallery photos (`visual_spots[].image_url`), after the cover.
  final List<String> galleryUrls;

  /// Average review rating and number of reviews; null when the server
  /// does not send them (the catalog numbers are kept then).
  final double? rating;
  final int? reviewCount;
  final int? visitsCount;

  /// Opening hours, prices, access and safety info; null when the server
  /// does not send structured info.
  final DestinationInfo? info;

  final bool isHiddenGem;

  const RemoteDestination({
    required this.id,
    required this.name,
    this.slug,
    this.plakatCode,
    this.categoryName = '',
    this.categoryIcon,
    this.categoryHexColor,
    this.city,
    this.province,
    this.address,
    this.description,
    this.latitude,
    this.longitude,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInRadiusMeters = 100,
    this.xpReward = 0,
    this.coverImageUrl,
    this.galleryUrls = const [],
    this.rating,
    this.reviewCount,
    this.visitsCount,
    this.info,
    this.isHiddenGem = false,
  });

  /// Cover plus gallery, without repeats.
  int get photoCount {
    final cover = coverImageUrl;
    final hasCover = cover != null && cover.isNotEmpty;
    return (hasCover ? 1 : 0) + galleryUrls.where((url) => url != cover).length;
  }

  bool get hasReviewStats => reviewCount != null;

  bool get hasCoordinates => latitude != null && longitude != null;

  String get catalogStyleId => 'srv-$id';

  String get locationLabel {
    final parts = [
      city,
      province,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  static double? _readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _readInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static List<String> _readGallery(dynamic spots) {
    if (spots is! List) return const [];
    final urls = <String>[];
    for (final spot in spots) {
      final raw = spot is Map ? _readText(spot['image_url']) : _readText(spot);
      if (raw == null) continue;
      final url = resolveServerUrl(raw, ApiConstants.baseUrl);
      if (!urls.contains(url)) urls.add(url);
    }
    return urls;
  }

  static String? _readText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  /// The API sends `categories` (list of objects); older payloads sent one
  /// `category` object. The first category names the destination.
  static Map<dynamic, dynamic>? _readCategoryMap(Map<String, dynamic> json) {
    final categories = json['categories'];
    if (categories is List) {
      for (final item in categories) {
        if (item is Map && _readText(item['name']) != null) return item;
      }
    }
    final category = json['category'];
    if (category is Map) return category;
    return null;
  }

  static String _readCategoryName(Map<String, dynamic> json) {
    final map = _readCategoryMap(json);
    if (map != null) return _readText(map['name']) ?? '';
    return _readText(json['category']) ?? '';
  }

  factory RemoteDestination.fromJson(Map<String, dynamic> json) {
    final categoryMap = _readCategoryMap(json);
    final reviewCount = _readInt(
      json['reviews_count'] ?? json['review_count'],
    );
    return RemoteDestination(
      id: _readInt(json['id']) ?? 0,
      name: _readText(json['name']) ?? '',
      slug: _readText(json['slug']),
      plakatCode: _readText(json['plakat_code']),
      categoryName: _readCategoryName(json),
      categoryIcon:
          _readText(categoryMap?['icon']) ?? _readText(json['category_icon']),
      categoryHexColor:
          _readText(categoryMap?['hex_color'] ?? categoryMap?['color']) ??
          _readText(json['category_hex_color']),
      city: _readText(json['city']),
      province: _readText(json['province']),
      address: _readText(json['address']),
      description: _readText(json['description']),
      latitude: _readDouble(json['latitude']),
      longitude: _readDouble(json['longitude']),
      checkInLatitude: _readDouble(json['checkin_latitude']),
      checkInLongitude: _readDouble(json['checkin_longitude']),
      checkInRadiusMeters: _readInt(json['checkin_radius_m']) ?? 100,
      xpReward: _readInt(json['xp_reward']) ?? 0,
      coverImageUrl: _readText(json['cover_image_url']),
      galleryUrls: _readGallery(json['visual_spots']),
      // With no reviews the `rating` column only holds its database default.
      rating: reviewCount == 0
          ? null
          : _readDouble(json['reviews_avg_rating'] ?? json['rating']),
      reviewCount: reviewCount,
      visitsCount:
          _readInt(json['visited_by_users_count']) ??
          _readInt(json['check_ins_count']) ??
          _readInt(json['visits_count']),
      info: _hasStructuredInfo(json) ? DestinationInfo.fromJson(json) : null,
      isHiddenGem: json['is_hidden_gem'] == true || json['is_hidden_gem'] == 1,
    );
  }

  static const _infoKeys = <String>[
    'opening_hours',
    'hours_note',
    'ticket_prices',
    'ticket_price_min',
    'access',
    'safety_rules',
    'emergency_contact',
    'best_time',
    'visit_duration_minutes',
    'checkin_label',
    'info_verified_at',
    'difficulty',
    'estimated_time',
    'elevation',
  ];

  static bool _hasStructuredInfo(Map<String, dynamic> json) {
    for (final key in _infoKeys) {
      if (json[key] != null) return true;
    }
    return false;
  }
}
