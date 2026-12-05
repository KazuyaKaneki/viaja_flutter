enum NotificationCategory { semua, destinasiEvent, sosialMedia, misiXp }

enum NotificationKind { general, destination, event, follower, mission }

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationCategory category;
  final bool isUnread;
  final NotificationKind kind;
  final bool isYesterday;

  /// Before yesterday ("Lebih Lama").
  final bool isOlder;
  final String? highlight;
  final String? destinationId;
  final String? placeName;
  final String? placeLocation;
  final String? distanceLabel;
  final int? xpReward;
  final String? statLabel;
  final String? thumbnailPath;
  final String? actorId;
  final String? actorName;
  final String? actorHandle;
  final String? actorAvatarPath;
  final int? actorLevel;
  final String? mutualInfo;
  final String? redirectUrl;
  final String? postId;
  final String? commentId;
  final String? eventId;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.category,
    this.isUnread = false,
    this.kind = NotificationKind.general,
    this.isYesterday = false,
    this.isOlder = false,
    this.highlight,
    this.destinationId,
    this.placeName,
    this.placeLocation,
    this.distanceLabel,
    this.xpReward,
    this.statLabel,
    this.thumbnailPath,
    this.actorId,
    this.actorName,
    this.actorHandle,
    this.actorAvatarPath,
    this.actorLevel,
    this.mutualInfo,
    this.redirectUrl,
    this.postId,
    this.commentId,
    this.eventId,
  });

  NotificationItem copyWith({bool? isUnread}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      category: category,
      isUnread: isUnread ?? this.isUnread,
      kind: kind,
      isYesterday: isYesterday,
      isOlder: isOlder,
      highlight: highlight,
      destinationId: destinationId,
      placeName: placeName,
      placeLocation: placeLocation,
      distanceLabel: distanceLabel,
      xpReward: xpReward,
      statLabel: statLabel,
      thumbnailPath: thumbnailPath,
      actorId: actorId,
      actorName: actorName,
      actorHandle: actorHandle,
      actorAvatarPath: actorAvatarPath,
      actorLevel: actorLevel,
      mutualInfo: mutualInfo,
      redirectUrl: redirectUrl,
      postId: postId,
      commentId: commentId,
      eventId: eventId,
    );
  }
}
