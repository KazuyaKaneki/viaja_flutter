class CompletedMission {
  final String name;
  final int xp;

  const CompletedMission({
    required this.name,
    required this.xp,
  });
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
  final String title;
  final String caption;
  final List<String> hashtags;
  final int likesCount;
  final int commentsCount;
  final String timeAgo;
  final CompletedMission? completedMission;

  const FeedPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.handle,
    required this.location,
    required this.level,
    required this.avatarPath,
    required this.imagePath,
    required this.title,
    required this.caption,
    required this.hashtags,
    required this.likesCount,
    required this.commentsCount,
    required this.timeAgo,
    this.completedMission,
  });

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
    String? title,
    String? caption,
    List<String>? hashtags,
    int? likesCount,
    int? commentsCount,
    String? timeAgo,
    CompletedMission? completedMission,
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
      title: title ?? this.title,
      caption: caption ?? this.caption,
      hashtags: hashtags ?? this.hashtags,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      timeAgo: timeAgo ?? this.timeAgo,
      completedMission: completedMission ?? this.completedMission,
    );
  }
}

class FeedStoryItem {
  final String id;
  final String imagePath;
  final String caption;
  final String location;
  final String timeAgo;

  const FeedStoryItem({
    required this.id,
    required this.imagePath,
    required this.caption,
    this.location = '',
    this.timeAgo = '2j',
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

  const FeedStory({
    required this.id,
    required this.userId,
    required this.name,
    required this.avatarPath,
    this.handle = '',
    this.level = '',
    required this.items,
  });

  int get slideCount => items.length;
  String get caption => items.isNotEmpty ? items.first.caption : '';
  String get location => items.isNotEmpty ? items.first.location : '';
  String get timeAgo => items.isNotEmpty ? items.first.timeAgo : '2j';
  String get imagePath => items.isNotEmpty ? items.first.imagePath : '';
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
  final String avatarPath;
  final String timeAgo;
  final String text;
  final String? level;
  final bool isOwner;

  const FeedComment({
    required this.id,
    required this.authorId,
    required this.author,
    required this.avatarPath,
    required this.timeAgo,
    required this.text,
    this.level,
    this.isOwner = false,
  });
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
  });
}
