import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FeedsNotificationsView extends ConsumerWidget {
  const FeedsNotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(
      feedsViewModelProvider.select((state) => state.notifications),
    );
    final today = notifications.where((item) => !item.isYesterday).toList();
    final yesterday = notifications.where((item) => item.isYesterday).toList();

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
            _NotificationHeader(onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  if (today.isNotEmpty) ...[
                    const _NotificationGroupTitle(title: 'HARI INI'),
                    const SizedBox(height: 10),
                    _NotificationGroup(items: today),
                  ],
                  if (yesterday.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const _NotificationGroupTitle(title: 'KEMARIN'),
                    const SizedBox(height: 10),
                    _NotificationGroup(items: yesterday),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _NotificationHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 16),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              'Notifikasi',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: AppColors.cardWhite,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onBack,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.navyDarkText,
                      size: 20,
                    ),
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
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: AppColors.slateTextMuted,
      ),
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  final List<FeedNotification> items;

  const _NotificationGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            _NotificationTile(item: items[index]),
          ],
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final FeedNotification item;

  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 0,
                  child: FeedAvatar(imagePath: item.avatarPath, size: 44),
                ),
                if (item.level != null)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.level!,
                        style: GoogleFonts.poppins(
                          fontSize: 8,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlueDark,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.3,
                      color: AppColors.navyDarkText,
                    ),
                    children: [
                      TextSpan(
                        text: item.actor,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (item.extraActor != null)
                        TextSpan(
                          text: item.extraActor,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                      TextSpan(
                        text: item.action.startsWith(':')
                            ? item.action
                            : ' ${item.action}',
                        style: const TextStyle(fontWeight: FontWeight.w400),
                      ),
                      if (item.destination != null)
                        TextSpan(
                          text: ' ${item.destination}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandBlue,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      _activityIcon(item.type),
                      size: 12,
                      color: _activityColor(item.type),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        item.timeAgo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ),
                    if (item.isUnread) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppColors.brandBlue,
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
            ClipOval(
              child: Image.asset(
                item.thumbnailPath!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.brandBluePastel,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.landscape_rounded,
                    color: AppColors.brandBlue,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ],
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
