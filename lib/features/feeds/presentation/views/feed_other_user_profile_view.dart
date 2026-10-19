import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_gallery_preview.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_posts_section.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class FeedOtherUserProfileView extends ConsumerWidget {
  final String userId;

  const FeedOtherUserProfileView({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final profile = viewModel.getTravelerProfile(userId);
    final isFollowed = ref.watch(
      feedsViewModelProvider.select((s) => s.followedTravelerIds.contains(userId)),
    );

    if (profile == null) {
      return Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.brandBlue,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.cardWhite,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Profil Penjelajah',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.cardWhite,
            ),
          ),
        ),
        body: Center(
          child: Text(
            'Pengguna tidak ditemukan',
            style: GoogleFonts.poppins(
              color: AppColors.slateTextMuted,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leading: Center(
          child: Material(
            color: AppColors.cardWhite,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.navyDarkText,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Profil Penjelajah',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.cardWhite,
            ),
            onSelected: (action) {
              if (action == 'laporkan') {
                _openReportUserView(context, profile);
              } else if (action == 'blokir') {
                _showBlockDialog(context, ref, profile);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'laporkan',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.flag_outlined,
                      size: 16,
                      color: AppColors.badgeRed,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Laporkan Profil',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.badgeRed,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'blokir',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.block_rounded,
                      size: 16,
                      color: AppColors.slateTextDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Blokir Pengguna',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _OtherUserHeader(
              profile: profile,
              isFollowed: isFollowed,
              onFollowToggle: () {
                HapticFeedback.mediumImpact();
                viewModel.toggleFollow(userId);
                final newStatus = !isFollowed;
                FeedDialogs.showSuccess(
                  context: context,
                  title: 'Sukses',
                  message: newStatus
                      ? 'Kamu sekarang mengikuti ${profile.name}'
                      : 'Berhenti mengikuti ${profile.name}',
                  buttonText: 'Selesai',
                );
              },
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _OtherUserStatsCard(
                    profile: profile,
                    isFollowed: isFollowed,
                  ),
                  const SizedBox(height: 16),
                  _OtherUserBadgesShowcase(profile: profile),
                  const SizedBox(height: 16),
                  FeedOtherUserPostsSection(
                    userId: profile.id,
                    userName: profile.name,
                  ),
                  const SizedBox(height: 16),
                  FeedOtherUserGalleryPreview(photos: profile.photos),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openReportUserView(BuildContext context, FeedOtherUserProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FeedReportUserView(profile: profile),
      ),
    );
  }

  void _showBlockDialog(
      BuildContext context, WidgetRef ref, FeedOtherUserProfile profile) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Blokir ${profile.name}?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDarkText,
          ),
        ),
        content: Text(
          'Kamu tidak akan melihat postingan dan aktivitas dari penjelajah ini lagi di linimasa Feeds.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.slateTextDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slateTextMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(feedsViewModelProvider.notifier).blockUser(profile.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${profile.name} telah diblokir',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.navyDarkText,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Blokir',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.badgeRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtherUserHeader extends StatelessWidget {
  final FeedOtherUserProfile profile;
  final bool isFollowed;
  final VoidCallback onFollowToggle;

  const _OtherUserHeader({
    required this.profile,
    required this.isFollowed,
    required this.onFollowToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              SizedBox(
                height: 130,
                width: double.infinity,
                child: Image.asset(
                  profile.coverPath,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
              Positioned(
                top: 65,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cardWhite,
                    border: Border.all(
                      color: AppColors.brandBlue,
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowMedium,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      profile.avatarPath,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppColors.brandBluePastel,
                        child: const Icon(
                          Icons.person_rounded,
                          size: 54,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                profile.name,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.handle,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextLight,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  ViajaChip(
                    label: profile.levelTitle,
                    backgroundColor: AppColors.brandBluePastel,
                    textColor: AppColors.brandBlueDark,
                  ),
                  ViajaChip(
                    label: profile.rankBadge,
                    backgroundColor: AppColors.rewardAmberPastel,
                    textColor: AppColors.rewardAmberDark,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                profile.bio,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.slateTextMedium,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: onFollowToggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isFollowed ? AppColors.cardWhite : AppColors.brandBlue,
                    foregroundColor:
                        isFollowed ? AppColors.slateTextDark : AppColors.cardWhite,
                    elevation: isFollowed ? 0 : 2,
                    side: isFollowed
                        ? const BorderSide(color: AppColors.slateBorder)
                        : BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  icon: Icon(
                    isFollowed
                        ? Icons.check_rounded
                        : Icons.person_add_rounded,
                    size: 18,
                  ),
                  label: Text(
                    isFollowed ? 'Mengikuti' : 'Ikuti',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OtherUserStatsCard extends StatelessWidget {
  final FeedOtherUserProfile profile;
  final bool isFollowed;

  const _OtherUserStatsCard({
    required this.profile,
    required this.isFollowed,
  });

  @override
  Widget build(BuildContext context) {
    final followers = profile.followersCount + (isFollowed ? 1 : 0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            value: '${profile.destinationsCount}',
            label: 'Destinasi',
            color: AppColors.brandBlue,
          ),
          Container(
            width: 1,
            height: 32,
            color: AppColors.slateDivider,
          ),
          _buildStatItem(
            value: '$followers',
            label: 'Pengikut',
            color: AppColors.successGreen,
          ),
          Container(
            width: 1,
            height: 32,
            color: AppColors.slateDivider,
          ),
          _buildStatItem(
            value: '${profile.distanceKm.toStringAsFixed(0)} km',
            label: 'Jarak',
            color: AppColors.rewardAmber,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.slateTextLight,
          ),
        ),
      ],
    );
  }
}

class _OtherUserBadgesShowcase extends StatelessWidget {
  final FeedOtherUserProfile profile;

  const _OtherUserBadgesShowcase({required this.profile});

  @override
  Widget build(BuildContext context) {
    final displayBadges = profile.badges.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lencana Koleksi',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${displayBadges.length} Lencana',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.rewardAmberDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (int i = 0; i < displayBadges.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _buildBadgeItem(badge: displayBadges[i]),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem({required FeedOtherUserBadge badge}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: _getBadgeBg(badge),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBadgeBorder(badge),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _getBadgeGradient(badge),
              boxShadow: const [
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
          Text(
            badge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMedium,
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getBadgeGradient(FeedOtherUserBadge badge) {
    return BadgeVisualHelper.getBadgeGradient(badge.iconKey);
  }

  Color _getBadgeBg(FeedOtherUserBadge badge) {
    return BadgeVisualHelper.getBadgeBg(badge.iconKey);
  }

  Color _getBadgeBorder(FeedOtherUserBadge badge) {
    return BadgeVisualHelper.getBadgeBorder(badge.iconKey);
  }

  IconData _getBadgeIcon(String key) {
    return BadgeVisualHelper.getBadgeIcon(key);
  }
}
