import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_detail_sheet.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_list_widgets.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';

class NotificationView extends ConsumerStatefulWidget {
  const NotificationView({super.key});

  @override
  ConsumerState<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends ConsumerState<NotificationView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(notificationViewModelProvider.notifier).refresh(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationViewModelProvider);
    final viewModel = ref.read(notificationViewModelProvider.notifier);
    final today = state.todayItems;
    final yesterday = state.yesterdayItems;
    final older = state.olderItems;

    final categories = [
      'Semua (${state.unreadCount})',
      'Destinasi & Event',
      'Sosial Media',
      'Misi & XP',
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.brandBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.cardWhite,
        body: Column(
          children: [
            NotificationHeader(
              onBack: () => Navigator.of(context).maybePop(),
              onMarkAllRead: () {
                if (state.unreadCount == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Semua notifikasi sudah dibaca.',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                    ),
                  );
                  return;
                }
                viewModel.markAllAsRead();
                FeedDialogs.showSuccess(
                  context: context,
                  title: 'Sukses',
                  message: 'Semua notifikasi telah ditandai sebagai dibaca.',
                  buttonText: 'Selesai',
                );
              },
            ),
            NotificationCategoryChips(
              labels: categories,
              selectedIndex: state.selectedCategoryIndex,
              onSelected: viewModel.selectCategory,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => viewModel.refresh(),
                child: today.isEmpty && yesterday.isEmpty && older.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 180, child: _EmptyNotifications()),
                        ],
                      )
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                      children: [
                        if (today.isNotEmpty) ...[
                          const NotificationGroupTitle(title: 'HARI INI'),
                          const SizedBox(height: 10),
                          NotificationGroupCard(
                            items: today,
                            onTap: (item) =>
                                _openNotification(context, ref, item),
                          ),
                        ],
                        if (yesterday.isNotEmpty) ...[
                          if (today.isNotEmpty) const SizedBox(height: 24),
                          const NotificationGroupTitle(title: 'KEMARIN'),
                          const SizedBox(height: 10),
                          NotificationGroupCard(
                            items: yesterday,
                            onTap: (item) =>
                                _openNotification(context, ref, item),
                          ),
                        ],
                        if (older.isNotEmpty) ...[
                          if (today.isNotEmpty || yesterday.isNotEmpty)
                            const SizedBox(height: 24),
                          const NotificationGroupTitle(title: 'LEBIH LAMA'),
                          const SizedBox(height: 10),
                          NotificationGroupCard(
                            items: older,
                            onTap: (item) =>
                                _openNotification(context, ref, item),
                          ),
                        ],
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openNotification(
    BuildContext context,
    WidgetRef ref,
    NotificationItem item,
  ) {
    ref.read(notificationViewModelProvider.notifier).markAsRead(item.id);
    NotificationDetailSheet.show(
      context,
      notificationId: item.id,
      onPrimaryAction: () => _navigateToRelated(context, ref, item),
    );
  }

  void _navigateToRelated(
    BuildContext context,
    WidgetRef ref,
    NotificationItem item,
  ) {
    final navigator = Navigator.of(context);
    switch (item.kind) {
      case NotificationKind.destination:
        final destinationId = item.destinationId;
        if (destinationId != null) {
          ref
              .read(explorationFocusDestinationProvider.notifier)
              .focus(destinationId);
        }
        ref.read(homeViewModelProvider.notifier).setNavIndex(1);
        navigator.popUntil((route) => route.isFirst);
      case NotificationKind.mission:
        ref.read(homeViewModelProvider.notifier).setNavIndex(2);
        navigator.popUntil((route) => route.isFirst);
      case NotificationKind.event:
        navigator.pop();
        openEventView(context);
      case NotificationKind.follower:
        navigator.pop();
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const FollowersView()),
        );
      case NotificationKind.general:
        navigator.pop();
    }
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_off_rounded,
              size: 44,
              color: AppColors.slateTextLight,
            ),
            const SizedBox(height: 10),
            Text(
              'Belum ada notifikasi di kategori ini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.slateTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
