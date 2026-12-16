import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.dividerColor),
        boxShadow: context.isDarkMode
            ? null
            : const [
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
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tampil di profil publik & leaderboard',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onViewAllTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: context.brandColor,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: context.brandColor,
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
                      ? _buildBadgeItem(context, badge: badges[i])
                      : (i == badges.length
                            ? _buildAddSlot(context)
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
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 13,
                        color: context.brandColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ubah Pilihan Lencana',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: context.brandColor,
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

  Widget _buildBadgeItem(BuildContext context, {required ProfileBadge badge}) {
    return InkWell(
      onTap: onBadgeTap != null ? () => onBadgeTap!(badge) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: _getBadgeBg(context, badge),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _getBadgeBorder(badge)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _getBadgeGradient(badge),
                boxShadow: context.isDarkMode
                    ? null
                    : const [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
              ),
              child: Icon(
                _getBadgeIcon(badge.iconKey),
                size: 20,
                color: AppColors.cardWhite,
              ),
            ),
            const SizedBox(height: 6),
            // Tinggi tiga baris, supaya semua kotak sama tinggi.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 39),
              child: Center(
                child: Text(
                  badge.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddSlot(BuildContext context) {
    return InkWell(
      onTap: onAddTap ?? onViewAllTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: context.subtleBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.dividerColor,
              ),
              child: Icon(
                Icons.add,
                size: 18,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambah',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: context.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _getBadgeGradient(ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeGradient(
      badge.iconKey,
      category: badge.category,
      isUnlocked: badge.isUnlocked,
    );
  }

  Color _getBadgeBg(BuildContext context, ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeBg(
      badge.iconKey,
      category: badge.category,
      isDarkMode: context.isDarkMode,
    );
  }

  Color _getBadgeBorder(ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeBorder(
      badge.iconKey,
      category: badge.category,
    );
  }

  IconData _getBadgeIcon(String key) {
    return BadgeVisualHelper.getBadgeIcon(key);
  }
}
