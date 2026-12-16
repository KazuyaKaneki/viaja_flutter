import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileStatsCard extends StatelessWidget {
  final int destinationsCount;
  final int followersCount;
  final double distanceKm;
  final int photosCount;
  final VoidCallback? onDestinationsTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onDistanceTap;
  final VoidCallback? onPhotosTap;
  final VoidCallback? onExpeditionTap;

  ProfileStatsCard({
    super.key,
    required UserProfile profile,
    this.onDestinationsTap,
    this.onFollowersTap,
    this.onDistanceTap,
    this.onPhotosTap,
    this.onExpeditionTap,
  }) : destinationsCount = profile.destinationsCount,
       followersCount = profile.followersCount,
       distanceKm = profile.distanceKm,
       photosCount = profile.photosCount;

  const ProfileStatsCard.values({
    super.key,
    required this.destinationsCount,
    required this.followersCount,
    required this.distanceKm,
    required this.photosCount,
    this.onDestinationsTap,
    this.onFollowersTap,
    this.onDistanceTap,
    this.onPhotosTap,
    this.onExpeditionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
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
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.location_on_rounded,
              iconColor: context.brandColor,
              iconBg: AppColors.brandBluePastel,
              value: destinationsCount.toString(),
              label: 'DESTINASI',
              onTap: onDestinationsTap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.groups_rounded,
              iconColor: AppColors.missionPurple,
              iconBg: AppColors.missionPurplePastel,
              value: _formatFollowers(followersCount),
              label: 'PENGIKUT',
              onTap: onFollowersTap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.directions_walk_rounded,
              iconColor: context.isDarkMode
                  ? AppColors.infoCyan
                  : AppColors.infoCyanDark,
              iconBg: AppColors.infoCyanPastel,
              value: distanceKm.toStringAsFixed(1),
              unit: 'km',
              label: 'JARAK',
              onTap: onDistanceTap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.camera_alt_rounded,
              iconColor: AppColors.socialPink,
              iconBg: AppColors.socialPinkPastel,
              value: photosCount.toString(),
              label: 'FOTO',
              onTap: onPhotosTap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String value,
    String? unit,
    required String label,
    VoidCallback? onTap,
  }) {
    final effectiveBg = context.isDarkMode
        ? iconColor.withValues(alpha: 0.16)
        : iconBg;
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? iconColor.withValues(alpha: 0.1)
            : iconBg.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.isDarkMode
              ? iconColor.withValues(alpha: 0.25)
              : iconBg.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(shape: BoxShape.circle, color: effectiveBg),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 2),
                  Text(
                    unit,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: content,
      );
    }
    return content;
  }

  String _formatFollowers(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
