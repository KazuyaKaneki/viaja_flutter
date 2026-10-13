import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileStatsCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback? onDestinationsTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onDistanceTap;
  final VoidCallback? onPhotosTap;
  final VoidCallback? onExpeditionTap;

  const ProfileStatsCard({
    super.key,
    required this.profile,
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
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.location_on_rounded,
                  iconColor: AppColors.brandBlue,
                  iconBg: AppColors.brandBluePastel,
                  value: profile.destinationsCount.toString(),
                  label: 'DESTINASI',
                  onTap: onDestinationsTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.groups_rounded,
                  iconColor: AppColors.missionPurple,
                  iconBg: AppColors.missionPurplePastel,
                  value: _formatFollowers(profile.followersCount),
                  label: 'PENGIKUT',
                  onTap: onFollowersTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.directions_walk_rounded,
                  iconColor: AppColors.infoCyanDark,
                  iconBg: AppColors.infoCyanPastel,
                  value: profile.distanceKm.toStringAsFixed(1),
                  unit: 'km',
                  label: 'JARAK',
                  onTap: onDistanceTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.camera_alt_rounded,
                  iconColor: AppColors.socialPink,
                  iconBg: AppColors.socialPinkPastel,
                  value: profile.photosCount.toString(),
                  label: 'FOTO',
                  onTap: onPhotosTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onExpeditionTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.pageBackgroundAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slateDivider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.explore_outlined,
                          size: 16,
                          color: AppColors.slateTextMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMedium,
                              ),
                              children: [
                                const TextSpan(text: 'Ekspedisi Aktif: '),
                                TextSpan(
                                  text: profile.activeExpeditionName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slateTextDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.statMintPastel,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.successGreenPastel,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.trending_up_rounded,
                          size: 12,
                          color: AppColors.statMintIcon,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+${profile.activeExpeditionKm} km',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.statMintText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String value,
    String? unit,
    required String label,
    VoidCallback? onTap,
  }) {
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: iconBg.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: iconBg.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBg,
            ),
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
                    color: AppColors.slateTextDark,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 2),
                  Text(
                    unit,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextMuted,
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
              color: AppColors.slateTextMuted,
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
