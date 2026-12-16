import 'dart:async';

import 'package:flutter/material.dart';
import 'package:viaja_app/core/widgets/infinite_scroll_listener.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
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
  Timer? _searchDebounce;
  int _requestId = 0;

  final List<FollowerUser> _pagedUsers = [];
  final Set<String> _seenIds = {};
  int _currentPage = 0;
  bool _hasMore = false;
  bool _isLoadingInitial = false;
  bool _isLoadingMore = false;
  bool _initialError = false;
  bool _loadMoreError = false;
  FollowTab? _loadedTab;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(profileViewModelProvider.notifier)
          .setFollowTab(widget.initialTab);
      if (widget.profileUserId == null) {
        ref.read(profileViewModelProvider.notifier).loadFollowLists();
      } else {
        _fetchOtherUserPage(tab: widget.initialTab, page: 1, reset: true);
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchOtherUserPage({
    required FollowTab tab,
    required int page,
    required bool reset,
  }) async {
    final targetUserId = widget.profileUserId;
    if (targetUserId == null) return;
    if (!reset && (_isLoadingInitial || _isLoadingMore || !_hasMore)) return;

    final requestId = reset ? ++_requestId : _requestId;
    final querySnapshot = _searchQuery.trim();

    setState(() {
      _loadedTab = tab;
      if (reset) {
        _isLoadingInitial = true;
        _isLoadingMore = false;
        _initialError = false;
        _loadMoreError = false;
        _currentPage = 0;
        _hasMore = true;
        _pagedUsers.clear();
        _seenIds.clear();
      } else {
        _isLoadingMore = true;
        _loadMoreError = false;
      }
    });

    try {
      final repo = ref.read(feedsRemoteRepositoryProvider);
      final result = tab == FollowTab.followers
          ? await repo.fetchFollowersPage(
              targetUserId,
              page: page,
              perPage: 15,
              search: querySnapshot,
            )
          : await repo.fetchFollowingPage(
              targetUserId,
              page: page,
              perPage: 15,
              search: querySnapshot,
            );
      if (!mounted || requestId != _requestId) return;

      setState(() {
        for (final user in result.items) {
          if (_seenIds.add(user.id)) {
            _pagedUsers.add(user);
          }
        }
        _currentPage = page;
        _hasMore = result.hasMore;
        _isLoadingInitial = false;
        _isLoadingMore = false;
        _initialError = false;
        _loadMoreError = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoadingInitial = false;
        _isLoadingMore = false;
        if (reset) {
          _initialError = true;
        } else {
          _loadMoreError = true;
        }
      });
    }
  }

  void _onSearchChanged(String val, FollowTab activeTab) {
    setState(() {
      _searchQuery = val;
    });
    if (widget.profileUserId == null) return;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        _fetchOtherUserPage(tab: activeTab, page: 1, reset: true);
      }
    });
  }

  void _switchTab(FollowTab tab) {
    ref.read(profileViewModelProvider.notifier).setFollowTab(tab);
    if (widget.profileUserId != null && _loadedTab != tab) {
      _fetchOtherUserPage(tab: tab, page: 1, reset: true);
    }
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
    final isOtherUser = widget.profileUserId != null;
    final otherUserLists = isOtherUser && _pagedUsers.isEmpty && !_isLoadingInitial && !_initialError && _loadedTab == null
        ? ref.watch(_otherUserFollowListsProvider(widget.profileUserId!))
        : null;
    final targetFollowers = otherUserLists?.value?.$1;
    final targetFollowing = otherUserLists?.value?.$2;
    final displayedUsers = !isOtherUser
        ? (isFollowersTab ? state.followers : state.following)
        : (_loadedTab != null
              ? _pagedUsers
              : (isFollowersTab ? targetFollowers : targetFollowing) ??
                    const []);
    final followersCount =
        widget.followersCount ?? state.userProfile.followersCount;
    final followingCount =
        widget.followingCount ?? state.userProfile.followingCount;
    final filteredUsers = isOtherUser && _loadedTab != null
        ? displayedUsers
        : displayedUsers.where((u) {
            if (_searchQuery.isEmpty) return true;
            final q = _searchQuery.toLowerCase();
            return u.name.toLowerCase().contains(q) ||
                u.handle.toLowerCase().contains(q);
          }).toList();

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
            color: context.cardBg,
            child: ResponsiveCenter(
              maxWidth: 1120,
              child: Row(
                children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _switchTab(FollowTab.followers),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isFollowersTab
                                ? context.brandColor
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
                                ? context.brandColor
                                : context.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _switchTab(FollowTab.following),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: !isFollowersTab
                                ? context.brandColor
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
                                ? context.brandColor
                                : context.textSecondary,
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
                color: context.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.dividerColor),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) =>
                    _onSearchChanged(val, state.activeFollowTab),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: context.textPrimary,
                ),
                decoration: InputDecoration(
                  filled: false,
                  hintText: 'Cari nama atau username...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: context.textMuted,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, size: 16, color: context.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('', state.activeFollowTab);
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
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
                  await _fetchOtherUserPage(
                    tab: state.activeFollowTab,
                    page: 1,
                    reset: true,
                  );
                }
              },
              child: InfiniteScrollListener(
                hasMore: isOtherUser && _hasMore,
                isLoading: _isLoadingInitial || _isLoadingMore,
                onLoadMore: () => _fetchOtherUserPage(
                  tab: state.activeFollowTab,
                  page: _currentPage + 1,
                  reset: false,
                ),
                child: Builder(
                  builder: (context) {
                    final isLoadingOther =
                        isOtherUser &&
                        (_isLoadingInitial ||
                            (otherUserLists?.isLoading ?? false));
                    final isErrorOther =
                        isOtherUser &&
                        (_initialError || (otherUserLists?.hasError ?? false));
                    final isWide = ResponsiveLayout.isTabletOrDesktop(context);
                    final hPad = ResponsiveLayout.horizontalPadding(context);

                    if (isWide &&
                        !isLoadingOther &&
                        !isErrorOther &&
                        filteredUsers.isNotEmpty) {
                      return ResponsiveCenter(
                        maxWidth: 1120,
                        child: Column(
                          children: [
                            Expanded(
                              child: GridView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.symmetric(
                                  horizontal: hPad,
                                  vertical: 8,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount:
                                          ResponsiveLayout.gridColumns(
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
                                        builder: (_) =>
                                            FeedOtherUserProfileView(
                                              userId: user.id,
                                              follower: user,
                                            ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                            if (_isLoadingMore)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                ),
                              )
                            else if (_loadMoreError)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: TextButton.icon(
                                  onPressed: () => _fetchOtherUserPage(
                                    tab: state.activeFollowTab,
                                    page: _currentPage + 1,
                                    reset: false,
                                  ),
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Gagal memuat. Coba lagi'),
                                ),
                              ),
                          ],
                        ),
                      );
                    }

                    final showLoadMoreSlot =
                        isOtherUser && (_isLoadingMore || _loadMoreError);

                    return ResponsiveCenter(
                      maxWidth: 1120,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: hPad,
                          vertical: 8,
                        ),
                        itemCount: isLoadingOther
                            ? 1
                            : isErrorOther
                            ? 1
                            : filteredUsers.isEmpty
                            ? 1
                            : filteredUsers.length + (showLoadMoreSlot ? 1 : 0),
                        separatorBuilder: (ctx, i) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (isLoadingOther) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 48),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (isErrorOther) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 48),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Daftar tidak dapat dimuat. Tarik ke bawah untuk mencoba lagi.',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        color: context.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton.icon(
                                      onPressed: () => _fetchOtherUserPage(
                                        tab: state.activeFollowTab,
                                        page: 1,
                                        reset: true,
                                      ),
                                      icon: const Icon(
                                        Icons.refresh_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Coba lagi'),
                                    ),
                                  ],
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
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }
                  if (index >= filteredUsers.length) {
                    if (_loadMoreError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: TextButton.icon(
                            onPressed: () => _fetchOtherUserPage(
                              tab: state.activeFollowTab,
                              page: _currentPage + 1,
                              reset: false,
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Gagal memuat. Coba lagi'),
                          ),
                        ),
                      );
                    }
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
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
                        builder: (_) => FeedOtherUserProfileView(
                          userId: user.id,
                          follower: user,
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
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.dividerColor),
          boxShadow: context.isDarkMode
              ? null
              : const [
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
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.2)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: context.cardBg,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'Lv.${user.level}',
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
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
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.verified,
                          size: 13,
                          color: context.brandColor,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    user.handle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 11,
                        color: context.textMuted,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          '${user.visitedSpotsCount} Spot Dikunjungi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: context.textMuted,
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
          side: BorderSide(color: context.borderColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          'Mengikuti',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: context.textSecondary,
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
