import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

class NotificationState {
  final int selectedCategoryIndex;
  final List<NotificationItem> items;
  final Set<String> followedBackIds;

  const NotificationState({
    this.selectedCategoryIndex = 0,
    required this.items,
    this.followedBackIds = const {},
  });

  int get unreadCount => items.where((item) => item.isUnread).length;

  List<NotificationItem> get filteredItems {
    final category = switch (selectedCategoryIndex) {
      1 => NotificationCategory.destinasiEvent,
      2 => NotificationCategory.sosialMedia,
      3 => NotificationCategory.misiXp,
      _ => null,
    };
    if (category == null) return items;
    return items.where((item) => item.category == category).toList();
  }

  List<NotificationItem> get todayItems => filteredItems
      .where((item) => !item.isYesterday && !item.isOlder)
      .toList();

  List<NotificationItem> get yesterdayItems =>
      filteredItems.where((item) => item.isYesterday && !item.isOlder).toList();

  List<NotificationItem> get olderItems =>
      filteredItems.where((item) => item.isOlder).toList();

  NotificationItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool isFollowedBack(String? actorId) =>
      actorId != null && followedBackIds.contains(actorId);

  NotificationState copyWith({
    int? selectedCategoryIndex,
    List<NotificationItem>? items,
    Set<String>? followedBackIds,
  }) {
    return NotificationState(
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
      items: items ?? this.items,
      followedBackIds: followedBackIds ?? this.followedBackIds,
    );
  }
}

class NotificationViewModel extends Notifier<NotificationState> {
  static List<NotificationItem> _fallbackItems(String eventTitle) => const [];

  /// Clock for "10 mnt yang lalu" and the today/yesterday split.
  static DateTime Function() clock = DateTime.now;

  @override
  NotificationState build() {
    final eventTitle = ref.read(eventRepositoryProvider).getActiveEvent().title;
    ref.listen<ProfileState>(profileViewModelProvider, (previous, next) {
      state = state.copyWith(followedBackIds: _followingIds(next));
    });
    ref.listen<ServerNotificationFeed?>(serverNotificationsProvider, (
      previous,
      next,
    ) {
      state = state.copyWith(
        items: _serverItems(next) ?? _fallbackItems(eventTitle),
      );
    });
    return NotificationState(
      items:
          _serverItems(ref.read(serverNotificationsProvider)) ??
          _fallbackItems(eventTitle),
      followedBackIds: _followingIds(ref.read(profileViewModelProvider)),
    );
  }

  /// Server notifications for the list; null until the first sync.
  List<NotificationItem>? _serverItems(ServerNotificationFeed? feed) {
    if (feed == null) return null;
    final now = clock();
    final overlay = ref.read(destinationDirectoryProvider);
    return [
      for (final item in feed.items)
        NotificationServerMapper.homeItem(item, now: now, overlay: overlay),
    ];
  }

  bool get _isServerList => ref.read(serverNotificationsProvider) != null;

  Future<void> refresh() async {
    await ref.read(serverNotificationsProvider.notifier).refresh();
  }

  static Set<String> _followingIds(ProfileState profile) =>
      Set.unmodifiable({for (final user in profile.following) user.id});

  void selectCategory(int index) {
    state = state.copyWith(selectedCategoryIndex: index);
  }

  void markAsRead(String id) {
    final target = state.itemById(id);
    if (target == null || !target.isUnread) return;
    if (_isServerList) {
      ref.read(serverNotificationsProvider.notifier).markRead(id);
      return;
    }
    state = state.copyWith(
      items: [
        for (final item in state.items)
          item.id == id ? item.copyWith(isUnread: false) : item,
      ],
    );
  }

  void markAllAsRead() {
    if (state.unreadCount == 0) return;
    if (_isServerList) {
      ref.read(serverNotificationsProvider.notifier).markAllRead();
      return;
    }
    state = state.copyWith(
      items: [for (final item in state.items) item.copyWith(isUnread: false)],
    );
  }

  Future<bool> deleteNotification(String id) async {
    if (_isServerList) {
      return ref
          .read(serverNotificationsProvider.notifier)
          .deleteNotification(id);
    }
    state = state.copyWith(
      items: [
        for (final item in state.items)
          if (item.id != id) item,
      ],
    );
    return true;
  }

  void toggleFollowBack(String actorId) {
    ref.read(profileViewModelProvider.notifier).toggleFollow(actorId);
  }
}

final notificationViewModelProvider =
    NotifierProvider<NotificationViewModel, NotificationState>(
      NotificationViewModel.new,
    );
