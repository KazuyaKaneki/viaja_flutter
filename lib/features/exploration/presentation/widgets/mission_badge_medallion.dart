import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class MissionBadgeColors {
  const MissionBadgeColors._();

  static (Color background, Color text) rarity(
    MissionBadgeRarity rarity, {
    bool isDark = false,
  }) {
    switch (rarity) {
      case MissionBadgeRarity.common:
        return isDark
            ? (AppColors.rarityCommonText.withValues(alpha: 0.22), const Color(0xFF94A3B8))
            : (AppColors.rarityCommonPastel, AppColors.rarityCommonText);
      case MissionBadgeRarity.rare:
        return isDark
            ? (AppColors.rarityRareText.withValues(alpha: 0.22), const Color(0xFF38BDF8))
            : (AppColors.rarityRarePastel, AppColors.rarityRareText);
      case MissionBadgeRarity.epic:
        return isDark
            ? (AppColors.rarityEpicText.withValues(alpha: 0.22), const Color(0xFFC084FC))
            : (AppColors.rarityEpicPastel, AppColors.rarityEpicText);
      case MissionBadgeRarity.legendary:
        return isDark
            ? (AppColors.rarityLegendaryText.withValues(alpha: 0.22), const Color(0xFFFBBF24))
            : (AppColors.rarityLegendaryPastel, AppColors.rarityLegendaryText);
    }
  }
}

class MissionBadgeMedallion extends StatelessWidget {
  final MissionBadgeReward badge;
  final double size;
  final bool isEarned;
  final Color? ringColor;

  const MissionBadgeMedallion({
    super.key,
    required this.badge,
    this.size = 40,
    this.isEarned = true,
    this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRingColor = ringColor ?? context.cardBg;
    return Semantics(
      label: 'Lencana ${badge.fullName}',
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.07),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: effectiveRingColor,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: BadgeVisualHelper.getBadgeGradient(
              badge.iconKey,
              isUnlocked: isEarned,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            isEarned
                ? BadgeVisualHelper.getBadgeIcon(badge.iconKey)
                : Icons.lock_rounded,
            size: size * 0.46,
            color: AppColors.cardWhite,
          ),
        ),
      ),
    );
  }
}

class MissionBadgeRarityPill extends StatelessWidget {
  final MissionBadgeRarity rarity;
  final String label;

  const MissionBadgeRarityPill({
    super.key,
    required this.rarity,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final (background, text) =
        MissionBadgeColors.rarity(rarity, isDark: context.isDarkMode);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }
}

class MissionBadgeStrip extends StatelessWidget {
  final MissionBadgeReward badge;
  final bool isEarned;

  const MissionBadgeStrip({
    super.key,
    required this.badge,
    required this.isEarned,
  });

  @override
  Widget build(BuildContext context) {
    final onLight = isEarned;
    return Container(
      key: const ValueKey('mission-card-badge'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      decoration: BoxDecoration(
        color: onLight
            ? context.cardBg
            : AppColors.cardWhite.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: onLight
              ? AppColors.successGreen.withValues(alpha: 0.25)
              : AppColors.cardWhite.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          MissionBadgeMedallion(
            badge: badge,
            size: 38,
            ringColor: onLight
                ? (context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.20)
                    : AppColors.successGreenPastel)
                : AppColors.cardWhite,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEarned ? 'LENCANA DIRAIH' : 'LENCANA YANG DIPEROLEH',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w700,
                    color: onLight
                        ? (context.isDarkMode
                            ? const Color(0xFF4ADE80)
                            : AppColors.successGreenText)
                        : AppColors.cardWhite.withValues(alpha: 0.8),
                  ),
                ),
                Text(
                  badge.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: onLight ? context.textPrimary : AppColors.cardWhite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MissionBadgeRarityPill(
            rarity: badge.rarity,
            label: badge.rarityLabel,
          ),
        ],
      ),
    );
  }
}
