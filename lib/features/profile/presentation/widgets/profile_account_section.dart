import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/theme/theme_preference.dart';
import 'package:viaja_app/core/theme/theme_preference_provider.dart';

class ProfileAccountSection extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(themePreferenceProvider).value ?? AppThemePreference.system;
    return Column(
      children: [
        Container(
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
                context: context,
                icon: Icons.person_outline_rounded,
                title: 'Ubah Profil',
                onTap: onEditProfileTap,
              ),
              const SizedBox(height: 4),
              _buildMenuItem(
                context: context,
                icon: Icons.dark_mode_outlined,
                title: 'Tampilan',
                subtitle: pref.label,
                onTap: () => _showThemePicker(context, ref, pref),
              ),
              if (onContributorApplicationTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  context: context,
                  icon: Icons.volunteer_activism_outlined,
                  title: 'Ajukan sebagai Kontributor',
                  onTap: onContributorApplicationTap!,
                ),
              ],
              const SizedBox(height: 4),
              _buildMenuItem(
                context: context,
                icon: Icons.lock_outline_rounded,
                title: 'Ubah Kata Sandi',
                onTap: onChangePasswordTap,
              ),
              if (onReportIssueTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  context: context,
                  icon: Icons.flag_outlined,
                  title: 'Laporkan Masalah',
                  onTap: onReportIssueTap!,
                ),
              ],
              if (onDeleteAccountTap != null) ...[
                const SizedBox(height: 4),
                _buildMenuItem(
                  context: context,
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

  void _showThemePicker(BuildContext context, WidgetRef ref, AppThemePreference current) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(99))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Tampilan', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: scheme.onSurface)),
                ),
              ),
              for (final option in AppThemePreference.values)
                ListTile(
                  leading: Icon(
                    option == current ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: option == current ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  title: Text(option.label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                  subtitle: Text(option == AppThemePreference.system ? 'Ikuti pengaturan perangkat' : option == AppThemePreference.dark ? 'Nyaman di kondisi minim cahaya' : 'Tampilan terang', style: GoogleFonts.poppins(fontSize: 12)),
                  onTap: () {
                    ref.read(themePreferenceProvider.notifier).setPreference(option);
                    Navigator.of(ctx).pop();
                  },
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    bool isDestructive = false,
  }) {
    final isDark = context.isDarkMode;
    final iconColor = isDestructive ? AppColors.badgeRed : context.brandColor;
    final badgeBg = isDestructive
        ? AppColors.badgeRed.withValues(alpha: isDark ? 0.18 : 0.12)
        : (isDark
            ? context.brandColor.withValues(alpha: 0.16)
            : AppColors.brandBluePastel);
    final textColor = isDestructive ? AppColors.badgeRed : context.textPrimary;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: context.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
