import 'package:flutter/material.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';

class NotificationVisualStyle {
  final IconData icon;
  final Color color;
  final Color background;

  const NotificationVisualStyle({
    required this.icon,
    required this.color,
    required this.background,
  });

  factory NotificationVisualStyle.of(NotificationItem item) {
    return switch (item.kind) {
      NotificationKind.destination => const NotificationVisualStyle(
        icon: Icons.near_me_rounded,
        color: AppColors.buttonBlue,
        background: AppColors.skyBlueBadge,
      ),
      NotificationKind.event => const NotificationVisualStyle(
        icon: Icons.emoji_events_rounded,
        color: AppColors.buttonBlue,
        background: AppColors.skyBlueBadge,
      ),
      NotificationKind.follower => const NotificationVisualStyle(
        icon: Icons.person_add_rounded,
        color: AppColors.missionPurple,
        background: AppColors.missionPurplePastel,
      ),
      NotificationKind.mission => const NotificationVisualStyle(
        icon: Icons.stars_rounded,
        color: AppColors.rewardAmber,
        background: AppColors.rewardAmberPastel,
      ),
      NotificationKind.general => const NotificationVisualStyle(
        icon: Icons.notifications_rounded,
        color: AppColors.buttonBlue,
        background: AppColors.skyBlueBadge,
      ),
    };
  }
}

class NotificationHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;

  const NotificationHeader({
    super.key,
    required this.onBack,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(24, topPadding + 10, 24, 16),
      child: ResponsiveCenter(
        maxWidth: 760,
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
                child: FeedBackButton(onPressed: onBack),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Tooltip(
                  message: 'Tandai semua dibaca',
                  child: Material(
                    color: AppColors.cardWhite.withValues(alpha: 0.15),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onMarkAllRead,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.done_all_rounded,
                          color: AppColors.cardWhite,
                          size: 20,
                        ),
                      ),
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
}

class NotificationCategoryChips extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const NotificationCategoryChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: AppColors.cardWhite,
      child: ResponsiveCenter(
        maxWidth: 760,
        child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
        itemCount: labels.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return Material(
            color: isSelected ? AppColors.brandBlue : AppColors.cardWhite,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => onSelected(index),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandBlue
                        : AppColors.slateBorder,
                  ),
                ),
                child: Text(
                  labels[index],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.cardWhite
                        : AppColors.slateTextMuted,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}

class NotificationGroupTitle extends StatelessWidget {
  final String title;

  const NotificationGroupTitle({super.key, required this.title});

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

class NotificationGroupCard extends StatelessWidget {
  final List<NotificationItem> items;
  final ValueChanged<NotificationItem> onTap;

  const NotificationGroupCard({
    super.key,
    required this.items,
    required this.onTap,
  });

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
            NotificationTile(
              item: items[index],
              onTap: () => onTap(items[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class NotificationLeadingVisual extends StatelessWidget {
  final NotificationItem item;
  final double size;

  const NotificationLeadingVisual({
    super.key,
    required this.item,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final fromPerson =
        item.category == NotificationCategory.sosialMedia &&
        item.actorName != null;
    if (item.kind == NotificationKind.follower || fromPerson) {
      return NotificationActorAvatar(item: item, size: size);
    }
    final style = NotificationVisualStyle.of(item);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(style.icon, color: style.color, size: size * 0.5),
    );
  }
}

class NotificationActorAvatar extends StatelessWidget {
  final NotificationItem item;
  final double size;

  const NotificationActorAvatar({
    super.key,
    required this.item,
    this.size = 44,
  });

  String get _initials {
    final parts = (item.actorName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    return parts.map((part) => part[0].toUpperCase()).join();
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.missionPurplePastel,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: GoogleFonts.poppins(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: AppColors.missionPurple,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = item.actorAvatarPath;
    if (path == null) return _fallback();
    return ClipOval(
      child: Image(
        image: AppImagePath.provider(path) ?? AssetImage(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      ),
    );
  }
}

class NotificationMessageText extends StatelessWidget {
  final NotificationItem item;
  final TextStyle style;
  final int? maxLines;

  const NotificationMessageText({
    super.key,
    required this.item,
    required this.style,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final message = item.message;
    final highlight = item.highlight;
    final start = highlight == null || highlight.isEmpty
        ? -1
        : message.indexOf(highlight);
    if (start < 0) {
      return Text(
        message,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    }
    final end = start + highlight!.length;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: message.substring(0, start)),
          TextSpan(
            text: message.substring(start, end),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.brandBlue,
            ),
          ),
          TextSpan(text: message.substring(end)),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

class NotificationTile extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;

  const NotificationTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = NotificationVisualStyle.of(item);

    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey('notification-tile-${item.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NotificationLeadingVisual(item: item),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDarkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    NotificationMessageText(
                      item: item,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        height: 1.35,
                        color: AppColors.slateTextMedium,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(style.icon, size: 12, color: style.color),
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
                            key: ValueKey('notification-unread-${item.id}'),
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
        ),
      ),
    );
  }
}
