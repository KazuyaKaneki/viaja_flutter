import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ContributorContentManagementSection extends StatelessWidget {
  final int activeDestinationsCount;
  final int activeEventsCount;
  final int activeMissionsCount;
  final VoidCallback onDestinationsTap;
  final VoidCallback onEventsTap;
  final VoidCallback onMissionsTap;

  const ContributorContentManagementSection({
    super.key,
    this.activeDestinationsCount = 0,
    this.activeEventsCount = 0,
    this.activeMissionsCount = 0,
    required this.onDestinationsTap,
    required this.onEventsTap,
    required this.onMissionsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'MANAJEMEN KONTEN SAYA',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: context.brandColor,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
            boxShadow: context.isDarkMode
                ? null
                : const [
                    BoxShadow(
                      color: AppColors.shadowLight,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            children: [
              _buildMenuItem(
                context: context,
                icon: Icons.landscape_rounded,
                iconColor: context.brandColor,
                iconBgColor: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                title: 'Destinasi Saya',
                subtitle: 'Ajukan, perbarui & pantau ulasan',
                badgeText: '$activeDestinationsCount Aktif',
                badgeColor: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                badgeTextColor: context.brandColor,
                onTap: onDestinationsTap,
              ),
              Divider(
                height: 1,
                indent: 64,
                color: context.dividerColor,
              ),
              _buildMenuItem(
                context: context,
                icon: Icons.groups_rounded,
                iconColor: context.isDarkMode
                    ? AppColors.successGreen
                    : AppColors.successGreenDark,
                iconBgColor: context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.16)
                    : AppColors.successGreenPastel,
                title: 'Event & Ekspedisi Jelajah',
                subtitle: 'Pos kode, jadwal & peserta',
                badgeText: '$activeEventsCount Tayang',
                badgeColor: context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.16)
                    : AppColors.successGreenPastel,
                badgeTextColor: context.isDarkMode
                    ? AppColors.successGreen
                    : AppColors.successGreenText,
                onTap: onEventsTap,
              ),
              Divider(
                height: 1,
                indent: 64,
                color: context.dividerColor,
              ),
              _buildMenuItem(
                context: context,
                icon: Icons.emoji_events_rounded,
                iconColor: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
                iconBgColor: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
                title: 'Misi & Tantangan Jelajah',
                subtitle: 'Check-in GPS di destinasi',
                badgeText: '$activeMissionsCount Tayang',
                badgeColor: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
                badgeTextColor: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
                onTap: onMissionsTap,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required Color badgeTextColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: context.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
