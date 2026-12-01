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

  const RemoteDestination({
    required this.id,
    required this.name,
    this.slug,
    this.plakatCode,
    this.categoryName = '',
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
  static String _readCategoryName(Map<String, dynamic> json) {
    final categories = json['categories'];
    if (categories is List) {
      for (final item in categories) {
        if (item is Map) {
          final name = _readText(item['name']);
          if (name != null) return name;
        }
      }
    }
    final category = json['category'];
    if (category is Map) return _readText(category['name']) ?? '';
    return '';
  }

  factory RemoteDestination.fromJson(Map<String, dynamic> json) {
    return RemoteDestination(
      id: _readInt(json['id']) ?? 0,
      name: _readText(json['name']) ?? '',
      slug: _readText(json['slug']),
      plakatCode: _readText(json['plakat_code']),
      categoryName: _readCategoryName(json),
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
      rating: _readDouble(json['reviews_avg_rating']),
      reviewCount: _readInt(json['reviews_count']),
      visitsCount:
          _readInt(json['visited_by_users_count']) ??
          _readInt(json['check_ins_count']) ??
          _readInt(json['visits_count']),
      info:
          json.containsKey('opening_hours') || json.containsKey('ticket_prices')
          ? DestinationInfo.fromJson(json)
          : null,
    );
  }
}
