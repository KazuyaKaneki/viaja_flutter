class CompletedMission {
  final String name;
  final int xp;

  const CompletedMission({required this.name, required this.xp});
}

enum FeedBadgeRarity { common, rare, epic, legendary }

class FeedBadgeAttachment {
  final String id;
  final String name;
  final String subtitle;
  final FeedBadgeRarity rarity;
  final String progressLabel;
  final String iconKey;
  final String location;

  const FeedBadgeAttachment({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.rarity = FeedBadgeRarity.common,
    this.progressLabel = '',
    this.iconKey = '',
    this.location = '',
  });

  String get displayName => subtitle.isEmpty ? name : '$name $subtitle';

  String get rarityLabel {
    switch (rarity) {
      case FeedBadgeRarity.common:
        return 'Common';
      case FeedBadgeRarity.rare:
        return 'Rare';
      case FeedBadgeRarity.epic:
        return 'Epic';
      case FeedBadgeRarity.legendary:
        return 'Legendary';
    }
  }

  FeedBadgeAttachment copyWith({
    String? id,
    String? name,
    String? subtitle,
    FeedBadgeRarity? rarity,
    String? progressLabel,
    String? iconKey,
    String? location,
  }) {
    return FeedBadgeAttachment(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      rarity: rarity ?? this.rarity,
      progressLabel: progressLabel ?? this.progressLabel,
      iconKey: iconKey ?? this.iconKey,
      location: location ?? this.location,
    );
  }
}

class FeedUser {
  final String id;
  final String name;
  final String handle;
  final String level;
  final String avatarPath;
  final String? shortName;

  const FeedUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.level,
    required this.avatarPath,
    this.shortName,
  });

  FeedUser copyWith({
    String? id,
    String? name,
    String? handle,
    String? level,
    String? avatarPath,
    String? shortName,
  }) {
    return FeedUser(
      id: id ?? this.id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      level: level ?? this.level,
      avatarPath: avatarPath ?? this.avatarPath,
      shortName: shortName ?? this.shortName,
    );
  }
}

class FeedPost {
  final String id;
  final String authorId;
  final String author;
  final String handle;
  final String location;
  final String level;
  final String avatarPath;
  final String imagePath;
  final List<String> images;
  final String title;
  final String caption;
  final List<String> hashtags;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final String timeAgo;
  final CompletedMission? completedMission;
  final FeedBadgeAttachment? badge;

  const FeedPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.handle,
    required this.location,
    this.level = 'Lvl 1',
    required this.avatarPath,
    this.imagePath = '',
    this.images = const [],
    required this.title,
    required this.caption,
    this.hashtags = const [],
    required this.likesCount,
    required this.commentsCount,
    this.sharesCount = 0,
    required this.timeAgo,
    this.completedMission,
    this.badge,
  });

  bool get hasBadge => badge != null;

  List<String> get allImages => images.isNotEmpty
      ? images
      : (imagePath.isNotEmpty ? [imagePath] : const []);

  String? get questLabel => completedMission != null
      ? 'Misi Selesai +${completedMission!.xp} XP'
      : null;

  FeedPost copyWith({
    String? id,
    String? authorId,
    String? author,
    String? handle,
    String? location,
    String? level,
    String? avatarPath,
    String? imagePath,
    List<String>? images,
    String? title,
    String? caption,
    List<String>? hashtags,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    String? timeAgo,
    CompletedMission? completedMission,
    FeedBadgeAttachment? badge,
  }) {
    return FeedPost(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      author: author ?? this.author,
      handle: handle ?? this.handle,
      location: location ?? this.location,
      level: level ?? this.level,
      avatarPath: avatarPath ?? this.avatarPath,
      imagePath: imagePath ?? this.imagePath,
      images: images ?? this.images,
      title: title ?? this.title,
      caption: caption ?? this.caption,
      hashtags: hashtags ?? this.hashtags,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      timeAgo: timeAgo ?? this.timeAgo,
      completedMission: completedMission ?? this.completedMission,
      badge: badge ?? this.badge,
    );
  }
}

class FeedStoryViewer {
  final String id;
  final String name;
  final String handle;
  final String avatarPath;
  final String timeAgo;

  const FeedStoryViewer({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarPath,
    required this.timeAgo,
  });
}

class FeedStoryItem {
  final String id;
  final String imagePath;
  final String caption;
  final String location;
  final String timeAgo;
  final bool isVideo;
  final int videoDurationSeconds;
  final List<FeedStoryViewer> viewers;
  final DateTime? expiresAt;

  const FeedStoryItem({
    required this.id,
    required this.imagePath,
    required this.caption,
    this.location = '',
    this.timeAgo = '2j',
    this.isVideo = false,
    this.videoDurationSeconds = 15,
    this.viewers = const [],
    this.expiresAt,
  });

  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !expiresAt!.isAfter(now);

  bool get isExpired => isExpiredAt(DateTime.now());
}

class FeedOtherUserPhoto {
  final String id;
  final String title;
  final String location;
  final String date;
  final int likesCount;
  final String imagePath;
  final String categoryTag;
  final String caption;
  final bool isLikedByUser;

  const FeedOtherUserPhoto({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    required this.likesCount,
    required this.imagePath,
    this.categoryTag = 'Gunung & Alam',
    this.caption = '',
    this.isLikedByUser = false,
  });

  FeedOtherUserPhoto copyWith({
    String? id,
    String? title,
    String? location,
    String? date,
    int? likesCount,
    String? imagePath,
    String? categoryTag,
    String? caption,
    bool? isLikedByUser,
  }) {
    return FeedOtherUserPhoto(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      date: date ?? this.date,
      likesCount: likesCount ?? this.likesCount,
      imagePath: imagePath ?? this.imagePath,
      categoryTag: categoryTag ?? this.categoryTag,
      caption: caption ?? this.caption,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
    );
  }
}

class FeedOtherUserBadge {
  final String id;
  final String title;
  final String iconKey;
  final String category;

  const FeedOtherUserBadge({
    required this.id,
    required this.title,
    required this.iconKey,
    this.category = 'rare',
  });
}

class FeedOtherUserProfile {
  final String id;
  final String name;
  final String handle;
  final String level;
  final String levelTitle;
  final String rankBadge;
  final String bio;
  final String avatarPath;
  final String coverPath;
  final int destinationsCount;
  final int followersCount;
  final int followingCount;
  final double distanceKm;
  final List<FeedOtherUserPhoto> photos;
  final List<FeedOtherUserBadge> badges;

  /// Server profiles only: whether the viewer followed this traveler when
  /// the profile loaded (followersCount then includes the viewer).
  final bool? viewerFollows;

  /// Server profiles only: number of visible posts.
  final int? postsCount;

  const FeedOtherUserProfile({
    required this.id,
    required this.name,
    required this.handle,
    required this.level,
    required this.levelTitle,
    required this.rankBadge,
    required this.bio,
    required this.avatarPath,
    required this.coverPath,
    required this.destinationsCount,
    required this.followersCount,
    required this.followingCount,
    required this.distanceKm,
    required this.photos,
    this.viewerFollows,
    this.postsCount,
    this.badges = const [
      FeedOtherUserBadge(
        id: 'b-borobudur',
        title: 'Borobudur',
        iconKey: 'star',
        category: 'rare',
      ),
      FeedOtherUserBadge(
        id: 'b-suhu-dingin',
        title: 'Suhu Dingin',
        iconKey: 'ice',
        category: 'nature',
      ),
      FeedOtherUserBadge(
        id: 'b-waypoint',
        title: 'Waypoint',
        iconKey: 'pin',
        category: 'marine',
      ),
      FeedOtherUserBadge(
        id: 'b-biosphere',
        title: 'Biosphere',
        iconKey: 'leaf',
        category: 'unesco',
      ),
    ],
  });
}

class FeedStory {
  final String id;
  final String userId;
  final String name;
  final String avatarPath;
  final String handle;
  final String level;
  final List<FeedStoryItem> items;
  final bool isViewed;

  const FeedStory({
    required this.id,
    required this.userId,
    required this.name,
    required this.avatarPath,
    this.handle = '',
    this.level = '',
    this.isViewed = false,
    required this.items,
  });

  int get slideCount => items.length;
  String get caption => items.isNotEmpty ? items.first.caption : '';
  String get location => items.isNotEmpty ? items.first.location : '';
  String get timeAgo => items.isNotEmpty ? items.first.timeAgo : '2j';
  String get imagePath => items.isNotEmpty ? items.first.imagePath : '';

  FeedStory copyWith({
    String? id,
    String? userId,
    String? name,
    String? avatarPath,
    String? handle,
    String? level,
    List<FeedStoryItem>? items,
    bool? isViewed,
  }) {
    return FeedStory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      avatarPath: avatarPath ?? this.avatarPath,
      handle: handle ?? this.handle,
      level: level ?? this.level,
      items: items ?? this.items,
      isViewed: isViewed ?? this.isViewed,
    );
  }
}

class FeedTraveler {
  final String id;
  final String name;
  final String handle;
  final String level;
  final String avatarPath;
  final bool isOnline;
  final bool isVerified;

  const FeedTraveler({
    required this.id,
    required this.name,
    required this.handle,
    required this.level,
    required this.avatarPath,
    this.isOnline = false,
    this.isVerified = false,
  });
}

class FeedDestination {
  final String id;
  final String name;
  final String location;
  final String imagePath;
  final String rating;
  final String distance;
  final String category;
  final String postsCount;
  final bool isBookmarked;

  const FeedDestination({
    required this.id,
    required this.name,
    required this.location,
    required this.imagePath,
    required this.rating,
    required this.distance,
    this.category = 'Alam & Danau',
    this.postsCount = '1.2k Post Traveler',
    this.isBookmarked = false,
  });
}

class FeedComment {
  final String id;
  final String authorId;
  final String author;
  final String handle;
  final String avatarPath;
  final String timeAgo;
  final String text;
  final String? level;
  final bool isOwner;

  const FeedComment({
    required this.id,
    required this.authorId,
    required this.author,
    this.handle = '',
    required this.avatarPath,
    required this.timeAgo,
    required this.text,
    this.level,
    this.isOwner = false,
  });

  String get displayHandle {
    final raw = handle.trim();
    if (raw.isNotEmpty) {
      return raw.startsWith('@') ? raw : '@$raw';
    }
    final slug = author.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
    return '@${slug.isEmpty ? 'penjelajah' : slug}';
  }

  FeedComment copyWith({
    String? id,
    String? authorId,
    String? author,
    String? handle,
    String? avatarPath,
    String? timeAgo,
    String? text,
    String? level,
    bool? isOwner,
  }) {
    return FeedComment(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      author: author ?? this.author,
      handle: handle ?? this.handle,
      avatarPath: avatarPath ?? this.avatarPath,
      timeAgo: timeAgo ?? this.timeAgo,
      text: text ?? this.text,
      level: level ?? this.level,
      isOwner: isOwner ?? this.isOwner,
    );
  }
}

enum FeedNotificationType { like, comment, share, mention }

class FeedNotification {
  final String id;
  final String actor;
  final String? extraActor;
  final String action;
  final String? destination;
  final String timeAgo;
  final String avatarPath;
  final String? thumbnailPath;
  final String? level;
  final FeedNotificationType type;
  final bool isUnread;
  final bool isYesterday;

  /// Before yesterday ("Lebih Lama").
  final bool isOlder;

  /// Server post id the like or comment is about.
  final String? postId;

  const FeedNotification({
    required this.id,
    required this.actor,
    this.extraActor,
    required this.action,
    this.destination,
    required this.timeAgo,
    required this.avatarPath,
    this.thumbnailPath,
    this.level,
    this.type = FeedNotificationType.like,
    this.isUnread = false,
    this.isYesterday = false,
    this.isOlder = false,
    this.postId,
  });

  FeedNotification copyWith({
    String? id,
    String? actor,
    String? extraActor,
    String? action,
    String? destination,
    String? timeAgo,
    String? avatarPath,
    String? thumbnailPath,
    String? level,
    FeedNotificationType? type,
    bool? isUnread,
    bool? isYesterday,
  }) {
    return FeedNotification(
      id: id ?? this.id,
      actor: actor ?? this.actor,
      extraActor: extraActor ?? this.extraActor,
      action: action ?? this.action,
      destination: destination ?? this.destination,
      timeAgo: timeAgo ?? this.timeAgo,
      avatarPath: avatarPath ?? this.avatarPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      level: level ?? this.level,
      type: type ?? this.type,
      isUnread: isUnread ?? this.isUnread,
      isYesterday: isYesterday ?? this.isYesterday,
      isOlder: isOlder,
      postId: postId,
    );
  }
}
