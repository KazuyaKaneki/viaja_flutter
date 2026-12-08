import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_badge_providers.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class BadgeDetailSheet extends StatelessWidget {
  final ProfileBadge badge;

  const BadgeDetailSheet({super.key, required this.badge});

  static Future<void> show(BuildContext context, ProfileBadge badge) {
    return showModalBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => BadgeDetailSheet(badge: badge),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.90;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.slateBorder,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryBg(badge.category),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _getCategoryBorder(badge.category),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getCategoryIcon(badge.category),
                            size: 13,
                            color: _getCategoryText(badge.category),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _getCategoryLabel(badge.category),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _getCategoryText(badge.category),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => AppNav.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.slateTextMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _getEmblemGradient(badge),
                      boxShadow: [
                        BoxShadow(
                          color: _getEmblemShadowColor(badge),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _getBadgeIcon(badge.iconKey),
                      size: 46,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badge.isNew
                          ? AppColors.streakOrange
                          : badge.isUnlocked
                          ? AppColors.successGreen
                          : AppColors.slateTextMuted,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          badge.isNew
                              ? Icons.auto_awesome_rounded
                              : badge.isUnlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_rounded,
                          size: 12,
                          color: AppColors.cardWhite,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          badge.isNew
                              ? 'Baru Selesai!'
                              : badge.isUnlocked
                              ? 'Terbuka'
                              : 'Terkunci',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                badge.name,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 13,
                    color: AppColors.brandBlue,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      badge.location,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  badge.description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextMedium,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badge.isUnlocked
                      ? AppColors.rewardAmberPastel
                      : AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: badge.isUnlocked
                        ? AppColors.rewardAmberBorder
                        : AppColors.slateBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 15,
                      color: badge.isUnlocked
                          ? AppColors.rewardAmberText
                          : AppColors.slateTextMuted,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      badge.isUnlocked
                          ? '+${badge.xpReward} XP Diklaim'
                          : '+${badge.xpReward} XP Tersedia',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: badge.isUnlocked
                            ? AppColors.rewardAmberText
                            : AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildStatBox(
                      title: 'Tingkat Kesulitan',
                      icon: Icons.local_fire_department_rounded,
                      value: _getDifficultyLabel(badge.difficulty),
                      subtitleWidget: Row(
                        children: [
                          for (int i = 0; i < 3; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 3),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: i < _getDifficultyLevel(badge.difficulty)
                                    ? AppColors.streakOrange
                                    : AppColors.slateBorder,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatBox(
                      title: 'Tanggal Selesai',
                      icon: Icons.event_rounded,
                      value: badge.completionDate == '-'
                          ? 'Belum Selesai'
                          : badge.completionDate,
                      subtitleWidget: Text(
                        badge.isUnlocked ? 'Terverifikasi' : 'Terkunci',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: badge.isUnlocked
                              ? AppColors.successGreenText
                              : AppColors.slateTextLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildStatBox(
                      title: 'Penakluk Lencana',
                      icon: Icons.groups_rounded,
                      value: '${badge.collectorsCount} Penjelajah',
                      badgeText: '${badge.collectorsRatio}%',
                      subtitleWidget: Row(
                        children: [
                          for (final init in badge.collectorInitials)
                            _buildAvatarCircle(init, _getCollectorColor(init)),
                          const SizedBox(width: 4),
                          if (badge.collectorsCount > 0)
                            Text(
                              '+${badge.collectorsCount}',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatBox(
                      title: 'Validasi Sistem',
                      icon: Icons.verified_rounded,
                      value: badge.isUnlocked
                          ? 'Terverifikasi'
                          : 'Belum diraih',
                      valueColor: badge.isUnlocked
                          ? AppColors.successGreenText
                          : AppColors.slateTextMuted,
                      subtitleWidget: Text(
                        badge.verificationMethod,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pageBackgroundAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.slateDivider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(
                          Icons.checklist_rounded,
                          size: 16,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Syarat Perolehan Lencana',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badge.isUnlocked
                                ? AppColors.successGreenPastel
                                : AppColors.slateDivider,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_requirementCount(badge)} Selesai',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: badge.isUnlocked
                                  ? AppColors.successGreenText
                                  : AppColors.slateTextMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final req in badge.requirements)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              req.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 14,
                              color: req.isCompleted
                                  ? AppColors.successGreen
                                  : AppColors.slateTextLight,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                req.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: req.isCompleted
                                      ? AppColors.slateTextMedium
                                      : AppColors.slateTextLight,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (badge.isUnlocked) ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    key: const ValueKey('badge-share-to-feeds-button'),
                    onPressed: () => _shareToFeeds(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandBlue,
                      side: const BorderSide(color: AppColors.brandBlue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(
                      'Bagikan ke Feeds',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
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
                    'Tutup Detail',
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

  void _shareToFeeds(BuildContext context) {
    final args = FeedCreatePostArgs(
      initialBadge: feedBadgeFromProfileBadge(badge),
      initialCaption:
          'Baru saja meraih lencana ${badge.name} bersama Viaja!',
    );
    AppNav.pop(context);
    AppNav.push(
      context,
      AppRoutes.feedCreate,
      extra: args,
      builder: (_) => FeedCreatePostView(
        initialBadge: args.initialBadge,
        initialCaption: args.initialCaption,
      ),
    );
  }

  Widget _buildStatBox({
    required String title,
    required IconData icon,
    required String value,
    Color? valueColor,
    String? badgeText,
    Widget? subtitleWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pageBackgroundAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slateDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 13, color: AppColors.slateTextLight),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ),
              if (badgeText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlueDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.slateTextDark,
            ),
          ),
          if (subtitleWidget != null) ...[
            const SizedBox(height: 4),
            subtitleWidget,
          ],
        ],
      ),
    );
  }

  Widget _buildAvatarCircle(String label, Color color) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.2),
        border: Border.all(color: AppColors.cardWhite, width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Color _getCollectorColor(String init) {
    switch (init.toUpperCase()) {
      case 'R':
      case 'B':
        return AppColors.brandBlue;
      case 'A':
      case 'S':
        return AppColors.missionPurple;
      case 'Y':
      case 'D':
        return AppColors.streakOrange;
      default:
        return AppColors.infoCyanDark;
    }
  }

  LinearGradient _getEmblemGradient(ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeGradient(
      badge.iconKey,
      category: badge.category,
      isUnlocked: badge.isUnlocked,
    );
  }

  Color _getEmblemShadowColor(ProfileBadge badge) {
    return BadgeVisualHelper.getBadgeShadowColor(
      badge.iconKey,
      category: badge.category,
      isUnlocked: badge.isUnlocked,
    );
  }

  String _getCategoryLabel(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.rareAndEvent:
        return 'Lencana Langka & Event';
      case BadgeCategory.unesco:
        return 'Situs Warisan Dunia (UNESCO)';
      case BadgeCategory.volcanic:
        return 'Penakluk Puncak & Vulkanik';
      case BadgeCategory.marine:
        return 'Jelajah Bahari Nusantara';
      case BadgeCategory.regional:
        return 'Penjelajah Wilayah';
      case BadgeCategory.streak:
        return 'Penjaga Api Streak';
      case BadgeCategory.distance:
        return 'Jarak Tempuh';
      case BadgeCategory.mission:
        return 'Lencana Misi';
      case BadgeCategory.all:
        return 'Koleksi Lencana';
    }
  }

  IconData _getCategoryIcon(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.rareAndEvent:
        return Icons.star_rounded;
      case BadgeCategory.unesco:
        return Icons.public_rounded;
      case BadgeCategory.volcanic:
        return Icons.volcano_rounded;
      case BadgeCategory.marine:
        return Icons.waves_rounded;
      case BadgeCategory.regional:
        return Icons.explore_rounded;
      case BadgeCategory.streak:
        return Icons.local_fire_department_rounded;
      case BadgeCategory.distance:
        return Icons.hiking_rounded;
      case BadgeCategory.mission:
        return Icons.flag_rounded;
      case BadgeCategory.all:
        return Icons.emoji_events_rounded;
    }
  }

  Color _getCategoryBg(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.rareAndEvent:
        return AppColors.rewardAmberPastel;
      case BadgeCategory.unesco:
        return AppColors.successGreenPastel;
      case BadgeCategory.volcanic:
        return AppColors.streakOrangePastel;
      case BadgeCategory.marine:
        return AppColors.infoCyanPastel;
      case BadgeCategory.regional:
        return AppColors.missionPurplePastel;
      case BadgeCategory.streak:
        return AppColors.streakPeach;
      case BadgeCategory.distance:
        return AppColors.successGreenPastel;
      case BadgeCategory.mission:
        return AppColors.brandBluePastel;
      case BadgeCategory.all:
        return AppColors.brandBluePastel;
    }
  }

  Color _getCategoryBorder(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.rareAndEvent:
        return AppColors.rewardAmberBorder.withValues(alpha: 0.5);
      case BadgeCategory.unesco:
        return AppColors.successGreenPastel;
      case BadgeCategory.volcanic:
        return AppColors.streakOrangePastel;
      case BadgeCategory.marine:
        return AppColors.infoCyanPastel;
      case BadgeCategory.regional:
        return AppColors.missionPurplePastel;
      case BadgeCategory.streak:
        return AppColors.streakPeach;
      case BadgeCategory.distance:
        return AppColors.successGreenPastel;
      case BadgeCategory.mission:
        return AppColors.brandBluePastel;
      case BadgeCategory.all:
        return AppColors.brandBluePastel;
    }
  }

  Color _getCategoryText(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.rareAndEvent:
        return AppColors.rewardAmberText;
      case BadgeCategory.unesco:
        return AppColors.successGreenText;
      case BadgeCategory.volcanic:
        return AppColors.streakOrangeText;
      case BadgeCategory.marine:
        return AppColors.infoCyanText;
      case BadgeCategory.regional:
        return AppColors.missionPurpleText;
      case BadgeCategory.streak:
        return AppColors.streakPeachText;
      case BadgeCategory.distance:
        return AppColors.successGreenText;
      case BadgeCategory.mission:
        return AppColors.brandBlueDark;
      case BadgeCategory.all:
        return AppColors.brandBlueDark;
    }
  }

  /// A single counted requirement ("3 destinasi") shows its own progress, so
  /// the sheet agrees with the card that opened it.
  String _requirementCount(ProfileBadge badge) {
    if (badge.hasProgress && badge.requirements.length == 1) {
      final target = badge.progressTarget!;
      final current = badge.isUnlocked
          ? target
          : badge.progressCurrent!.clamp(0, target);
      return '$current/$target';
    }
    final done = badge.requirements.where((r) => r.isCompleted).length;
    return '$done/${badge.requirements.length}';
  }

  String _getDifficultyLabel(BadgeDifficulty diff) {
    switch (diff) {
      case BadgeDifficulty.easy:
        return 'Mudah';
      case BadgeDifficulty.medium:
        return 'Sedang';
      case BadgeDifficulty.hard:
        return 'Sulit';
    }
  }

  int _getDifficultyLevel(BadgeDifficulty diff) {
    switch (diff) {
      case BadgeDifficulty.easy:
        return 1;
      case BadgeDifficulty.medium:
        return 2;
      case BadgeDifficulty.hard:
        return 3;
    }
  }

  IconData _getBadgeIcon(String key) {
    return BadgeVisualHelper.getBadgeIcon(key);
  }
}
