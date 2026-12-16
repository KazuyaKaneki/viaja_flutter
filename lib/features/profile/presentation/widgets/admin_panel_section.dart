import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

/// Admin workspace replacing ContributorCreatorSection in Profile for `admin`
/// users: keeps all contributor creation shortcuts while surfacing the live
/// curation queue (destinations, events, and missions).
class AdminPanelSection extends StatelessWidget {
  final int pendingDestinationsCount;
  final int pendingEventsCount;
  final int pendingMissionsCount;
  final VoidCallback onAddDestination;
  final VoidCallback onCreateEvent;
  final VoidCallback onCreateMission;
  final VoidCallback onOpenDestinationQueue;
  final VoidCallback onOpenEventQueue;
  final VoidCallback onOpenMissionQueue;

  const AdminPanelSection({
    super.key,
    this.pendingDestinationsCount = 0,
    this.pendingEventsCount = 0,
    this.pendingMissionsCount = 0,
    required this.onAddDestination,
    required this.onCreateEvent,
    required this.onCreateMission,
    required this.onOpenDestinationQueue,
    required this.onOpenEventQueue,
    required this.onOpenMissionQueue,
  });

  int get totalPending =>
      pendingDestinationsCount + pendingEventsCount + pendingMissionsCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeroCard(),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'ANTREAN KURASI',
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
              _buildQueueRow(
                context: context,
                key: const ValueKey('admin-queue-destinations'),
                icon: Icons.verified_outlined,
                iconColor: context.brandColor,
                iconBg: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
                title: 'Kurasi Destinasi',
                subtitle: 'Tinjau pengajuan baru, ubah & hapus',
                count: pendingDestinationsCount,
                onTap: onOpenDestinationQueue,
              ),
              Divider(
                height: 1,
                indent: 64,
                color: context.dividerColor,
              ),
              _buildQueueRow(
                context: context,
                key: const ValueKey('admin-queue-events'),
                icon: Icons.event_available_rounded,
                iconColor: context.isDarkMode
                    ? AppColors.successGreen
                    : AppColors.successGreenDark,
                iconBg: context.isDarkMode
                    ? AppColors.successGreen.withValues(alpha: 0.16)
                    : AppColors.successGreenPastel,
                title: 'Kurasi Event',
                subtitle: 'Verifikasi jadwal, pos & hadiah',
                count: pendingEventsCount,
                onTap: onOpenEventQueue,
              ),
              Divider(
                height: 1,
                indent: 64,
                color: context.dividerColor,
              ),
              _buildQueueRow(
                context: context,
                key: const ValueKey('admin-queue-missions'),
                icon: Icons.flag_circle_rounded,
                iconColor: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
                iconBg: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
                title: 'Kurasi Misi',
                subtitle: 'Cek waypoint, radius & XP misi',
                count: pendingMissionsCount,
                onTap: onOpenMissionQueue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard() {
    final hasPending = totalPending > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PANEL ADMINISTRATOR',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.rewardAmber,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pusat Admin Viaja',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  'Admin',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildActionCard(
                    title: '+ Destinasi',
                    subtitle: 'Rute & Jalur',
                    icon: Icons.terrain_rounded,
                    iconColor: AppColors.brandBlueLight,
                    onTap: onAddDestination,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionCard(
                    title: '+ Buat Event',
                    subtitle: 'Berburu Kode',
                    icon: Icons.calendar_month_rounded,
                    iconColor: AppColors.infoCyan,
                    onTap: onCreateEvent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionCard(
                    title: '+ Misi',
                    subtitle: 'Tantangan',
                    icon: Icons.flag_rounded,
                    iconColor: AppColors.rewardAmber,
                    onTap: onCreateMission,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: hasPending
                ? const Color(0x2EF59E0B)
                : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const ValueKey('admin-hero-curation-banner'),
              onTap: onOpenDestinationQueue,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasPending
                        ? const Color(0x66FBBF24)
                        : Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasPending
                          ? Icons.notifications_active_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: hasPending
                          ? AppColors.goldPillText
                          : AppColors.successGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        hasPending
                            ? '$totalPending pengajuan menunggu kurasi'
                            : 'Semua antrean kurasi sudah bersih',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    Text(
                      'Tinjau',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: hasPending
                            ? AppColors.goldPillText
                            : AppColors.brandBlueLight,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: hasPending
                          ? AppColors.goldPillText
                          : AppColors.brandBlueLight,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQueueRow({
    required BuildContext context,
    required Key key,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required int count,
    required VoidCallback onTap,
  }) {
    final hasItems = count > 0;
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        key: key,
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
                  color: iconBg,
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
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: hasItems
                      ? (context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel)
                      : (context.isDarkMode
                            ? AppColors.successGreen.withValues(alpha: 0.16)
                            : AppColors.successGreenPastel),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count Menunggu',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: hasItems
                        ? (context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText)
                        : (context.isDarkMode
                              ? AppColors.successGreen
                              : AppColors.successGreenText),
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
