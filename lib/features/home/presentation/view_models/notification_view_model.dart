import 'package:viaja_app/core/config/sample_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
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
  /// Before the first server sync: sample notifications in debug, none in
  /// release.
  static List<NotificationItem> _fallbackItems(String eventTitle) =>
      SampleData.enabled ? _seedItems(eventTitle) : const [];

  static List<NotificationItem> _seedItems(String eventTitle) => [
    const NotificationItem(
      id: '1',
      title: 'Destinasi Baru di Sekitarmu!',
      message: 'Kawah Gunung Bromo berjarak hanya 5.2 km dari lokasimu. Ayo check-in dan klaim +120 XP!',
      timeAgo: '10 mnt yang lalu',
      category: NotificationCategory.destinasiEvent,
      isUnread: true,
      kind: NotificationKind.destination,
      highlight: 'Kawah Gunung Bromo',
      placeName: 'Kawah Gunung Bromo',
      placeLocation: 'Probolinggo, Jawa Timur',
      distanceLabel: '5.2 km',
      xpReward: 120,
    ),
    NotificationItem(
      id: '2',
      title: 'Event Dimulai: $eventTitle',
      message: 'Selesaikan event ekspedisi terbatas (sisa 02h : 22m) dan menangkan lencana emas!',
      timeAgo: '45 mnt yang lalu',
      category: NotificationCategory.destinasiEvent,
      isUnread: true,
      kind: NotificationKind.event,
      highlight: 'lencana emas',
      placeName: eventTitle,
      statLabel: '02h : 22m',
    ),
    const NotificationItem(
      id: '3',
      title: 'Pengikut Baru',
      message: 'Nadia Salsabila mulai mengikuti jejak petualanganmu. Lihat profilnya!',
      timeAgo: '2 jam yang lalu',
      category: NotificationCategory.sosialMedia,
      isUnread: true,
      kind: NotificationKind.follower,
      highlight: 'Nadia Salsabila',
      actorId: 'user-nadia',
      actorName: 'Nadia Salsabila',
      actorHandle: '@nadia_salsabila',
      actorLevel: 14,
      mutualInfo: 'Diikuti juga oleh Bayu Pradana & 2 lainnya',
    ),
    const NotificationItem(
      id: '4',
      title: 'Misi Waypoint Tercapai!',
      message: 'Kamu berhasil menyelesaikan check-in di Candi Borobudur (+300 XP didapatkan).',
      timeAgo: '5 jam yang lalu',
      category: NotificationCategory.misiXp,
      isUnread: false,
      kind: NotificationKind.mission,
      highlight: 'Candi Borobudur',
      destinationId: DestinationCatalog.candiBorobudurId,
      xpReward: 300,
      thumbnailPath: '/storage/destinations/borobudur-hd.jpg',
    ),
    const NotificationItem(
      id: '5',
      title: 'Rekomendasi Populer',
      message: 'Ranu Kumbolo sedang ramai dikunjungi oleh 1.8k penjelajah minggu ini.',
      timeAgo: '1 hari yang lalu',
      category: NotificationCategory.destinasiEvent,
      isUnread: false,
      kind: NotificationKind.destination,
      isYesterday: true,
      highlight: 'Ranu Kumbolo',
      destinationId: DestinationCatalog.ranuKumboloId,
      statLabel: '1.8k penjelajah minggu ini',
      thumbnailPath: '/storage/destinations/ranu-kumbolo-hd.jpg',
    ),
  ];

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

  void toggleFollowBack(String actorId) {
    ref.read(profileViewModelProvider.notifier).toggleFollow(actorId);
  }
}

final notificationViewModelProvider =
    NotifierProvider<NotificationViewModel, NotificationState>(
      NotificationViewModel.new,
    );
