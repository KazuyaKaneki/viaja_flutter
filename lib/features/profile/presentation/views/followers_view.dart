import 'package:flutter/material.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/follower_avatar.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';

class FollowersView extends ConsumerStatefulWidget {
  final FollowTab initialTab;

  const FollowersView({super.key, this.initialTab = FollowTab.followers});

  @override
  ConsumerState<FollowersView> createState() => _FollowersViewState();
}

class _FollowersViewState extends ConsumerState<FollowersView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Signed in: refresh the lists from the server (no-op when offline).
    Future.microtask(
      () => ref.read(profileViewModelProvider.notifier).loadFollowLists(),
    );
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
    final isFollowersTab = state.activeFollowTab == FollowTab.followers;

    final displayedUsers = isFollowersTab ? state.followers : state.following;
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
                          '1.8k Pengikut',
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
                          '420 Mengikuti',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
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
              onRefresh: () => viewModel.loadFollowLists(),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filteredUsers.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                return _buildUserCard(
                  user,
                  onFollowToggle: () {
                    viewModel.toggleFollow(user.id);
                  },
                  onCardTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FeedOtherUserProfileView(
                          userId: user.id,
                          follower: user,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(
    FollowerUser user, {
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
            const SizedBox(width: 8),
            _buildActionButton(user, onFollowToggle),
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
