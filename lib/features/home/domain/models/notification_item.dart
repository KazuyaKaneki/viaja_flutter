enum NotificationCategory {
  semua,
  destinasiEvent,
  sosialMedia,
  misiXp,
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationCategory category;
  final bool isUnread;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.category,
    this.isUnread = false,
  });
}
