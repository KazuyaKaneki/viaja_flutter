import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_gallery_preview.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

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
                  buttonText: 'Continue',
                );
              },
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _OtherUserStatsCard(
                    profile: profile,
                    isFollowed: isFollowed,
                  ),
                  const SizedBox(height: 16),
                  _OtherUserBadgesShowcase(profile: profile),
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
    if (badge.iconKey == 'ice') {
      return const LinearGradient(
        colors: [AppColors.infoCyan, AppColors.brandBlue],
      );
    }
    if (badge.iconKey == 'pin') {
      return const LinearGradient(
        colors: [AppColors.missionPurple, AppColors.brandBlue],
      );
    }
    if (badge.iconKey == 'leaf' || badge.category == 'unesco') {
      return const LinearGradient(
        colors: [AppColors.successGreen, AppColors.successGreenDark],
      );
    }
    return const LinearGradient(
      colors: [AppColors.tierGoldStart, AppColors.rewardAmber],
    );
  }

  Color _getBadgeBg(FeedOtherUserBadge badge) {
    if (badge.iconKey == 'ice') {
      return AppColors.infoCyanPastel.withValues(alpha: 0.4);
    }
    if (badge.iconKey == 'pin') {
      return AppColors.missionPurplePastel.withValues(alpha: 0.4);
    }
    if (badge.iconKey == 'leaf' || badge.category == 'unesco') {
      return AppColors.successGreenPastel.withValues(alpha: 0.35);
    }
    return AppColors.rewardAmberPastel.withValues(alpha: 0.3);
  }

  Color _getBadgeBorder(FeedOtherUserBadge badge) {
    if (badge.iconKey == 'ice') {
      return AppColors.infoCyan.withValues(alpha: 0.4);
    }
    if (badge.iconKey == 'pin') {
      return AppColors.missionPurple.withValues(alpha: 0.3);
    }
    if (badge.iconKey == 'leaf' || badge.category == 'unesco') {
      return AppColors.successGreen.withValues(alpha: 0.35);
    }
    return AppColors.rewardAmberBorder.withValues(alpha: 0.5);
  }

  IconData _getBadgeIcon(String key) {
    switch (key) {
      case 'star':
        return Icons.star_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'pin':
        return Icons.location_on_rounded;
      case 'leaf':
        return Icons.eco_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'mountain':
        return Icons.terrain_rounded;
      case 'water':
        return Icons.waves_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }
}
