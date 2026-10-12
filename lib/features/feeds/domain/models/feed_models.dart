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
  final String questLabel;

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
    required this.questLabel,
  });
}

class FeedStory {
  final String id;
  final String name;
  final String avatarPath;
  final String caption;
  final String handle;
  final String level;
  final String location;
  final String timeAgo;
  final String imagePath;
  final int slideCount;

  const FeedStory({
    required this.id,
    required this.name,
    required this.avatarPath,
    required this.caption,
    this.handle = '',
    this.level = '',
    this.location = '',
    this.timeAgo = '2j',
    this.imagePath = 'assets/images/feeds/story_background.png',
    this.slideCount = 4,
  });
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
  final String author;
  final String avatarPath;
  final String timeAgo;
  final String text;
  final String? level;
  final bool isOwner;

  const FeedComment({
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
