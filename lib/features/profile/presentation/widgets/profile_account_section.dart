import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class ProfileAccountSection extends StatelessWidget {
  final VoidCallback onEditProfileTap;
  final VoidCallback? onContributorApplicationTap;
  final VoidCallback onChangePasswordTap;
  final VoidCallback? onReportIssueTap;
  final VoidCallback? onDeleteAccountTap;
  final VoidCallback onLogoutTap;

  const ProfileAccountSection({
    super.key,
    required this.onEditProfileTap,
    this.onContributorApplicationTap,
    required this.onChangePasswordTap,
    this.onReportIssueTap,
    this.onDeleteAccountTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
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
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'AKUN',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
              _buildMenuItem(
                icon: Icons.person_outline_rounded,
                title: 'Ubah Profil',
                onTap: onEditProfileTap,
              ),
              if (onContributorApplicationTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'Ajukan sebagai Kontributor',
                  onTap: onContributorApplicationTap!,
                ),
              ],
              const SizedBox(height: 4),
              _buildMenuItem(
                icon: Icons.lock_outline_rounded,
                title: 'Ubah Kata Sandi',
                onTap: onChangePasswordTap,
              ),
              if (onReportIssueTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  icon: Icons.flag_outlined,
                  title: 'Laporkan Masalah',
                  onTap: onReportIssueTap!,
                ),
              ],
              if (onDeleteAccountTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  icon: Icons.delete_outline_rounded,
                  title: 'Hapus Akun',
                  onTap: onDeleteAccountTap!,
                  isDestructive: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: onLogoutTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.socialPinkPastel.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.socialPink.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.logout_rounded,
                  size: 18,
                  color: AppColors.badgeRed,
                ),
                const SizedBox(width: 8),
                Text(
                  'Keluar dari Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.badgeRed,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Versi 1.1.1 • Viaja!',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.slateTextLight,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final iconColor = isDestructive ? AppColors.badgeRed : AppColors.brandBlue;
    final badgeBg = isDestructive
        ? AppColors.socialPinkPastel.withValues(alpha: 0.5)
        : AppColors.brandBluePastel;
    final textColor = isDestructive
        ? AppColors.badgeRed
        : AppColors.slateTextMedium;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: badgeBg),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.slateTextLight,
            ),
          ],
        ),
      ),
    );
  }
}
