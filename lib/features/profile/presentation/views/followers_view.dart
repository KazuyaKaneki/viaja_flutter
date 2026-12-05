import 'package:flutter/material.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/follower_avatar.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

final _otherUserFollowListsProvider = FutureProvider.autoDispose
    .family<(List<FollowerUser>, List<FollowerUser>), String>((
      ref,
      userId,
    ) async {
      final repository = ref.read(feedsRemoteRepositoryProvider);
      return await (
        repository.fetchFollowers(userId),
        repository.fetchFollowing(userId),
      ).wait;
    });

class FollowersView extends ConsumerStatefulWidget {
  final FollowTab initialTab;
  final String? profileUserId;
  final int? followersCount;
  final int? followingCount;

  const FollowersView({
    super.key,
    this.initialTab = FollowTab.followers,
    this.profileUserId,
    this.followersCount,
    this.followingCount,
  });

  @override
  ConsumerState<FollowersView> createState() => _FollowersViewState();
}

class _FollowersViewState extends ConsumerState<FollowersView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(profileViewModelProvider.notifier)
          .setFollowTab(widget.initialTab);
      if (widget.profileUserId == null) {
        ref.read(profileViewModelProvider.notifier).loadFollowLists();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);
    final session = ref.watch(sessionProvider).value;
    final myId = (session?.userId?.trim().isNotEmpty ?? false)
        ? session!.userId!.trim()
        : state.userProfile.id.trim();
    final myUsername = state.userProfile.username.trim().toLowerCase();
    final isFollowersTab = state.activeFollowTab == FollowTab.followers;
    final otherUserLists = widget.profileUserId == null
        ? null
        : ref.watch(_otherUserFollowListsProvider(widget.profileUserId!));
    final targetFollowers = otherUserLists?.value?.$1;
    final targetFollowing = otherUserLists?.value?.$2;
    final displayedUsers = widget.profileUserId == null
        ? (isFollowersTab ? state.followers : state.following)
        : (isFollowersTab ? targetFollowers : targetFollowing) ?? const [];
    final followersCount =
        widget.followersCount ?? state.userProfile.followersCount;
    final followingCount =
        widget.followingCount ?? state.userProfile.followingCount;
    final filteredUsers = displayedUsers.where((u) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return u.name.toLowerCase().contains(q) ||
          u.handle.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 56,
        leading: const Center(
          child: Padding(
            padding: EdgeInsets.only(left: 14),
            child: ProfileBackButton(),
          ),
        ),
        title: Text(
          isFollowersTab ? 'Pengikut' : 'Mengikuti',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.cardWhite,
            child: ResponsiveCenter(
              maxWidth: 1120,
              child: Row(
                children: [
                Expanded(
                  child: InkWell(
                    onTap: () => viewModel.setFollowTab(FollowTab.followers),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isFollowersTab
                                ? AppColors.brandBlue
                                : AppColors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${AppNumberFormatter.formatCompact(followersCount)} Pengikut',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: isFollowersTab
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isFollowersTab
                                ? AppColors.brandBlue
                                : AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => viewModel.setFollowTab(FollowTab.following),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: !isFollowersTab
                                ? AppColors.brandBlue
                                : AppColors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${AppNumberFormatter.formatCompact(followingCount)} Mengikuti',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: !isFollowersTab
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: !isFollowersTab
                                ? AppColors.brandBlue
                                : AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
          ResponsiveCenter(
            maxWidth: 1120,
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.horizontalPadding(context),
              14,
              ResponsiveLayout.horizontalPadding(context),
              6,
            ),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slateDivider),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.slateTextDark,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau username...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.slateTextLight,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                if (widget.profileUserId == null) {
                  await viewModel.loadFollowLists();
                } else {
                  final _ = await ref.refresh(
                    _otherUserFollowListsProvider(widget.profileUserId!).future,
                  );
                }
              },
              child: Builder(
                builder: (context) {
                  final isLoadingOther =
                      widget.profileUserId != null && otherUserLists!.isLoading;
                  final isErrorOther =
                      widget.profileUserId != null && otherUserLists!.hasError;
                  final isWide = ResponsiveLayout.isTabletOrDesktop(context);
                  final hPad = ResponsiveLayout.horizontalPadding(context);

                  if (isWide &&
                      !isLoadingOther &&
                      !isErrorOther &&
                      filteredUsers.isNotEmpty) {
                    return ResponsiveCenter(
                      maxWidth: 1120,
                      child: GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: hPad,
                          vertical: 8,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: ResponsiveLayout.gridColumns(
                            context,
                            mobile: 1,
                            tablet: 2,
                            desktop: 3,
                          ),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 86,
                        ),
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];
                          return _buildUserCard(
                            user,
                            isCurrentUser: _isCurrentUser(
                              user,
                              myId,
                              myUsername,
                            ),
                            onFollowToggle: () {
                              viewModel.toggleFollow(user.id);
                            },
                            onCardTap: () {
                              AppNav.push(
                                context,
                                AppRoutes.userProfile(user.id),
                                fallback: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FeedOtherUserProfileView(
                                      userId: user.id,
                                      follower: user,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  }

                  return ResponsiveCenter(
                    maxWidth: 1120,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: hPad,
                        vertical: 8,
                      ),
                itemCount:
                    widget.profileUserId != null && otherUserLists!.isLoading
                    ? 1
                    : widget.profileUserId != null && otherUserLists!.hasError
                    ? 1
                    : filteredUsers.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (widget.profileUserId != null &&
                      otherUserLists!.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (widget.profileUserId != null &&
                      otherUserLists!.hasError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          'Daftar tidak dapat dimuat. Tarik ke bawah untuk mencoba lagi.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    );
                  }
                  if (filteredUsers.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          isFollowersTab
                              ? 'Belum ada pengikut'
                              : 'Belum mengikuti siapa pun',
                          style: GoogleFonts.poppins(
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    );
                  }
                  final user = filteredUsers[index];
                  return _buildUserCard(
                    user,
                    isCurrentUser: _isCurrentUser(user, myId, myUsername),
                    onFollowToggle: () {
                      viewModel.toggleFollow(user.id);
                    },
                    onCardTap: () {
                      AppNav.push(
                        context,
                        AppRoutes.userProfile(user.id),
                        fallback: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FeedOtherUserProfileView(
                              userId: user.id,
                              follower: user,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                  ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isCurrentUser(FollowerUser user, String myId, String myUsername) {
    final userId = user.id.trim();
    if (myId.isNotEmpty && userId == myId) return true;
    final cleanUserHandle = user.handle
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^@'), '');
    final cleanMyHandle = myUsername.replaceFirst(RegExp(r'^@'), '');
    return cleanMyHandle.isNotEmpty && cleanUserHandle == cleanMyHandle;
  }

  Widget _buildUserCard(
    FollowerUser user, {
    required bool isCurrentUser,
    required VoidCallback onFollowToggle,
    required VoidCallback onCardTap,
  }) {
    return InkWell(
      onTap: onCardTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slateDivider),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: FollowerAvatar(user: user, size: 48),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.cardWhite,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'Lv.${user.level}',
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBlueDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 13,
                          color: AppColors.brandBlue,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    user.handle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 11,
                        color: AppColors.slateTextLight,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          '${user.visitedSpotsCount} Spot Dikunjungi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isCurrentUser) ...[
              const SizedBox(width: 8),
              _buildActionButton(user, onFollowToggle),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(FollowerUser user, VoidCallback onFollowToggle) {
    if (user.isFollowing) {
      return OutlinedButton(
        onPressed: onFollowToggle,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: const Size(80, 34),
          side: const BorderSide(color: AppColors.slateBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          'Mengikuti',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.slateTextMedium,
          ),
        ),
      );
    }
    return ElevatedButton(
      onPressed: onFollowToggle,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: const Size(80, 34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        '+ Ikuti',
        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
