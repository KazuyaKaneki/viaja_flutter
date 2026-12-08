import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/notifications/notification_redirect_handler.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_detail_sheet.dart';
import 'package:viaja_app/features/home/presentation/widgets/notification_list_widgets.dart';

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
      state.unreadCount > 0 ? 'Semua (${state.unreadCount})' : 'Semua',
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
              onBack: () => AppNav.maybePop(context),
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
              child: ResponsiveCenter(
                maxWidth: 760,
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
    final hasDirectTarget =
        (item.postId != null && item.postId!.isNotEmpty) ||
        (item.redirectUrl != null && item.redirectUrl!.isNotEmpty);
    if (item.kind == NotificationKind.general && hasDirectTarget) {
      NotificationRedirectHandler.handleNotificationItem(
        context,
        ref,
        item,
        popSheet: false,
      );
      return;
    }
    NotificationDetailSheet.show(
      context,
      notificationId: item.id,
      onPrimaryAction: () =>
          NotificationRedirectHandler.handleNotificationItem(context, ref, item),
    );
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
