import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class FeedBadgeRarityStyle {
  static Color background(FeedBadgeRarity rarity) {
    switch (rarity) {
      case FeedBadgeRarity.common:
        return AppColors.rarityCommonPastel;
      case FeedBadgeRarity.rare:
        return AppColors.rarityRarePastel;
      case FeedBadgeRarity.epic:
        return AppColors.rarityEpicPastel;
      case FeedBadgeRarity.legendary:
        return AppColors.rarityLegendaryPastel;
    }
  }

  static Color text(FeedBadgeRarity rarity) {
    switch (rarity) {
      case FeedBadgeRarity.common:
        return AppColors.rarityCommonText;
      case FeedBadgeRarity.rare:
        return AppColors.rarityRareText;
      case FeedBadgeRarity.epic:
        return AppColors.rarityEpicText;
      case FeedBadgeRarity.legendary:
        return AppColors.rarityLegendaryText;
    }
  }

  static Color accent(FeedBadgeRarity rarity) {
    switch (rarity) {
      case FeedBadgeRarity.common:
        return AppColors.rarityCommon;
      case FeedBadgeRarity.rare:
        return AppColors.rarityRare;
      case FeedBadgeRarity.epic:
        return AppColors.rarityEpic;
      case FeedBadgeRarity.legendary:
        return AppColors.rarityLegendary;
    }
  }

  static ViajaChip chip(
    FeedBadgeRarity rarity,
    String label, {
    double fontSize = 10,
  }) {
    return ViajaChip(
      label: label,
      backgroundColor: background(rarity),
      textColor: text(rarity),
      fontSize: fontSize,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      border: Border.all(color: accent(rarity), width: 0.8),
    );
  }
}

class FeedBadgeEmblem extends StatelessWidget {
  final FeedBadgeAttachment badge;
  final double size;

  const FeedBadgeEmblem({super.key, required this.badge, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: BadgeVisualHelper.getBadgeGradient(badge.iconKey),
        boxShadow: [
          BoxShadow(
            color: BadgeVisualHelper.getBadgeShadowColor(badge.iconKey),
            blurRadius: size / 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        BadgeVisualHelper.getBadgeIcon(badge.iconKey),
        size: size * 0.52,
        color: AppColors.cardWhite,
      ),
    );
  }
}

class FeedBadgeAttachmentCard extends StatelessWidget {
  final FeedBadgeAttachment badge;
  final bool isHero;
  final VoidCallback? onRemove;

  const FeedBadgeAttachmentCard({
    super.key,
    required this.badge,
    this.isHero = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return isHero ? _buildHero(context) : _buildCompact(context);
  }

  Widget _buildCompact(BuildContext context) {
    return Container(
      key: ValueKey('feed-badge-attachment-${badge.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.subtleBg
            : BadgeVisualHelper.getBadgeBg(badge.iconKey),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDarkMode
              ? context.borderColor
              : BadgeVisualHelper.getBadgeBorder(badge.iconKey),
        ),
      ),
      child: Row(
        children: [
          FeedBadgeEmblem(badge: badge, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LENCANA DIRAIH',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: context.textMuted,
                  ),
                ),
                Text(
                  badge.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                if (badge.progressLabel.isNotEmpty)
                  Text(
                    'Progres ${badge.progressLabel}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: context.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FeedBadgeRarityStyle.chip(badge.rarity, badge.rarityLabel),
          if (onRemove != null) ...[
            const SizedBox(width: 6),
            InkWell(
              key: const ValueKey('remove-feed-badge-button'),
              onTap: onRemove,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.photoOverlayDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      key: ValueKey('feed-badge-attachment-${badge.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.subtleBg
            : BadgeVisualHelper.getBadgeBg(badge.iconKey),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: context.isDarkMode
                ? context.borderColor
                : BadgeVisualHelper.getBadgeBorder(badge.iconKey),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FeedBadgeEmblem(badge: badge, size: 76),
          const SizedBox(height: 12),
          Text(
            'LENCANA DIRAIH',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            badge.displayName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          if (badge.location.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              badge.location,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: context.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              FeedBadgeRarityStyle.chip(badge.rarity, badge.rarityLabel),
              if (badge.progressLabel.isNotEmpty)
                ViajaChip(
                  icon: Icons.check_circle_rounded,
                  iconColor: AppColors.successGreen,
                  label: 'Progres ${badge.progressLabel}',
                  backgroundColor: context.cardBg,
                  textColor: context.textPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  border: Border.all(color: context.borderColor, width: 0.8),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
