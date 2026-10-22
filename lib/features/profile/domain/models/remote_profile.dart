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
  final bool isContributor;

  /// Total travel distance from check-ins (km); null when not sent.
  final double? distanceKm;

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
    required this.isContributor,
    this.distanceKm,
  });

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
      isContributor: data['is_contributor'] == true,
      distanceKm: distance is num
          ? distance.toDouble()
          : (distance is String ? double.tryParse(distance) : null),
    );
  }
}
