import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class ContributorContentManagementSection extends StatelessWidget {
  final int activeDestinationsCount;
  final int activeEventsCount;
  final int activeMissionsCount;
  final VoidCallback onDestinationsTap;
  final VoidCallback onEventsTap;
  final VoidCallback onMissionsTap;

  const ContributorContentManagementSection({
    super.key,
    this.activeDestinationsCount = 18,
    this.activeEventsCount = 2,
    this.activeMissionsCount = 12,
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
              color: AppColors.brandBlue,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slateBorder),
            boxShadow: const [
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
                icon: Icons.landscape_rounded,
                iconColor: AppColors.brandBlue,
                iconBgColor: AppColors.brandBluePastel,
                title: 'Destinasi Saya',
                subtitle: 'Kelola, Edit info, & Hapus Rute',
                badgeText: '$activeDestinationsCount Aktif',
                badgeColor: AppColors.brandBluePastel,
                badgeTextColor: AppColors.brandBlue,
                onTap: onDestinationsTap,
              ),
              const Divider(
                height: 1,
                indent: 64,
                color: AppColors.slateDivider,
              ),
              _buildMenuItem(
                icon: Icons.groups_rounded,
                iconColor: AppColors.successGreenDark,
                iconBgColor: AppColors.successGreenPastel,
                title: 'Event & Ekspedisi Jelajah',
                subtitle: 'Kelola Babak, Clue & Hadiah Event',
                badgeText: '$activeEventsCount Berlangsung',
                badgeColor: AppColors.successGreenPastel,
                badgeTextColor: AppColors.successGreenText,
                onTap: onEventsTap,
              ),
              const Divider(
                height: 1,
                indent: 64,
                color: AppColors.slateDivider,
              ),
              _buildMenuItem(
                icon: Icons.emoji_events_rounded,
                iconColor: AppColors.rewardAmberDark,
                iconBgColor: AppColors.rewardAmberPastel,
                title: 'Misi & Tantangan Jelajah',
                subtitle: 'Verifikasi Penyelesaian Explorer',
                badgeText: '$activeMissionsCount Misi',
                badgeColor: AppColors.rewardAmberPastel,
                badgeTextColor: AppColors.rewardAmberDark,
                onTap: onMissionsTap,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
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
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextMuted,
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
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.slateTextLight,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
