import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';

class NotificationState {
  final int selectedCategoryIndex;
  final List<NotificationItem> items;

  const NotificationState({
    this.selectedCategoryIndex = 0,
    required this.items,
  });

  List<NotificationItem> get filteredItems {
    if (selectedCategoryIndex == 0) return items;
    if (selectedCategoryIndex == 1) {
      return items
          .where((item) => item.category == NotificationCategory.destinasiEvent)
          .toList();
    }
    if (selectedCategoryIndex == 2) {
      return items
          .where((item) => item.category == NotificationCategory.sosialMedia)
          .toList();
    }
    if (selectedCategoryIndex == 3) {
      return items
          .where((item) => item.category == NotificationCategory.misiXp)
          .toList();
    }
    return items;
  }

  NotificationState copyWith({
    int? selectedCategoryIndex,
    List<NotificationItem>? items,
  }) {
    return NotificationState(
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
      items: items ?? this.items,
    );
  }
}

class NotificationViewModel extends Notifier<NotificationState> {
  @override
  NotificationState build() {
    return const NotificationState(
      items: [
        NotificationItem(
          id: '1',
          title: 'Destinasi Baru di Sekitarmu!',
          message:
              'Kawah Gunung Bromo berjarak hanya 5.2 km dari lokasimu. Ayo check-in dan klaim +120 XP!',
          timeAgo: '10 mnt yang lalu',
          category: NotificationCategory.destinasiEvent,
          isUnread: true,
        ),
        NotificationItem(
          id: '2',
          title: 'Event Dimulai: Perburuan Kunci Lawe',
          message:
              'Selesaikan event ekspedisi terbatas (sisa 02h : 22m) dan menangkan lencana emas!',
          timeAgo: '45 mnt yang lalu',
          category: NotificationCategory.destinasiEvent,
          isUnread: true,
        ),
        NotificationItem(
          id: '3',
          title: 'Pengikut Baru',
          message:
              'Nadia Salsabila mulai mengikuti jejak petualanganmu. Lihat profilnya!',
          timeAgo: '2 jam yang lalu',
          category: NotificationCategory.sosialMedia,
          isUnread: true,
        ),
        NotificationItem(
          id: '4',
          title: 'Misi Waypoint Tercapai!',
          message:
              'Kamu berhasil menyelesaikan check-in di Candi Borobudur (+300 XP didapatkan).',
          timeAgo: '5 jam yang lalu',
          category: NotificationCategory.misiXp,
          isUnread: false,
        ),
        NotificationItem(
          id: '5',
          title: 'Rekomendasi Populer',
          message:
              'Ranu Kumbolo sedang ramai dikunjungi oleh 1.8k penjelajah minggu ini.',
          timeAgo: '1 hari yang lalu',
          category: NotificationCategory.destinasiEvent,
          isUnread: false,
        ),
      ],
    );
  }

  void selectCategory(int index) {
    state = state.copyWith(selectedCategoryIndex: index);
  }
}

final notificationViewModelProvider =
    NotifierProvider<NotificationViewModel, NotificationState>(
        NotificationViewModel.new);
