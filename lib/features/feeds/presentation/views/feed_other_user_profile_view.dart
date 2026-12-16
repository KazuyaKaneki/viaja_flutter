import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_travel_odometer.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/infinite_scroll_listener.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_back_button.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_gallery_preview.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_other_user_posts_section.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_stats_card.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// A server traveler's public profile. Loading it also syncs the follow
/// state and loads the traveler's posts for the posts section.
final feedTravelerProfileProvider = FutureProvider.autoDispose
    .family<FeedOtherUserProfile, String>((ref, userId) async {
      final profile = await ref
          .read(feedsRemoteRepositoryProvider)
          .fetchUserProfile(userId);
      final viewModel = ref.read(feedsViewModelProvider.notifier);
      viewModel.syncFollowState(profile.id, profile.viewerFollows ?? false);
      viewModel.loadAuthorPosts(profile.id);
      return profile;
    });

class FeedOtherUserProfileView extends ConsumerWidget {
  final String userId;
  final FollowerUser? follower;

  const FeedOtherUserProfileView({
    super.key,
    required this.userId,
    this.follower,
  });

  static FeedOtherUserProfile profileFromFollower(FollowerUser user) {
    return FeedOtherUserProfile(
      id: user.id,
      name: user.name,
      handle: user.handle.startsWith('@') ? user.handle : '@${user.handle}',
      level: 'Lvl ${user.level}',
      levelTitle: 'Level ${user.level} ${user.title}',
      rankBadge: user.title,
      bio: user.bio,
      avatarPath: user.avatarPath,
      coverPath: '',
      destinationsCount: user.visitedSpotsCount,
      followersCount: 0,
      followingCount: 0,
      distanceKm: user.visitedSpotsCount * 24.5,
      photos: const [],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    // Signed in, travelers (numeric ids or @username handles) load from the
    // server; offline sample handles keep the local profile.
    if (viewModel.isOnline && userId.trim().isNotEmpty && userId != 'kamu') {
      return ref
          .watch(feedTravelerProfileProvider(userId))
          .when(
            data: (profile) => _buildProfile(context, ref, profile),
            loading: () => _messageScaffold(
              context,
              CircularProgressIndicator(color: context.brandColor),
            ),
            error: (error, _) => _messageScaffold(
              context,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is ApiException && error.statusCode == 404
                        ? 'Pengguna tidak ditemukan'
                        : 'Profil tidak dapat dimuat',
                    style: GoogleFonts.poppins(color: context.textMuted),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(feedTravelerProfileProvider(userId)),
                    child: Text(
                      'Coba lagi',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: context.brandColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
    }
    final sourceFollower = follower;
    final profile =
        viewModel.getTravelerProfile(userId) ??
        (sourceFollower != null ? profileFromFollower(sourceFollower) : null);
    if (profile == null) {
      return _messageScaffold(
        context,
        Text(
          'Pengguna tidak ditemukan',
          style: GoogleFonts.poppins(color: context.textMuted),
        ),
      );
    }
    return _buildProfile(context, ref, profile);
  }

  Widget _messageScaffold(BuildContext context, Widget body) {
    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: FeedBackButton(),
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
      ),
      body: Center(child: body),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    FeedOtherUserProfile profile,
  ) {
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final isServerProfile = profile.viewerFollows != null;
    final sourceFollower = isServerProfile ? null : follower;
    final bool isFollowed;
    if (sourceFollower != null) {
      final profileState = ref.watch(profileViewModelProvider);
      final current = [
        ...profileState.followers,
        ...profileState.following,
      ].where((u) => u.id == sourceFollower.id);
      isFollowed = current.isNotEmpty
          ? current.first.isFollowing
          : sourceFollower.isFollowing;
    } else {
      isFollowed = ref.watch(
        feedsViewModelProvider.select(
          (s) => s.followedTravelerIds.contains(userId),
        ),
      );
    }

    final isExplorer = ref.watch(profileStyleProvider) == ProfileStyle.explorer;
    // The server count already includes the viewer when they followed.
    final followersCount = isServerProfile
        ? profile.followersCount -
              (profile.viewerFollows! ? 1 : 0) +
              (isFollowed ? 1 : 0)
        : profile.followersCount +
              (sourceFollower == null && isFollowed ? 1 : 0);
    final photosCount = profile.postsCount ?? profile.photos.length;
    void onFollowToggle() {
      HapticFeedback.mediumImpact();
      if (sourceFollower != null) {
        ref
            .read(profileViewModelProvider.notifier)
            .toggleFollow(sourceFollower.id);
      } else {
        viewModel.toggleFollow(userId);
      }
      final newStatus = !isFollowed;
      FeedDialogs.showSuccess(
        context: context,
        title: 'Sukses',
        message: newStatus
            ? 'Kamu sekarang mengikuti ${profile.name}'
            : 'Berhenti mengikuti ${profile.name}',
        buttonText: 'Selesai',
      );
    }

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: FeedBackButton(),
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
                    Icon(
                      Icons.block_rounded,
                      size: 16,
                      color: context.textPrimary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Blokir Pengguna',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (viewModel.isOnline && FeedsViewModel.isServerUserId(userId)) {
            await ref
                .refresh(feedTravelerProfileProvider(userId).future)
                .then<void>((_) {});
          } else {
            await viewModel.refreshFromServer();
          }
        },
        child: InfiniteScrollListener(
          hasMore: viewModel.hasMoreAuthorPosts(userId),
          isLoading: viewModel.isLoadingMoreAuthorPosts(userId),
          onLoadMore: () => viewModel.loadMoreAuthorPosts(userId),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ResponsiveCenter(
              maxWidth: 960,
              child: Column(
                children: [
                  if (isExplorer)
                    ProfileExplorerIdCard(
                      name: profile.name,
                      username: profile.handle,
                      levelTitle: profile.levelTitle,
                      bio: profile.bio,
                      avatarPath: profile.avatarPath,
                      coverPath: profile.coverPath,
                      footer: _FollowButton(
                        isFollowed: isFollowed,
                        onTap: onFollowToggle,
                      ),
                    )
                  else
                    _OtherUserHeader(
                      profile: profile,
                      isFollowed: isFollowed,
                      onFollowToggle: onFollowToggle,
                    ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        if (isExplorer)
                          ProfileTravelOdometer(
                            distanceKm: profile.distanceKm,
                            destinationsCount: profile.destinationsCount,
                            followersCount: followersCount,
                            photosCount: photosCount,
                            onFollowersTap: () => _openFollowList(
                              context,
                              profile,
                              followersCount,
                              FollowTab.followers,
                            ),
                          )
                        else
                          ProfileStatsCard.values(
                            destinationsCount: profile.destinationsCount,
                            followersCount: followersCount,
                            distanceKm: profile.distanceKm,
                            photosCount: photosCount,
                            onFollowersTap: () => _openFollowList(
                              context,
                              profile,
                              followersCount,
                              FollowTab.followers,
                            ),
                          ),
                        const SizedBox(height: 16),
                        _OtherUserBadgesShowcase(profile: profile),
                        const SizedBox(height: 16),
                        FeedOtherUserPostsSection(
                          userId: profile.id,
                          userName: profile.name,
                        ),
                        const SizedBox(height: 16),
                        FeedOtherUserGalleryPreview(
                          photos: profile.photos,
                          // Server photos are posts: use the real like/unlike.
                          onLikeChanged: isServerProfile
                              ? (photo, liked) =>
                                    viewModel.setPostLiked(photo.id, liked)
                              : null,
                        ),
                        const SizedBox(height: 40),
                        if (viewModel.isLoadingMoreAuthorPosts(userId))
                          const Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openFollowList(
    BuildContext context,
    FeedOtherUserProfile profile,
    int visibleFollowersCount,
    FollowTab initialTab,
  ) {
    AppNav.pushPage(
      context,
      AppRoutes.withQuery(AppRoutes.followers, {
        'profileUserId': profile.id,
        'followersCount': '$visibleFollowersCount',
        'followingCount': '${profile.followingCount}',
        'tab': initialTab.name,
      }),
      builder: (_) => FollowersView(
        profileUserId: profile.id,
        followersCount: visibleFollowersCount,
        followingCount: profile.followingCount,
        initialTab: initialTab,
      ),
    );
  }

  void _openReportUserView(BuildContext context, FeedOtherUserProfile profile) {
    AppNav.pushPage(
      context,
      AppRoutes.feedReportUser,
      extra: profile,
      builder: (_) => FeedReportUserView(profile: profile),
    );
  }

  void _showBlockDialog(
    BuildContext context,
    WidgetRef ref,
    FeedOtherUserProfile profile,
  ) {
    showViajaDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Blokir ${profile.name}?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        content: Text(
          'Kamu tidak akan melihat postingan dan aktivitas dari penjelajah ini lagi di linimasa Feeds.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: context.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => AppNav.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              AppNav.pop(ctx);
              ref.read(feedsViewModelProvider.notifier).blockUser(profile.id);
              AppNav.pop(context);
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

  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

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
                child: feedPathImage(
                  profile.coverPath,
                  fallback: Container(color: AppColors.brandBlue),
                ),
              ),
              Positioned(
                top: 65,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.cardBg,
                    border: Border.all(color: AppColors.brandBlue, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadowMedium,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: feedPathImage(
                      profile.avatarPath,
                      fallback: Container(
                        color: context.isDarkMode
                            ? AppColors.missionPurple.withValues(alpha: 0.16)
                            : AppColors.missionPurplePastel,
                        alignment: Alignment.center,
                        child: Text(
                          _initials(profile.name),
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: AppColors.missionPurple,
                          ),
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
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.handle,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: context.textMuted,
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
                    backgroundColor: context.isDarkMode
                        ? AppColors.brandBlue.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    textColor: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                profile.bio,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              _FollowButton(isFollowed: isFollowed, onTap: onFollowToggle),
            ],
          ),
        ),
      ],
    );
  }
}

class _FollowButton extends StatelessWidget {
  final bool isFollowed;
  final VoidCallback onTap;

  const _FollowButton({required this.isFollowed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isFollowed
              ? context.cardBg
              : AppColors.brandBlue,
          foregroundColor: isFollowed
              ? context.textPrimary
              : AppColors.cardWhite,
          elevation: isFollowed ? 0 : 2,
          side: isFollowed
              ? BorderSide(color: context.borderColor)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        icon: Icon(
          isFollowed ? Icons.check_rounded : Icons.person_add_rounded,
          size: 18,
        ),
        label: Text(
          isFollowed ? 'Mengikuti' : 'Ikuti',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.dividerColor),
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
                  color: context.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.rewardAmber.withValues(alpha: 0.16)
                      : AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${displayBadges.length} Lencana',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (displayBadges.isEmpty)
            Center(
              child: Text(
                'Belum ada lencana',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textMuted,
                ),
              ),
            ),
          Row(
            children: [
              for (int i = 0; i < displayBadges.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _buildBadgeItem(context, badge: displayBadges[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem(
    BuildContext context, {
    required FeedOtherUserBadge badge,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        color: context.isDarkMode ? context.subtleBg : _getBadgeBg(badge),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.isDarkMode
              ? context.borderColor
              : _getBadgeBorder(badge),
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
              color: context.textSecondary,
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
