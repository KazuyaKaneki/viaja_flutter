import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

/// One row of GET /api/me/notifications. [id] is `n-<id>` (own) or
/// `b-<id>` (admin broadcast).
class ServerNotification {
  final String id;
  final String type;
  final bool isBroadcast;
  final String title;
  final String message;
  final bool isRead;
  final DateTime? createdAt;
  final String? referenceId;
  final String? redirectUrl;
  final String? postId;
  final String? commentId;
  final String? eventId;
  final String? actorId;
  final String? actorName;
  final String? actorUsername;
  final String? actorAvatarUrl;
  final int? actorLevel;
  final int? destinationServerId;
  final String? destinationName;
  final String? destinationLocation;
  final String? destinationCoverUrl;

  const ServerNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.isBroadcast = false,
    this.isRead = false,
    this.createdAt,
    this.referenceId,
    this.redirectUrl,
    this.postId,
    this.commentId,
    this.eventId,
    this.actorId,
    this.actorName,
    this.actorUsername,
    this.actorAvatarUrl,
    this.actorLevel,
    this.destinationServerId,
    this.destinationName,
    this.destinationLocation,
    this.destinationCoverUrl,
  });

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static int? _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}');

  static String _same(String url) => url;

  /// [resolveUrl] turns server file URLs into ones the phone can load.
  factory ServerNotification.fromJson(
    Map<String, dynamic> json, {
    String Function(String url) resolveUrl = _same,
  }) {
    String? file(Object? value) {
      final url = _text(value);
      return url == null ? null : resolveUrl(url);
    }

    final actor = json['actor'] is Map<String, dynamic>
        ? json['actor'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final destination = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final metadata = json['metadata'] is Map<String, dynamic>
        ? json['metadata'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final location = [
      _text(destination['city']),
      _text(destination['province']),
    ].whereType<String>().join(', ');
    final referenceId = _text(json['reference_id']);
    return ServerNotification(
      id: _text(json['id']) ?? '',
      type: _text(json['type']) ?? 'general',
      isBroadcast: json['source'] == 'broadcast',
      title: _text(json['title']) ?? 'Notifikasi',
      message: _text(json['message']) ?? '',
      isRead: json['is_read'] == true,
      createdAt: DateTime.tryParse(_text(json['created_at']) ?? '')?.toLocal(),
      referenceId: referenceId,
      redirectUrl: _text(json['redirect_url']),
      postId: _text(metadata['post_id']) ?? referenceId,
      commentId: _text(metadata['comment_id']),
      eventId: _text(metadata['event_id']),
      actorId: _text(actor['id']),
      actorName: _text(actor['name']),
      actorUsername: _text(actor['username']),
      actorAvatarUrl: file(actor['avatar_url']),
      actorLevel: _int(actor['level']),
      destinationServerId: _int(destination['id']),
      destinationName: _text(destination['name']),
      destinationLocation: location.isEmpty ? null : location,
      destinationCoverUrl: file(destination['cover_image_url']),
    );
  }

  ServerNotification markedRead() => ServerNotification(
    id: id,
    type: type,
    isBroadcast: isBroadcast,
    title: title,
    message: message,
    isRead: true,
    createdAt: createdAt,
    referenceId: referenceId,
    redirectUrl: redirectUrl,
    postId: postId,
    commentId: commentId,
    eventId: eventId,
    actorId: actorId,
    actorName: actorName,
    actorUsername: actorUsername,
    actorAvatarUrl: actorAvatarUrl,
    actorLevel: actorLevel,
    destinationServerId: destinationServerId,
    destinationName: destinationName,
    destinationLocation: destinationLocation,
    destinationCoverUrl: destinationCoverUrl,
  );
}

class ServerNotificationFeed {
  final List<ServerNotification> items;

  const ServerNotificationFeed(this.items);

  int get unreadCount => items.where((item) => !item.isRead).length;

  bool contains(String id) => items.any((item) => item.id == id);
}

/// Maps server notifications to the Home and Feeds models.
class NotificationServerMapper {
  const NotificationServerMapper._();

  static const Set<String> socialTypes = {'like', 'comment', 'follow'};

  /// Whole local days between [time] and [now]: 0 today, 1 yesterday.
  static int daysAgo(DateTime? time, DateTime now) {
    if (time == null) return 0;
    final day = DateTime(time.year, time.month, time.day);
    final today = DateTime(now.year, now.month, now.day);
    final days = today.difference(day).inDays;
    return days < 0 ? 0 : days;
  }

  /// "Baru saja", "10 mnt yang lalu", "2 jam yang lalu", "3 hari yang lalu".
  static String timeAgo(DateTime? time, DateTime now) {
    if (time == null) return '';
    final age = now.difference(time);
    if (age.inMinutes < 1) return 'Baru saja';
    if (age.inHours < 1) return '${age.inMinutes} mnt yang lalu';
    if (age.inDays < 1) return '${age.inHours} jam yang lalu';
    return '${age.inDays} hari yang lalu';
  }

  static NotificationItem homeItem(
    ServerNotification n, {
    required DateTime now,
    required DestinationOverlay overlay,
  }) {
    final localDestinationId = n.destinationServerId == null
        ? null
        : overlay.localIdForServerId(n.destinationServerId!) ??
              'srv-${n.destinationServerId}';
    final thumbnail = n.destinationCoverUrl;

    final (category, kind) = switch (n.type.toLowerCase()) {
      'follow' => (NotificationCategory.sosialMedia, NotificationKind.follower),
      'like' ||
      'comment' ||
      'mention' ||
      'share' => (NotificationCategory.sosialMedia, NotificationKind.general),
      'mission_complete' ||
      'mission' ||
      'xp' ||
      'reward' ||
      'broadcast_reward' => (
        NotificationCategory.misiXp,
        NotificationKind.mission,
      ),
      'destination_nearby' ||
      'promo' ||
      'broadcast_promo' => (
        NotificationCategory.destinasiEvent,
        NotificationKind.destination,
      ),
      'event' || 'broadcast_event' => (
        NotificationCategory.destinasiEvent,
        NotificationKind.event,
      ),
      _ when n.isBroadcast => (
        NotificationCategory.destinasiEvent,
        NotificationKind.general,
      ),
      _ => (NotificationCategory.semua, NotificationKind.general),
    };

    int? xpReward;
    if (kind == NotificationKind.mission ||
        category == NotificationCategory.misiXp) {
      final match = RegExp(
        r'\+(\d+)\s*XP',
        caseSensitive: false,
      ).firstMatch(n.message);
      if (match != null) {
        xpReward = int.tryParse(match.group(1)!);
      }
    }

    return NotificationItem(
      id: n.id,
      title: n.title,
      message: n.message,
      timeAgo: timeAgo(n.createdAt, now),
      category: category,
      isUnread: !n.isRead,
      kind: kind,
      isYesterday: daysAgo(n.createdAt, now) == 1,
      isOlder: daysAgo(n.createdAt, now) > 1,
      highlight: n.actorName ?? n.destinationName,
      destinationId: localDestinationId,
      placeName: n.destinationName,
      placeLocation: n.destinationLocation,
      xpReward: xpReward,
      thumbnailPath: thumbnail,
      actorId: n.actorId,
      actorName: n.actorName,
      actorHandle: n.actorUsername == null ? null : '@${n.actorUsername}',
      actorAvatarPath: n.actorAvatarUrl,
      actorLevel: n.actorLevel,
      redirectUrl: n.redirectUrl,
      postId: n.postId,
      commentId: n.commentId,
      eventId: n.eventId,
    );
  }

  /// Likes, comments, and mentions on the user's posts for the Feeds list;
  /// null for other types. [postImageFor] finds the post photo by post id.
  static FeedNotification? feedItem(
    ServerNotification n, {
    required DateTime now,
    required String? Function(String postId) postImageFor,
  }) {
    final type = switch (n.type.toLowerCase()) {
      'like' => FeedNotificationType.like,
      'comment' => FeedNotificationType.comment,
      'mention' => FeedNotificationType.mention,
      _ => null,
    };
    if (type == null) return null;
    final postId = n.postId ?? n.referenceId;
    final action = switch (type) {
      FeedNotificationType.like => 'menyukai postinganmu',
      FeedNotificationType.comment => 'mengomentari postinganmu',
      FeedNotificationType.mention => n.commentId != null
          ? 'menyebutmu di komentar'
          : 'menyebutmu di postingan',
      FeedNotificationType.share => 'membagikan postinganmu',
    };
    return FeedNotification(
      id: n.id,
      actor: n.actorName ?? 'Seseorang',
      action: action,
      timeAgo: timeAgo(n.createdAt, now),
      avatarPath: AvatarPaths.of(n.actorAvatarUrl),
      thumbnailPath: postId == null ? null : postImageFor(postId),
      level: n.actorLevel == null ? null : 'Level ${n.actorLevel}',
      type: type,
      isUnread: !n.isRead,
      isYesterday: daysAgo(n.createdAt, now) == 1,
      isOlder: daysAgo(n.createdAt, now) > 1,
      postId: postId,
      commentId: n.commentId,
      redirectUrl: n.redirectUrl,
      actorId: n.actorId,
    );
  }
}

class NotificationRemoteRepository {
  final ApiClient _client;

  NotificationRemoteRepository(this._client);

  Future<ServerNotificationFeed> fetch() async {
    final response = await _client.get(ApiConstants.meNotifications);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    final items = data is Map<String, dynamic> ? data['items'] : null;
    if (items is! List) {
      throw const FormatException('Respons notifikasi tidak dikenali');
    }
    return ServerNotificationFeed([
      for (final item in items)
        if (item is Map<String, dynamic>)
          ServerNotification.fromJson(
            item,
            resolveUrl: (url) => resolveServerUrl(url, _client.baseUrl),
          ),
    ]);
  }

  Future<void> markRead(String id) =>
      _client.post(ApiConstants.meNotificationRead(id));

  Future<void> markAllRead() =>
      _client.post(ApiConstants.meNotificationsReadAll);

  Future<void> deleteNotification(String id) =>
      _client.delete(ApiConstants.meNotification(id));
}

final notificationRemoteRepositoryProvider =
    Provider<NotificationRemoteRepository>((ref) {
      return NotificationRemoteRepository(ref.watch(apiClientProvider));
    });

/// The signed-in user's notifications from the server; null until the
/// first successful sync (the app then shows the offline sample). Marking
/// read shows at once and is saved in the background.
class ServerNotificationsNotifier extends Notifier<ServerNotificationFeed?> {
  @override
  ServerNotificationFeed? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final feed = await ref.read(notificationRemoteRepositoryProvider).fetch();
      if (!ref.mounted) return false;
      state = feed;
      return true;
    } catch (_) {
      return false;
    }
  }

  void markRead(String id) {
    final feed = state;
    if (feed == null || !feed.contains(id)) return;
    state = ServerNotificationFeed([
      for (final item in feed.items) item.id == id ? item.markedRead() : item,
    ]);
    _ignoreErrors(ref.read(notificationRemoteRepositoryProvider).markRead(id));
  }

  void markAllRead() {
    final feed = state;
    if (feed == null || feed.unreadCount == 0) return;
    state = ServerNotificationFeed([
      for (final item in feed.items) item.markedRead(),
    ]);
    _ignoreErrors(ref.read(notificationRemoteRepositoryProvider).markAllRead());
  }

  Future<bool> deleteNotification(String id) async {
    final feed = state;
    if (feed == null || !feed.contains(id)) return false;
    final previous = feed;
    state = ServerNotificationFeed([
      for (final item in feed.items)
        if (item.id != id) item,
    ]);
    try {
      await ref.read(notificationRemoteRepositoryProvider).deleteNotification(id);
      return true;
    } catch (_) {
      if (ref.mounted) state = previous;
      return false;
    }
  }

  static void _ignoreErrors(Future<void> request) {
    // The next refresh shows the server's state if this did not reach it.
    request.catchError((Object _) {});
  }
}

final serverNotificationsProvider =
    NotifierProvider<ServerNotificationsNotifier, ServerNotificationFeed?>(
      ServerNotificationsNotifier.new,
    );
