class RemoteProfile {
  final String id;
  final String name;
  final String username;
  final String email;
  final String? bio;
  final String? phone;
  final String? domicile;
  final int level;
  final String levelTitle;
  final String rankBadge;
  final int xp;
  final int destinationsCount;
  final int followersCount;
  final int followingCount;
  final String? role;
  final bool isContributor;

  bool get isAdmin => role?.trim().toLowerCase() == 'admin';

  /// Total travel distance from check-ins (km); null when not sent.
  final double? distanceKm;

  /// Profile photo / cover URL; null when the user has none.
  final String? avatarPath;
  final String? coverPath;

  /// Unblocked posts of the user; null when not sent.
  final int? photosCount;

  /// Server ids of the chosen badges (max 4), e.g. `['3', '7']`.
  final List<String> featuredBadgeIds;

  const RemoteProfile({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.bio,
    this.phone,
    this.domicile,
    required this.level,
    required this.levelTitle,
    required this.rankBadge,
    required this.xp,
    required this.destinationsCount,
    required this.followersCount,
    required this.followingCount,
    this.role,
    required this.isContributor,
    this.distanceKm,
    this.avatarPath,
    this.coverPath,
    this.photosCount,
    this.featuredBadgeIds = const [],
  });

  RemoteProfile copyWith({String? avatarPath, String? coverPath}) {
    return RemoteProfile(
      id: id,
      name: name,
      username: username,
      email: email,
      bio: bio,
      phone: phone,
      domicile: domicile,
      level: level,
      levelTitle: levelTitle,
      rankBadge: rankBadge,
      xp: xp,
      destinationsCount: destinationsCount,
      followersCount: followersCount,
      followingCount: followingCount,
      role: role,
      isContributor: isContributor,
      distanceKm: distanceKm,
      avatarPath: avatarPath ?? this.avatarPath,
      coverPath: coverPath ?? this.coverPath,
      photosCount: photosCount,
      featuredBadgeIds: featuredBadgeIds,
    );
  }

  factory RemoteProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    int readInt(String key) {
      final value = data[key];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    String? readText(String key) {
      final value = data[key];
      if (value == null) return null;
      final text = value.toString().trim();
      return text.isEmpty ? null : text;
    }

    final distance = data['distance_km'];
    final photos = data['photos_count'];
    final featured = data['featured_badge_ids'];

    return RemoteProfile(
      id: readText('id') ?? '',
      name: readText('name') ?? '',
      username: readText('username') ?? '',
      email: readText('email') ?? '',
      bio: readText('bio'),
      phone: readText('phone'),
      domicile: readText('domicile'),
      level: readInt('level'),
      levelTitle: readText('level_title') ?? '',
      rankBadge: readText('rank_badge') ?? '',
      xp: readInt('xp'),
      destinationsCount: readInt('destinations_count'),
      followersCount: readInt('followers_count'),
      followingCount: readInt('following_count'),
      role: readText('role'),
      isContributor: data['is_contributor'] == true ||
          readText('role')?.toLowerCase() == 'admin',
      distanceKm: distance is num
          ? distance.toDouble()
          : (distance is String ? double.tryParse(distance) : null),
      avatarPath: readText('avatar_path'),
      coverPath: readText('cover_path'),
      photosCount: photos is num
          ? photos.toInt()
          : (photos is String ? int.tryParse(photos) : null),
      featuredBadgeIds: featured is List
          ? [
              for (final id in featured)
                if (id != null && '$id'.trim().isNotEmpty) '$id'.trim(),
            ]
          : const [],
    );
  }
}
