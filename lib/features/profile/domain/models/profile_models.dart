import 'package:viaja_app/core/data/avatar_paths.dart';

enum BadgeCategory {
  all,
  rareAndEvent,
  unesco,
  volcanic,
  marine,
  regional,
  streak,
  distance,
  mission,
}

enum BadgeDifficulty { easy, medium, hard }

enum GalleryLayoutMode { twoColumn, masonry }

enum PasswordStrength { weak, medium, strong }

enum FollowTab { followers, following }

class BadgeRequirementItem {
  final String title;
  final bool isCompleted;

  const BadgeRequirementItem({required this.title, this.isCompleted = true});
}

class UserProfile {
  final String id;
  final String name;
  final String username;
  final String bio;
  final String email;
  final String phone;
  final String domicile;
  final String avatarPath;
  final String coverPath;
  final int level;
  final String levelTitle;
  final String rankBadge;
  final String? rankTitle;
  final int? xp;
  final int destinationsCount;
  final int followersCount;
  final int followingCount;
  final double distanceKm;
  final int photosCount;
  final String activeExpeditionName;
  final double activeExpeditionKm;
  final String role;
  final bool isContributor;

  bool get isAdmin => role.trim().toLowerCase() == 'admin';

  const UserProfile({
    this.id = 'arkansas-pp',
    this.name = 'ArkansasPP',
    this.username = 'arkangaming123',
    this.bio = 'Menyusuri jalur pendakian Nusantara, berbagi cerita, dan melangkah tanpa batas bersama #ViajaExpedition.',
    this.email = 'Arkanepepgaming@gmail.com',
    this.phone = '+62 812 3456 6666',
    this.domicile = 'Kota Semarang',
    this.avatarPath = 'assets/images/avatar_default.png',
    this.coverPath = 'assets/images/backgrounduser.png',
    this.level = 14,
    this.levelTitle = 'Level 14 Wanderer',
    this.rankBadge = 'Penjelajah Sejati',
    this.rankTitle,
    this.xp,
    this.destinationsCount = 42,
    this.followersCount = 1800,
    this.followingCount = 420,
    this.distanceKm = 1428.5,
    this.photosCount = 20,
    this.activeExpeditionName = 'Jawa & Bali Loop',
    this.activeExpeditionKm = 32.4,
    this.role = 'user',
    this.isContributor = false,
  });

  /// Avatar for accounts without a photo when sample content is off.
  static const String neutralAvatarPath = AvatarPaths.neutral;

  /// An empty profile shown until the server profile arrives (release
  /// builds have no sample person).
  static const UserProfile blank = UserProfile(
    id: '',
    name: '',
    username: '',
    bio: '',
    email: '',
    phone: '',
    domicile: '',
    avatarPath: neutralAvatarPath,
    level: 1,
    levelTitle: 'Level 1',
    rankBadge: '',
    destinationsCount: 0,
    followersCount: 0,
    followingCount: 0,
    distanceKm: 0,
    photosCount: 0,
    activeExpeditionName: '',
    activeExpeditionKm: 0,
  );

  UserProfile copyWith({
    String? id,
    String? name,
    String? username,
    String? bio,
    String? email,
    String? phone,
    String? domicile,
    String? avatarPath,
    String? coverPath,
    int? level,
    String? levelTitle,
    String? rankBadge,
    String? rankTitle,
    int? xp,
    int? destinationsCount,
    int? followersCount,
    int? followingCount,
    double? distanceKm,
    int? photosCount,
    String? activeExpeditionName,
    double? activeExpeditionKm,
    String? role,
    bool? isContributor,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      domicile: domicile ?? this.domicile,
      avatarPath: avatarPath ?? this.avatarPath,
      coverPath: coverPath ?? this.coverPath,
      level: level ?? this.level,
      levelTitle: levelTitle ?? this.levelTitle,
      rankBadge: rankBadge ?? this.rankBadge,
      rankTitle: rankTitle ?? this.rankTitle,
      xp: xp ?? this.xp,
      destinationsCount: destinationsCount ?? this.destinationsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      distanceKm: distanceKm ?? this.distanceKm,
      photosCount: photosCount ?? this.photosCount,
      activeExpeditionName: activeExpeditionName ?? this.activeExpeditionName,
      activeExpeditionKm: activeExpeditionKm ?? this.activeExpeditionKm,
      role: role ?? this.role,
      isContributor: isContributor ?? this.isContributor,
    );
  }
}

class ProfileBadge {
  final String id;
  final String name;
  final String subtitle;
  final String location;
  final String description;
  final BadgeCategory category;
  final int xpReward;
  final bool isUnlocked;
  final bool isNew;
  final BadgeDifficulty difficulty;
  final String completionDate;
  final int collectorsCount;
  final double collectorsRatio;
  final String verificationMethod;
  final List<BadgeRequirementItem> requirements;
  final String iconKey;
  final List<String> collectorInitials;
  final int? progressCurrent;
  final int? progressTarget;
  final String progressUnit;

  const ProfileBadge({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.location,
    required this.description,
    required this.category,
    required this.xpReward,
    required this.isUnlocked,
    this.isNew = false,
    this.difficulty = BadgeDifficulty.medium,
    this.completionDate = '24 Okt 2026',
    this.collectorsCount = 1420,
    this.collectorsRatio = 3.2,
    this.verificationMethod = 'GPS Presisi & AR Scan',
    this.requirements = const [],
    this.iconKey = 'temple',
    this.collectorInitials = const ['R', 'A', 'Y'],
    this.progressCurrent,
    this.progressTarget,
    this.progressUnit = 'destinasi',
  });

  bool get hasProgress =>
      !isUnlocked &&
      progressCurrent != null &&
      progressTarget != null &&
      progressTarget! > 0;

  double get progressRatio =>
      hasProgress ? (progressCurrent! / progressTarget!).clamp(0.0, 1.0) : 0;

  int get remainingProgress => hasProgress
      ? (progressTarget! - progressCurrent!).clamp(0, progressTarget!)
      : 0;

  String get progressLabel =>
      hasProgress ? '$progressCurrent/$progressTarget' : '';
}

class BadgeCatalogExtra {
  final BadgeCategory? category;
  final int total;
  final int unlocked;

  const BadgeCatalogExtra({
    required this.category,
    required this.total,
    required this.unlocked,
  });
}

class BadgeCategoryStats {
  final int total;
  final int unlocked;

  const BadgeCategoryStats({required this.total, required this.unlocked});

  double get ratio => total == 0 ? 0 : unlocked / total;

  int get percent => (ratio * 100).round();
}

class ProfilePhoto {
  final String id;
  final String title;
  final String location;
  final String date;
  final int likesCount;
  final String imagePath;
  final bool isMain;
  final String categoryTag;
  final String caption;
  final bool isLikedByUser;

  const ProfilePhoto({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    required this.likesCount,
    required this.imagePath,
    this.isMain = false,
    this.categoryTag = 'Gunung & Alam',
    this.caption = '',
    this.isLikedByUser = false,
  });

  ProfilePhoto copyWith({
    String? id,
    String? title,
    String? location,
    String? date,
    int? likesCount,
    String? imagePath,
    bool? isMain,
    String? categoryTag,
    String? caption,
    bool? isLikedByUser,
  }) {
    return ProfilePhoto(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      date: date ?? this.date,
      likesCount: likesCount ?? this.likesCount,
      imagePath: imagePath ?? this.imagePath,
      isMain: isMain ?? this.isMain,
      categoryTag: categoryTag ?? this.categoryTag,
      caption: caption ?? this.caption,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
    );
  }
}

class FollowerUser {
  final String id;
  final String name;
  final String handle;
  final int level;
  final String avatarPath;
  final int visitedSpotsCount;
  final bool isFollowing;
  final bool isFollower;
  final bool isVerified;
  final String bio;
  final String title;

  const FollowerUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.level,
    required this.avatarPath,
    required this.visitedSpotsCount,
    required this.isFollowing,
    required this.isFollower,
    this.isVerified = true,
    this.bio = 'Penjelajah keindahan alam Nusantara bersama komunitas Viaja.',
    this.title = 'Penjelajah Aktif',
  });

  bool get hasAvatar => avatarPath.trim().isNotEmpty;

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  FollowerUser copyWith({
    String? id,
    String? name,
    String? handle,
    int? level,
    String? avatarPath,
    int? visitedSpotsCount,
    bool? isFollowing,
    bool? isFollower,
    bool? isVerified,
    String? bio,
    String? title,
  }) {
    return FollowerUser(
      id: id ?? this.id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      level: level ?? this.level,
      avatarPath: avatarPath ?? this.avatarPath,
      visitedSpotsCount: visitedSpotsCount ?? this.visitedSpotsCount,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollower: isFollower ?? this.isFollower,
      isVerified: isVerified ?? this.isVerified,
      bio: bio ?? this.bio,
      title: title ?? this.title,
    );
  }
}

class VisitedDestinationItem {
  final String name;
  final String region;
  final String date;
  final String category;
  final String imagePath;

  const VisitedDestinationItem({
    required this.name,
    required this.region,
    required this.date,
    required this.category,
    required this.imagePath,
  });
}
