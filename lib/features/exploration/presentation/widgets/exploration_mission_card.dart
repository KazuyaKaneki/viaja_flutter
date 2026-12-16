import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationMissionCard extends StatelessWidget {
  final ExplorationMission mission;
  final bool isAtLocation;
  final bool isCompleted;
  final bool compact;
  final VoidCallback? onSharePost;

  const ExplorationMissionCard({
    super.key,
    required this.mission,
    required this.isAtLocation,
    this.isCompleted = false,
    this.compact = false,
    this.onSharePost,
  });

  Widget _withCompactBadge(Widget card, Color ring) {
    if (!compact) return card;
    return Stack(
      children: [
        card,
        Positioned(
          top: 8,
          right: 12,
          child: Tooltip(
            message: mission.linkedBadge != null
                ? 'Lencana ${badge.fullName}'
                : 'Cap Paspor Misi',
            child: MissionBadgeMedallion(
              key: const ValueKey('mission-card-badge-compact'),
              badge: badge,
              size: 32,
              ringColor: ring,
            ),
          ),
        ),
      ],
    );
  }

  Widget _leadChipSlot(Widget chip) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: chip,
      ),
    );
  }

  Widget _xpChipSlot(Widget chip) {
    if (!compact) return chip;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [chip, const SizedBox(width: 36)],
    );
  }

  static String formatXp(int xp) {
    final raw = xp.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  static String formatDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0 && minutes > 0) {
      return '±${hours}j ${minutes}m';
    }
    if (hours > 0) {
      return '±${hours}j';
    }
    return '±${minutes}m';
  }

  MissionBadgeReward get badge {
    final linked = mission.linkedBadge;
    if (linked != null) {
      return MissionBadgeReward(
        id: linked.id,
        name: linked.name,
        subtitle: linked.description.isNotEmpty
            ? linked.description
            : 'Lencana Misi',
        iconKey: 'star',
        rarity: MissionBadgeCatalog.rarityForXp(
          linked.xpReward > 0 ? linked.xpReward : mission.xpReward,
        ),
      );
    }
    return MissionBadgeCatalog.forMission(
      missionId: mission.id,
      title: mission.title,
      xpReward: mission.xpReward,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return _withCompactBadge(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? AppColors.successGreen.withValues(alpha: 0.14)
                : AppColors.successGreenPastel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.successGreen.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _leadChipSlot(
                    ViajaChip(
                      icon: Icons.check_circle_rounded,
                      label: 'Misi Tuntas',
                      backgroundColor: AppColors.successGreen,
                      textColor: AppColors.cardWhite,
                      fontSize: 10,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                  ),
                  _xpChipSlot(
                    ViajaChip(
                      label: '+${formatXp(mission.xpReward)} XP',
                      backgroundColor: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel,
                      textColor: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberText,
                      fontSize: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                mission.title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${mission.waypointCount} waypoint · Selesai · Hadiah sudah diklaim',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.textSecondary,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 10),
                MissionBadgeStrip(badge: badge, isEarned: true),
                if (onSharePost != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const ValueKey('mission-card-share-post-button'),
                      onPressed: onSharePost,
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: Text(
                        'Bagikan Postingan',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.isDarkMode
                            ? const Color(0xFF4ADE80)
                            : AppColors.successGreenDark,
                        backgroundColor: context.cardBg,
                        side: BorderSide(
                          color: AppColors.successGreen.withValues(alpha: 0.45),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        context.isDarkMode
            ? AppColors.successGreen.withValues(alpha: 0.22)
            : AppColors.successGreenPastel,
      );
    }

    final xpLabel = '+${formatXp(mission.xpReward)} XP';
    final subtitleText = [
      '${mission.waypointCount} waypoint',
      formatDuration(mission.durationMinutes),
      if (mission.difficulty.trim().isNotEmpty) mission.difficulty.trim(),
    ].join(' · ');

    return _withCompactBadge(
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppColors.destinationMissionGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _leadChipSlot(
                  ViajaChip(
                    icon: Icons.flag_rounded,
                    label: 'MISI TERSEDIA',
                    backgroundColor: AppColors.cardWhite.withValues(alpha: 0.2),
                    textColor: AppColors.cardWhite,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                ),
                _xpChipSlot(
                  ViajaChip(
                    label: xpLabel,
                    backgroundColor: AppColors.cardWhite.withValues(
                      alpha: 0.25,
                    ),
                    textColor: AppColors.cardWhite,
                    fontSize: 11,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              mission.title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitleText,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.cardWhite.withValues(alpha: 0.85),
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 10),
              if (mission.linkedBadge != null)
                MissionBadgeStrip(badge: badge, isEarned: false)
              else
                _buildPassportStampStrip(),
            ],
            if (!isAtLocation) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: AppColors.rewardAmber,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Terbuka setelah check-in di lokasi',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (compact) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF86EFAC),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Misi terbuka — siap dimulai sekarang',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      AppColors.cardWhite,
    );
  }

  Widget _buildPassportStampStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.cardWhite.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          MissionBadgeMedallion(
            badge: badge,
            size: 28,
            ringColor: AppColors.cardWhite,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CAP PASPOR MISI',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite.withValues(alpha: 0.8),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Tercatat di Riwayat Misi · ${mission.title}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
