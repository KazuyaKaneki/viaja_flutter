import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';

class NotificationVisualStyle {
  final IconData icon;
  final Color color;
  final Color background;
  final Color borderColor;

  const NotificationVisualStyle({
    required this.icon,
    required this.color,
    required this.background,
    required this.borderColor,
  });

  factory NotificationVisualStyle.of(NotificationItem item) {
    return switch (item.kind) {
      NotificationKind.mission => const NotificationVisualStyle(
        icon: Icons.flag_rounded,
        color: AppColors.briefingAmberText,
        background: AppColors.briefingAmberPillBg,
        borderColor: AppColors.rewardAmberBorder,
      ),
      NotificationKind.event => const NotificationVisualStyle(
        icon: Icons.explore_rounded,
        color: AppColors.coastalSkyDeep,
        background: AppColors.coastalSkyLight,
        borderColor: AppColors.coastalSkyBorder,
      ),
      NotificationKind.destination => const NotificationVisualStyle(
        icon: Icons.location_on_rounded,
        color: AppColors.coastalNavy,
        background: AppColors.coastalSkySoft,
        borderColor: AppColors.coastalSkyBorder,
      ),
      NotificationKind.follower => const NotificationVisualStyle(
        icon: Icons.person_add_rounded,
        color: AppColors.statMintText,
        background: AppColors.statMintPastel,
        borderColor: AppColors.journeyMintLight,
      ),
      NotificationKind.general =>
        item.category == NotificationCategory.sosialMedia
            ? const NotificationVisualStyle(
                icon: Icons.mail_rounded,
                color: Color(0xFFBE123C),
                background: Color(0xFFFFF1F2),
                borderColor: AppColors.homeFavRoseBorder,
              )
            : const NotificationVisualStyle(
                icon: Icons.notifications_rounded,
                color: AppColors.coastalSkyDeep,
                background: AppColors.coastalSkyLight,
                borderColor: AppColors.coastalSkyBorder,
              ),
    };
  }
}

class NotificationHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;
  final int unreadCount;

  const NotificationHeader({
    super.key,
    required this.onBack,
    required this.onMarkAllRead,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final subtitle = unreadCount > 0
        ? '$unreadCount belum dibaca'
        : 'Semua sudah dibaca';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 6, 20, 12),
      child: ResponsiveCenter(
        maxWidth: 760,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? context.cardBg.withValues(alpha: 0.9)
                    : AppColors.cardWhite,
                borderRadius: BorderRadius.circular(14),
                border: context.isDarkMode
                    ? Border.all(color: context.borderColor)
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0F172A),
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(14),
                  child: Center(
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: context.isDarkMode
                          ? context.textPrimary
                          : AppColors.coastalSkyDeep,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Notifikasi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.coastalSkyLight,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: 'Tandai semua dibaca',
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.cardBg.withValues(alpha: 0.9)
                      : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(99),
                  border: context.isDarkMode
                      ? Border.all(color: context.borderColor)
                      : null,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A0F172A),
                      offset: Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const ValueKey('notification-mark-all-read'),
                    onTap: onMarkAllRead,
                    borderRadius: BorderRadius.circular(99),
                    child: Opacity(
                      opacity: unreadCount == 0 ? 0.78 : 1.0,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: context.brandColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Tandai Dibaca',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.brandColor,
                              ),
                            ),
                          ],
                        ),
                      ),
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
    return SizedBox(
      height: 34,
      child: ResponsiveCenter(
        maxWidth: 760,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: labels.length,
          separatorBuilder: (context, index) => const SizedBox(width: 6),
          itemBuilder: (context, index) {
            final isSelected = index == selectedIndex;
            return Material(
              color: isSelected
                  ? (context.isDarkMode ? context.cardBg : AppColors.cardWhite)
                  : (context.isDarkMode
                        ? context.subtleBg.withValues(alpha: 0.75)
                        : const Color(0xCC025D94)),
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                onTap: () => onSelected(index),
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    border: isSelected
                        ? null
                        : Border.all(
                            color: const Color(0x4DFFFFFF),
                            width: 1,
                          ),
                  ),
                  child: Text(
                    labels[index],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected
                          ? AppColors.coastalSkyDeep
                          : AppColors.cardWhite,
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
  final Color? color;

  const NotificationGroupTitle({super.key, required this.title, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: color ?? AppColors.coastalNavy,
      ),
    );
  }
}

class NotificationGroupCard extends StatelessWidget {
  final List<NotificationItem> items;
  final ValueChanged<NotificationItem> onTap;
  final int tier;

  const NotificationGroupCard({
    super.key,
    required this.items,
    required this.onTap,
    this.tier = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final borderColor = isDark
        ? context.borderColor
        : (tier == 0 ? AppColors.coastalSkyBorder : AppColors.slateBorder);
    final dividerColor = isDark
        ? context.dividerColor
        : (tier == 0 ? AppColors.slateBorder : AppColors.slateDivider);
    final boxShadow = isDark
        ? null
        : switch (tier) {
            0 => const [
              BoxShadow(
                color: Color(0x1A0277BD),
                offset: Offset(0, 8),
                blurRadius: 20,
              ),
            ],
            1 => const [
              BoxShadow(
                color: Color(0x120F172A),
                offset: Offset(0, 6),
                blurRadius: 16,
              ),
            ],
            _ => null,
          };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0)
                Container(
                  height: 1,
                  width: double.infinity,
                  color: dividerColor,
                ),
              NotificationTile(
                item: items[index],
                onTap: () => onTap(items[index]),
              ),
            ],
          ],
        ),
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
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    if (item.kind == NotificationKind.follower) {
      return NotificationActorAvatar(item: item, size: size);
    }
    final isDark = context.isDarkMode;
    final style = NotificationVisualStyle.of(item);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? style.color.withValues(alpha: 0.16) : style.background,
        borderRadius: BorderRadius.circular(size * 14 / 42),
        border: Border.all(
          color: isDark ? style.color.withValues(alpha: 0.35) : style.borderColor,
          width: 1,
        ),
      ),
      child: Icon(style.icon, color: style.color, size: size * 20 / 42),
    );
  }
}

class NotificationActorAvatar extends StatelessWidget {
  final NotificationItem item;
  final double size;

  const NotificationActorAvatar({
    super.key,
    required this.item,
    this.size = 42,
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
    final initials = _initials;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.statMintPastel,
        borderRadius: BorderRadius.circular(size * 14 / 42),
        border: Border.all(color: AppColors.journeyMintLight, width: 1),
      ),
      child: initials.isEmpty
          ? Icon(
              Icons.person_rounded,
              size: size * 20 / 42,
              color: AppColors.statMintText,
            )
          : Text(
              initials,
              style: GoogleFonts.poppins(
                fontSize: size * 13 / 42,
                fontWeight: FontWeight.w700,
                color: AppColors.statMintText,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = item.actorAvatarPath;
    if (path == null) return _fallback();
    final radius = size * 14 / 42;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.journeyMintLight, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Image(
          image: AppImagePath.provider(path) ?? AssetImage(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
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
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: context.brandColor,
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
    final isDark = context.isDarkMode;
    final timeColor = item.isUnread
        ? context.brandColor
        : context.textSecondary;

    return Material(
      color: item.isUnread
          ? (isDark
                ? context.brandColor.withValues(alpha: 0.10)
                : AppColors.coastalSkySoft)
          : context.cardBg,
      child: InkWell(
        key: ValueKey('notification-tile-${item.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.isUnread)
                Container(
                  key: ValueKey('notification-unread-${item.id}'),
                  width: 3,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.brandColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
              else
                const SizedBox(width: 3, height: 42),
              const SizedBox(width: 12),
              NotificationLeadingVisual(item: item, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              height: 1.3,
                              fontWeight: item.isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        if (item.xpReward != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.rewardAmberDark.withValues(
                                      alpha: 0.18,
                                    )
                                  : AppColors.briefingAmberPillBg,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.rewardAmberDark.withValues(
                                        alpha: 0.4,
                                      )
                                    : AppColors.rewardAmberBorder,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '+${item.xpReward} XP',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.rewardAmber
                                    : AppColors.briefingAmberText,
                              ),
                            ),
                          ),
                        ] else if (item.timeAgo.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text(
                            item.timeAgo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: timeColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    NotificationMessageText(
                      item: item,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        height: 1.4,
                        color: context.textSecondary,
                      ),
                    ),
                    if (item.xpReward != null && item.timeAgo.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.timeAgo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: timeColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
