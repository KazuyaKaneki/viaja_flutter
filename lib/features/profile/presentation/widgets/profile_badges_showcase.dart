import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileBadgesShowcase extends StatelessWidget {
  final List<ProfileBadge> badges;
  final VoidCallback onViewAllTap;
  final ValueChanged<ProfileBadge>? onBadgeTap;
  final VoidCallback? onAddTap;

  const ProfileBadgesShowcase({
    super.key,
    required this.badges,
    required this.onViewAllTap,
    this.onBadgeTap,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateDivider),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lencana Terpilih',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tampil di profil publik & leaderboard',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'Top 3%',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onViewAllTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: AppColors.brandBlue,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: i < badges.length
                      ? _buildBadgeItem(badge: badges[i])
                      : (i == badges.length
                          ? _buildAddSlot()
                          : const SizedBox()),
                ),
              ],
            ],
          ),
          if (badges.length >= 4 && onAddTap != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onAddTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 13,
                        color: AppColors.brandBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ubah Pilihan Lencana',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadgeItem({required ProfileBadge badge}) {
    return InkWell(
      onTap: onBadgeTap != null ? () => onBadgeTap!(badge) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: _getBadgeBg(badge),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getBadgeBorder(badge),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _getBadgeGradient(badge),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(_getBadgeIcon(badge.iconKey), size: 20, color: AppColors.cardWhite),
            ),
            const SizedBox(height: 6),
            Text(
              badge.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.slateTextMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddSlot() {
    return InkWell(
      onTap: onAddTap ?? onViewAllTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.pageBackgroundAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.slateBorder,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.slateDivider,
              ),
              child: const Icon(
                Icons.add,
                size: 18,
                color: AppColors.slateTextLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambah',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.slateTextLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _getBadgeGradient(ProfileBadge badge) {
    switch (badge.category) {
      case BadgeCategory.rareAndEvent:
        if (badge.iconKey == 'ice') {
          return const LinearGradient(colors: [AppColors.infoCyan, AppColors.brandBlue]);
        }
        if (badge.iconKey == 'pin') {
          return const LinearGradient(colors: [AppColors.missionPurple, AppColors.brandBlue]);
        }
        return const LinearGradient(colors: [AppColors.tierGoldStart, AppColors.rewardAmber]);
      case BadgeCategory.unesco:
        return const LinearGradient(colors: [AppColors.successGreen, AppColors.successGreenDark]);
      case BadgeCategory.volcanic:
        return const LinearGradient(colors: [AppColors.streakOrange, AppColors.badgeRed]);
      case BadgeCategory.marine:
        return const LinearGradient(colors: [AppColors.infoCyan, AppColors.brandBlue]);
      case BadgeCategory.all:
        return const LinearGradient(colors: [AppColors.brandBlueLight, AppColors.brandBlue]);
    }
  }

  Color _getBadgeBg(ProfileBadge badge) {
    if (badge.iconKey == 'ice') {
      return AppColors.infoCyanPastel.withValues(alpha: 0.4);
    }
    if (badge.iconKey == 'pin') {
      return AppColors.missionPurplePastel.withValues(alpha: 0.4);
    }
    return AppColors.rewardAmberPastel.withValues(alpha: 0.3);
  }

  Color _getBadgeBorder(ProfileBadge badge) {
    if (badge.iconKey == 'ice') {
      return AppColors.infoCyan.withValues(alpha: 0.4);
    }
    if (badge.iconKey == 'pin') {
      return AppColors.missionPurple.withValues(alpha: 0.3);
    }
    return AppColors.rewardAmberBorder.withValues(alpha: 0.5);
  }

  IconData _getBadgeIcon(String key) {
    switch (key) {
      case 'star':
        return Icons.star_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'pin':
        return Icons.location_on_rounded;
      case 'leaf':
        return Icons.eco_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'mountain':
        return Icons.terrain_rounded;
      case 'water':
        return Icons.waves_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }
}
