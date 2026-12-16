import 'package:flutter/material.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/notifications/notification_redirect_handler.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_post_detail_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FeedsNotificationsView extends ConsumerWidget {
  const FeedsNotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(
      feedsViewModelProvider.select((state) => state.notifications),
    );
    final today = notifications
        .where((item) => !item.isYesterday && !item.isOlder)
        .toList();
    final yesterday = notifications
        .where((item) => item.isYesterday && !item.isOlder)
        .toList();
    final older = notifications.where((item) => item.isOlder).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: context.cardBg,
        statusBarIconBrightness: context.isDarkMode
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: context.isDarkMode
            ? Brightness.dark
            : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: context.pageBg,
        body: Column(
          children: [
            _NotificationHeader(
              onBack: () => AppNav.maybePop(context),
              onMarkAllRead: () {
                final unreadCount = ref
                    .read(feedsViewModelProvider)
                    .notifications
                    .where((n) => n.isUnread)
                    .length;
                if (unreadCount == 0) {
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
                ref
                    .read(feedsViewModelProvider.notifier)
                    .markAllNotificationsAsRead();
                FeedDialogs.showSuccess(
                  context: context,
                  title: 'Sukses',
                  message: 'Semua notifikasi telah ditandai sebagai dibaca.',
                  buttonText: 'Selesai',
                );
              },
            ),
            Expanded(
              child: ResponsiveCenter(
                maxWidth: 720,
                child: RefreshIndicator(
                  onRefresh: () async {
                    await ref
                        .read(serverNotificationsProvider.notifier)
                        .refresh();
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: [
                      if (today.isNotEmpty) ...[
                        const _NotificationGroupTitle(title: 'Hari ini'),
                        const SizedBox(height: 10),
                        _NotificationGroup(
                          items: today,
                          onTap: (item) =>
                              _handleNotificationTap(context, ref, item),
                        ),
                      ],
                      if (yesterday.isNotEmpty) ...[
                        if (today.isNotEmpty) const SizedBox(height: 20),
                        const _NotificationGroupTitle(title: 'Kemarin'),
                        const SizedBox(height: 10),
                        _NotificationGroup(
                          items: yesterday,
                          onTap: (item) =>
                              _handleNotificationTap(context, ref, item),
                        ),
                      ],
                      if (older.isNotEmpty) ...[
                        if (today.isNotEmpty || yesterday.isNotEmpty)
                          const SizedBox(height: 20),
                        const _NotificationGroupTitle(title: 'Lebih lama'),
                        const SizedBox(height: 10),
                        _NotificationGroup(
                          items: older,
                          onTap: (item) =>
                              _handleNotificationTap(context, ref, item),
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

  void _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    FeedNotification item,
  ) {
    ref.read(feedsViewModelProvider.notifier).markNotificationAsRead(item.id);

    if (item.type == FeedNotificationType.like ||
        item.type == FeedNotificationType.share ||
        item.type == FeedNotificationType.comment ||
        item.type == FeedNotificationType.mention) {
      if (item.postId != null && item.postId!.isNotEmpty) {
        NotificationRedirectHandler.handleFeedNotification(context, ref, item);
        return;
      }
    }

    final feedsState = ref.read(feedsViewModelProvider);
    final posts = feedsState.posts;

    if (item.postId != null && item.postId!.isNotEmpty) {
      AppNav.push(
        context,
        AppRoutes.feedPost(item.postId!),
        builder: (_) => FeedPostDetailView(postId: item.postId!),
      );
      return;
    }

    FeedPost? matchingPost;
    if (item.destination != null && item.destination!.isNotEmpty) {
      final destLower = item.destination!.toLowerCase();
      matchingPost = posts.cast<FeedPost?>().firstWhere(
        (p) =>
            p!.location.toLowerCase().contains(destLower) ||
            p.title.toLowerCase().contains(destLower),
        orElse: () => null,
      );
    }

    if (matchingPost == null && item.thumbnailPath != null) {
      matchingPost = posts.cast<FeedPost?>().firstWhere(
        (p) => p!.allImages.contains(item.thumbnailPath),
        orElse: () => null,
      );
    }

    if (matchingPost != null) {
      final postId = matchingPost.id;
      AppNav.push(
        context,
        AppRoutes.feedPost(postId),
        builder: (_) => FeedPostDetailView(postId: postId),
      );
      return;
    }

    final users = feedsState.users;
    final actorLower = item.actor.toLowerCase();
    final matchingUser = users.cast<FeedUser?>().firstWhere(
      (u) =>
          u!.name.toLowerCase().contains(actorLower) ||
          actorLower.contains(u.name.toLowerCase()) ||
          (u.shortName != null &&
              actorLower.contains(u.shortName!.toLowerCase())),
      orElse: () => null,
    );

    if (matchingUser != null) {
      AppNav.push(
        context,
        AppRoutes.userProfile(matchingUser.id),
        builder: (_) => matchingUser.id == 'kamu'
            ? const ProfileMainView()
            : FeedOtherUserProfileView(userId: matchingUser.id),
      );
    }
  }
}

class _NotificationHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;

  const _NotificationHeader({
    required this.onBack,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border(bottom: BorderSide(color: context.dividerColor)),
      ),
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 14),
      child: ResponsiveCenter(
        maxWidth: 720,
        child: Row(
          children: [
            FeedBackButton(
              onPressed: onBack,
              backgroundColor: context.pageBg,
              iconColor: context.textPrimary,
              isCircle: true,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Notifikasi',
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            Material(
              color: context.isDarkMode
                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel.withValues(alpha: 0.7),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onMarkAllRead,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.done_all_rounded,
                    color: context.brandColor,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationGroupTitle extends StatelessWidget {
  final String title;

  const _NotificationGroupTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: context.textPrimary,
      ),
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  final List<FeedNotification> items;
  final ValueChanged<FeedNotification> onTap;

  const _NotificationGroup({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: context.dividerColor,
                indent: 68,
              ),
            _NotificationTile(
              item: items[index],
              onTap: () => onTap(items[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final FeedNotification item;
  final VoidCallback onTap;

  const _NotificationTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unreadBg = context.isDarkMode
        ? AppColors.brandBlue.withValues(alpha: 0.10)
        : const Color(0xFFF0F7FF);
    final tileBg = item.isUnread ? unreadBg : context.cardBg;
    final destColor = context.isDarkMode
        ? context.brandColor
        : AppColors.brandBlueDark;

    return Material(
      color: tileBg,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FeedAvatar(imagePath: item.avatarPath, size: 42),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 19,
                        height: 19,
                        decoration: BoxDecoration(
                          color: _activityColor(item.type),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: tileBg,
                            width: 1.8,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          _activityIcon(item.type),
                          size: 10.5,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.level != null) ...[
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.actor,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? AppColors.brandBlue.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.level!,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: destColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.35,
                            color: context.textPrimary,
                          ),
                          children: [
                            if (item.extraActor != null)
                              TextSpan(
                                text: item.extraActor!.trimLeft(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            TextSpan(
                              text: item.action,
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            if (item.destination != null)
                              TextSpan(
                                text: ' ${item.destination}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: destColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ] else
                      RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.35,
                            color: context.textPrimary,
                          ),
                          children: [
                            TextSpan(
                              text: item.actor,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (item.extraActor != null)
                              TextSpan(
                                text: item.extraActor,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            TextSpan(
                              text: item.action.startsWith(':')
                                  ? item.action
                                  : ' ${item.action}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            if (item.destination != null)
                              TextSpan(
                                text: ' ${item.destination}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: destColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.timeAgo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              color: context.textMuted,
                            ),
                          ),
                        ),
                        if (item.isUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: context.brandColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (item.thumbnailPath != null) ...[
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image(
                    image:
                        AppImagePath.provider(item.thumbnailPath!) ??
                        AssetImage(item.thumbnailPath!),
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.brandBlue.withValues(alpha: 0.16)
                            : AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.landscape_rounded,
                        color: context.brandColor,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _activityIcon(FeedNotificationType type) => switch (type) {
    FeedNotificationType.like => Icons.favorite_rounded,
    FeedNotificationType.comment => Icons.chat_bubble_rounded,
    FeedNotificationType.share => Icons.repeat_rounded,
    FeedNotificationType.mention => Icons.alternate_email_rounded,
  };

  Color _activityColor(FeedNotificationType type) => switch (type) {
    FeedNotificationType.like => AppColors.socialPink,
    FeedNotificationType.comment => AppColors.brandBlue,
    FeedNotificationType.share => AppColors.successGreen,
    FeedNotificationType.mention => AppColors.missionPurple,
  };
}
