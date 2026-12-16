import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_share_links.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class DestinationsSummarySheet extends StatelessWidget {
  final List<VisitedDestinationItem> destinations;

  const DestinationsSummarySheet({super.key, required this.destinations});

  /// Completes with the destination the user tapped, if any.
  static Future<VisitedDestinationItem?> show(
    BuildContext context,
    List<VisitedDestinationItem> destinations,
  ) {
    return showViajaBottomSheet<VisitedDestinationItem>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) =>
          DestinationsSummarySheet(destinations: destinations),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Destinasi Dikunjungi',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              Text(
                '${destinations.length} total spot tercatat di paspor penjelajah',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: context.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: destinations.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada destinasi yang tercatat.',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: context.textMuted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: destinations.length,
                        separatorBuilder: (ctx, i) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = destinations[index];
                          return Material(
                            color: context.subtleBg,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.of(context).pop(item),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: context.dividerColor,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 52,
                                        height: 52,
                                        child: AppPathImage(
                                          path: item.imagePath,
                                          fit: BoxFit.cover,
                                          filterQuality: FilterQuality.high,
                                          fallback: Container(
                                            color: context.dividerColor,
                                            child: Icon(
                                              Icons.location_on,
                                              color: context.brandColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: context.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            item.region,
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: context.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Dikunjungi: ${item.date}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: context.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    CategoryChip(
                                      label: item.category,
                                      compact: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RankInfoSheet extends StatelessWidget {
  final UserProfile profile;

  const RankInfoSheet({super.key, required this.profile});

  static Future<void> show(BuildContext context, UserProfile profile) {
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => RankInfoSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Gelar & Reputasi',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
              ),
              child: Icon(
                Icons.military_tech_rounded,
                size: 36,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              profile.rankBadge,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Gelar kehormatan yang meningkat seiring capaian level, misi waypoint, dan check-in destinasi penjelajah di Viaja.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => AppNav.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class ProfileLevelDetailSheet extends StatelessWidget {
  final UserProfile profile;

  const ProfileLevelDetailSheet({super.key, required this.profile});

  static Future<void> show(BuildContext context, UserProfile profile) {
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ProfileLevelDetailSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.88;
    final xp = UserProgress.fromTotalXp(profile.xp ?? 0);
    final ratio = xp.nextLevelXp > 0
        ? (xp.currentXp / xp.nextLevelXp).clamp(0.0, 1.0)
        : 0.0;
    final pct = (ratio * 100).round();
    final remaining = (xp.nextLevelXp - xp.currentXp).clamp(0, xp.nextLevelXp);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: context.borderColor,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Rincian Level & Progres XP',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.subtleBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: context.isDarkMode
                                      ? context.brandColor.withValues(alpha: 0.16)
                                      : AppColors.brandBluePastel,
                                ),
                                child: Icon(
                                  Icons.explore_rounded,
                                  size: 28,
                                  color: context.brandColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.levelTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.isDarkMode
                                            ? context.brandColor.withValues(alpha: 0.16)
                                            : AppColors.brandBluePastel,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '${xp.currentXp} / ${xp.nextLevelXp} XP',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: context.isDarkMode
                                              ? context.brandColor
                                              : AppColors.brandBlueDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Progres Menuju Level ${xp.level + 1}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$pct%',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.brandColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: context.dividerColor,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                context.brandColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Kumpulkan $remaining XP lagi untuk naik ke Level ${xp.level + 1}!',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Cara Memperoleh XP',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildXpSourceTile(
                      context,
                      icon: Icons.location_on_rounded,
                      iconColor: context.brandColor,
                      iconBg: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      title: 'Check-in Waypoint & Spot',
                      reward: '+50 s/d +150 XP',
                      description:
                          'Verifikasi kehadiranmu di destinasi wisata via GPS presisi.',
                    ),
                    const SizedBox(height: 8),
                    _buildXpSourceTile(
                      context,
                      icon: Icons.flag_rounded,
                      iconColor: AppColors.streakOrange,
                      iconBg: context.isDarkMode
                          ? AppColors.streakOrange.withValues(alpha: 0.16)
                          : AppColors.streakOrangePastel,
                      title: 'Selesaikan Misi & Ekspedisi',
                      reward: '+200 s/d +500 XP',
                      description:
                          'Ikuti alur tantangan jalur pendakian dan destinasi bersejarah.',
                    ),
                    const SizedBox(height: 8),
                    _buildXpSourceTile(
                      context,
                      icon: Icons.add_photo_alternate_rounded,
                      iconColor: AppColors.socialPink,
                      iconBg: context.isDarkMode
                          ? AppColors.socialPink.withValues(alpha: 0.16)
                          : AppColors.socialPinkPastel,
                      title: 'Unggah Cerita Feeds & Foto',
                      reward: '+25 s/d +75 XP',
                      description:
                          'Bagikan dokumentasi petualangan aslimu kepada komunitas.',
                    ),
                    const SizedBox(height: 8),
                    _buildXpSourceTile(
                      context,
                      icon: Icons.military_tech_rounded,
                      iconColor: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberDark,
                      iconBg: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel,
                      title: 'Buka Lencana Koleksi',
                      reward: 'Bonus s/d +1.000 XP',
                      description:
                          'Klaim lencana langka setelah menuntaskan seluruh rute.',
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => AppNav.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandBlue,
                          foregroundColor: AppColors.cardWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Mengerti',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildXpSourceTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String reward,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.subtleBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        reward,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: iconColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileShareSheet extends StatelessWidget {
  final UserProfile profile;

  const ProfileShareSheet({super.key, required this.profile});

  static Future<void> show(BuildContext context, UserProfile profile) {
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ProfileShareSheet(profile: profile),
    );
  }

  Widget _buildAvatar(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) =>
            const Icon(Icons.person, size: 32, color: AppColors.cardWhite),
      );
    }
    return AppImagePath.image(
      path,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, stack) =>
          const Icon(Icons.person, size: 32, color: AppColors.cardWhite),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bagikan Profil Penjelajah',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              Text(
                'Kartu identitas dan reputasi petualangan digitalmu',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: context.textMuted,
                ),
              ),
              const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.brandBlue, AppColors.brandBlueDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowMedium,
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.explore_rounded,
                            size: 16,
                            color: AppColors.cardWhite,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'VIAJA PASSPORT',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.cardWhite,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite,
                            width: 2.5,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildAvatar(profile.avatarPath),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cardWhite,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '@${profile.username}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.brandBluePastel,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardWhite.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    profile.levelTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.cardWhite,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn(
                          label: 'Jarak',
                          value:
                              '${profile.distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.cardWhite.withValues(alpha: 0.25),
                        ),
                        _buildStatColumn(
                          label: 'Destinasi',
                          value: '${profile.destinationsCount}',
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.cardWhite.withValues(alpha: 0.25),
                        ),
                        _buildStatColumn(
                          label: 'Foto',
                          value: '${profile.photosCount}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID: VIAJA-${profile.username.toUpperCase()}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cardWhite,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Buka tautan profil untuk mengunjungi profil ini di Viaja.',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppColors.brandBluePastel,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text:
                          'Ikuti petualangan ${profile.name} di Viaja! ${AppShareLinks.userProfile(profile.username)}',
                    ),
                  );
                  AppNav.pop(context);
                  ProfileDialogs.showSuccess(
                    context: context,
                    title: 'Tautan Disalin',
                    message:
                        'Tautan profil @${profile.username} berhasil disalin ke clipboard.',
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(
                  'Salin Tautan Profil',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => AppNav.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: context.borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  static Widget _buildStatColumn({
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: AppColors.brandBluePastel,
          ),
        ),
      ],
    );
  }
}
