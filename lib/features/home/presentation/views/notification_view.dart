import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/notifications/notification_redirect_handler.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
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
      'Destinasi',
      'Sosial',
      'Misi & XP',
    ];
    final groups = [
      if (today.isNotEmpty) ('HARI INI', today),
      if (yesterday.isNotEmpty) ('KEMARIN', yesterday),
      if (older.isNotEmpty) ('LEBIH LAMA', older),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: context.isDarkMode
            ? context.pageBg
            : AppColors.coastalPageBg,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: context.isDarkMode
                  ? [
                      const Color(0xFF0A2540),
                      const Color(0xFF0C2D4E),
                      const Color(0xFF0E1D33),
                      context.pageBg,
                      context.pageBg,
                    ]
                  : const [
                      AppColors.coastalSkyDeep,
                      AppColors.coastalSkyDeep,
                      AppColors.coastalSkyMid,
                      AppColors.coastalSkyLight,
                      AppColors.coastalPageBg,
                    ],
              stops: const [0.0, 0.20, 0.46, 0.74, 1.0],
            ),
          ),
          child: Column(
            children: [
              NotificationHeader(
                unreadCount: state.unreadCount,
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
                    child: groups.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                            children: const [_EmptyNotifications()],
                          )
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                            children: [
                              for (var i = 0; i < groups.length; i++) ...[
                                if (i > 0) const SizedBox(height: 14),
                                NotificationGroupTitle(
                                  title: groups[i].$1,
                                  color: i == 0
                                      ? AppColors.cardWhite
                                      : (i == 1
                                            ? (context.isDarkMode
                                                  ? context.textPrimary
                                                  : AppColors.coastalNavy)
                                            : context.textSecondary),
                                ),
                                const SizedBox(height: 6),
                                NotificationGroupCard(
                                  items: groups[i].$2,
                                  tier: i,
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
      ),
    );
  }

  void _openNotification(
    BuildContext context,
    WidgetRef ref,
    NotificationItem item,
  ) {
    ref.read(notificationViewModelProvider.notifier).markAsRead(item.id);
    final trimmedRedirect = item.redirectUrl?.trim() ?? '';
    final hasDirectTarget =
        (item.postId != null && item.postId!.isNotEmpty) ||
        (trimmedRedirect.isNotEmpty && trimmedRedirect != '/notifications');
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.isDarkMode
              ? context.borderColor
              : AppColors.coastalSkyBorder,
          width: 1,
        ),
        boxShadow: context.isDarkMode
            ? null
            : const [
                BoxShadow(
                  color: Color(0x1A0277BD),
                  offset: Offset(0, 8),
                  blurRadius: 20,
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.coastalSkyLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.isDarkMode
                    ? context.borderColor
                    : AppColors.coastalSkyBorder,
                width: 1,
              ),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 24,
              color: context.isDarkMode
                  ? context.brandColor
                  : AppColors.coastalSkyDeep,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Notifikasi',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Belum ada notifikasi di kategori ini.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.isDarkMode
                  ? context.textSecondary
                  : AppColors.streakBodyText,
            ),
          ),
        ],
      ),
    );
  }
}
