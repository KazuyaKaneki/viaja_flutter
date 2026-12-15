import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/exploration/presentation/providers/favorite_destinations_provider.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_destinations_provider.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_post_card.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

class FeedsSearchView extends ConsumerStatefulWidget {
  final String? initialQuery;

  const FeedsSearchView({super.key, this.initialQuery});

  @override
  ConsumerState<FeedsSearchView> createState() => _FeedsSearchViewState();
}

class _FeedsSearchViewState extends ConsumerState<FeedsSearchView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final effectiveQuery =
        widget.initialQuery ?? ref.read(feedsViewModelProvider).searchQuery;
    _searchController = TextEditingController(text: effectiveQuery);
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(feedsViewModelProvider.notifier)
            .setSearchQuery(widget.initialQuery!);
        ref
            .read(feedsViewModelProvider.notifier)
            .addSearchHistory(widget.initialQuery!);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openUserProfile(BuildContext context, String authorId) {
    AppNav.push(
      context,
      AppRoutes.userProfile(authorId),
      builder: (context) => authorId == 'kamu'
          ? const ProfileMainView()
          : FeedOtherUserProfileView(userId: authorId),
    );
  }

  void _selectSearchTarget(String target) {
    _searchController.text = target;
    _searchController.selection = TextSelection.collapsed(
      offset: target.length,
    );
    ref.read(feedsViewModelProvider.notifier).setSearchQuery(target);
    ref.read(feedsViewModelProvider.notifier).addSearchHistory(target);
  }

  void _showAllTravelersSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 600),
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(feedsViewModelProvider);
            final viewModel = ref.read(feedsViewModelProvider.notifier);
            final allTravelers = state.recommendedTravelers;

            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.slateDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Semua Rekomendasi Traveler',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.slateTextMuted,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => AppNav.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: allTravelers.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final traveler = allTravelers[index];
                            final isFollowing = state.followedTravelerIds
                                .contains(traveler.id);
                            return _TravelerSearchTile(
                              traveler: traveler,
                              isFollowing: isFollowing,
                              onFollow: () =>
                                  viewModel.toggleFollow(traveler.id),
                              onTap: () {
                                AppNav.pop(context);
                                _openUserProfile(context, traveler.id);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAllDestinationsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 600),
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, child) {
            final favorites = ref.watch(explorationFavoritesProvider);
            final allDestinations = ref.watch(feedDestinationsProvider);

            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.slateDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Semua Destinasi Populer',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.slateTextMuted,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => AppNav.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: allDestinations.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final destination = allDestinations[index];
                            final isBookmarked = favorites.contains(
                              destination.id,
                            );
                            return _DestinationSearchTile(
                              destination: destination,
                              isBookmarked: isBookmarked,
                              onBookmark: () {
                                HapticFeedback.lightImpact();
                                _toggleFavorite(destination.id);
                              },
                              onTap: () {
                                AppNav.pop(context);
                                _openDestination(destination.id);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _toggleFavorite(String destinationId) {
    ref.read(explorationFavoritesProvider.notifier).toggle(destinationId);
  }

  void _openDestination(String destinationId) {
    FocusScope.of(context).unfocus();
    AppNav.push(
      context,
      AppRoutes.destination(destinationId),
      builder: (_) => DestinationDetailView(destinationId: destinationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedsViewModelProvider);
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final query = state.searchQuery;
    final matchingPosts = viewModel.searchPosts(query);
    final favorites = ref.watch(explorationFavoritesProvider);
    final popularDestinations = ref.watch(feedDestinationsProvider);
    final destinations = viewModel.searchDestinations(query);
    final normalizedQuery = query.trim().toLowerCase();
    final cleanTag = normalizedQuery.startsWith('#')
        ? normalizedQuery.substring(1)
        : normalizedQuery;
    final travelers = viewModel.searchTravelers(query);
    final hashtags = state.popularHashtags
        .where(
          (hashtag) =>
              hashtag.toLowerCase().contains(normalizedQuery) ||
              hashtag.toLowerCase().replaceAll('#', '').contains(cleanTag),
        )
        .toList();
    final resultCount =
        matchingPosts.length +
        destinations.length +
        travelers.length +
        hashtags.length;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Column(
        children: [
          AppSearchHeader(
            title: 'Pencarian Feeds',
            showBack: true,
            lightEditorialStyle: true,
            onBack: () => AppNav.maybePop(context),
            searchBar: AppSearchBar(
              controller: _searchController,
              hintText: 'Cari destinasi, traveler, atau hashtag',
              showFilter: false,
              backgroundColor: AppColors.pageBackground,
              showShadow: false,
              hintColor: AppColors.slateTextMuted,
              onChanged: viewModel.setSearchQuery,
              onSubmitted: viewModel.addSearchHistory,
              onClear: () {
                _searchController.clear();
                viewModel.clearSearchQuery();
              },
            ),
          ),
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 760,
              child: RefreshIndicator(
                onRefresh: () async {
                  if (query.trim().isNotEmpty) {
                    await viewModel.searchOnServer(query);
                  } else {
                    await viewModel.refreshFromServer();
                  }
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    if (query.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Hasil Pencarian',
                        trailing: '$resultCount hasil',
                      ),
                      const SizedBox(height: 12),
                      if (resultCount == 0)
                        const _SearchEmptyState()
                      else ...[
                        if (matchingPosts.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Postingan Terkait',
                            trailing: '${matchingPosts.length} postingan',
                          ),
                          const SizedBox(height: 12),
                          ...matchingPosts.map(
                            (post) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: FeedPostCard(
                                post: post,
                                isLiked: state.likedPostIds.contains(post.id),
                                isSaved: state.savedPostIds.contains(post.id),
                                commentCount: post.commentsCount,
                                onLike: () => viewModel.toggleLike(post.id),
                                onComment: () =>
                                    FeedInteractionSheets.showComments(
                                      context: context,
                                      ref: ref,
                                      post: post,
                                    ),
                                onShare: () => FeedInteractionSheets.showShare(
                                  context: context,
                                  ref: ref,
                                  post: post,
                                ),
                                onSave: () => viewModel.toggleSaved(post.id),
                                onDelete: () {
                                  () async {
                                    final deleted = await viewModel.deletePost(
                                      post.id,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          deleted
                                              ? 'Postingan berhasil dihapus.'
                                              : 'Gagal menghapus postingan. Coba lagi.',
                                        ),
                                      ),
                                    );
                                  }();
                                },
                                onAuthorTap: () =>
                                    _openUserProfile(context, post.authorId),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (travelers.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Traveler Terkait',
                            trailing: '${travelers.length} penjelajah',
                          ),
                          const SizedBox(height: 12),
                          _GroupedCard(
                            children: [
                              for (var i = 0; i < travelers.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.slateDivider,
                                    indent: 68,
                                  ),
                                _TravelerSearchTile(
                                  traveler: travelers[i],
                                  isFollowing: state.followedTravelerIds
                                      .contains(travelers[i].id),
                                  onFollow: () =>
                                      viewModel.toggleFollow(travelers[i].id),
                                  onTap: () => _openUserProfile(
                                    context,
                                    travelers[i].id,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (destinations.isNotEmpty) ...[
                          const _SectionHeader(title: 'Destinasi Terkait'),
                          const SizedBox(height: 12),
                          ...destinations.map(
                            (destination) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _DestinationSearchTile(
                                destination: destination,
                                isBookmarked: favorites.contains(
                                  destination.id,
                                ),
                                onBookmark: () {
                                  HapticFeedback.lightImpact();
                                  _toggleFavorite(destination.id);
                                },
                                onTap: () => _openDestination(destination.id),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (hashtags.isNotEmpty) ...[
                          const _SectionHeader(title: 'Hashtag Terkait'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: hashtags.map((hashtag) {
                              return _HashtagChip(
                                label: hashtag,
                                isActive: true,
                                onTap: () => _selectSearchTarget(hashtag),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                      const SizedBox(height: 24),
                    ],
                    _SectionHeader(
                      title: 'Pencarian Terakhir',
                      trailing: state.searchHistory.isEmpty
                          ? null
                          : 'Hapus Semua',
                      onTrailingTap: viewModel.clearSearchHistory,
                    ),
                    const SizedBox(height: 10),
                    if (state.searchHistory.isEmpty)
                      const _OutlinedSectionCard(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: _EmptyMessage(
                            text: 'Belum ada riwayat pencarian',
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: state.searchHistory
                            .map(
                              (item) => _SearchHistoryItemCard(
                                item: item,
                                onTap: () => _selectSearchTarget(item),
                                onRemove: () =>
                                    viewModel.removeSearchHistory(item),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 22),
                    const _SectionHeader(title: 'Hashtag Populer'),
                    const SizedBox(height: 10),
                    if (state.popularHashtags.isEmpty)
                      const _EmptySectionNote('Belum ada hashtag populer'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: state.popularHashtags.asMap().entries.map((
                        entry,
                      ) {
                        final index = entry.key;
                        final hashtag = entry.value;
                        final isActive = index == 0;
                        return _HashtagChip(
                          label: hashtag,
                          isActive: isActive,
                          onTap: () => _selectSearchTarget(hashtag),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    _SectionHeader(
                      title: 'Rekomendasi Traveler',
                      trailing: 'Lihat Semua',
                      onTrailingTap: () => _showAllTravelersSheet(context),
                    ),
                    const SizedBox(height: 10),
                    _GroupedCard(
                      children: [
                        for (
                          var i = 0;
                          i < state.recommendedTravelers.length;
                          i++
                        ) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.slateDivider,
                              indent: 68,
                            ),
                          _TravelerSearchTile(
                            traveler: state.recommendedTravelers[i],
                            isFollowing: state.followedTravelerIds.contains(
                              state.recommendedTravelers[i].id,
                            ),
                            onFollow: () => viewModel.toggleFollow(
                              state.recommendedTravelers[i].id,
                            ),
                            onTap: () => _openUserProfile(
                              context,
                              state.recommendedTravelers[i].id,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 22),
                    _SectionHeader(
                      title: 'Destinasi Populer',
                      trailing: 'Lihat Semua',
                      onTrailingTap: () => _showAllDestinationsSheet(context),
                    ),
                    const SizedBox(height: 10),
                    if (popularDestinations.isEmpty)
                      const _EmptySectionNote('Belum ada destinasi populer'),
                    ...popularDestinations
                        .take(5)
                        .map(
                          (destination) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _DestinationSearchTile(
                              destination: destination,
                              isBookmarked: favorites.contains(destination.id),
                              onBookmark: () {
                                HapticFeedback.lightImpact();
                                _toggleFavorite(destination.id);
                              },
                              onTap: () => _openDestination(destination.id),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupedCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const _SectionHeader({
    required this.title,
    this.trailing,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.navyDarkText,
            ),
          ),
        ),
        if (trailing != null)
          InkWell(
            onTap: onTrailingTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Text(
                trailing!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlueDark,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SearchHistoryItemCard extends StatelessWidget {
  final String item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _SearchHistoryItemCard({
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 7, 8, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: AppColors.slateTextMuted,
                  size: 14,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    item,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.navyDarkText,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.slateTextMuted,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HashtagChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _HashtagChip({
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cleanLabel = label.startsWith('#') ? label.substring(1) : label;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandBlue : AppColors.cardWhite,
          border: Border.all(
            color: isActive ? AppColors.brandBlue : AppColors.slateBorder,
          ),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '#',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.cardWhite : AppColors.brandBlueDark,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              cleanLabel,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.cardWhite : AppColors.navyDarkText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TravelerSearchTile extends StatelessWidget {
  final FeedTraveler traveler;
  final bool isFollowing;
  final VoidCallback onFollow;
  final VoidCallback? onTap;

  const _TravelerSearchTile({
    required this.traveler,
    required this.isFollowing,
    required this.onFollow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 42,
                height: 42,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FeedAvatar(imagePath: traveler.avatarPath, size: 42),
                    if (traveler.isVerified)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: const BoxDecoration(
                            color: AppColors.rewardAmber,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 10,
                            color: AppColors.navyDarkText,
                          ),
                        ),
                      ),
                  ],
                ),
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
                            traveler.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            traveler.level,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandBlueDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      traveler.handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 34,
                child: FilledButton(
                  onPressed: onFollow,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    backgroundColor: isFollowing
                        ? AppColors.brandBluePastel
                        : AppColors.brandBlue,
                    foregroundColor: isFollowing
                        ? AppColors.brandBlueDark
                        : AppColors.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isFollowing) ...[
                        const Icon(Icons.person_add_rounded, size: 14),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        isFollowing ? 'Mengikuti' : 'Ikuti',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

class _DestinationSearchTile extends StatelessWidget {
  final FeedDestination destination;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback? onBookmark;

  const _DestinationSearchTile({
    required this.destination,
    this.isBookmarked = false,
    required this.onTap,
    this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: AppPathImage(
                      path: destination.imagePath,
                      fit: BoxFit.cover,
                      fallback: Container(
                        color: AppColors.brandBluePastel,
                        child: const Icon(
                          Icons.landscape_rounded,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 13,
                            color: AppColors.brandBlue,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              destination.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.rewardAmber,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            destination.rating,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDarkText,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '(${destination.postsCount})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: isBookmarked
                      ? AppColors.brandBluePastel
                      : AppColors.pageBackground,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onBookmark,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                        color: isBookmarked
                            ? AppColors.brandBlue
                            : AppColors.slateTextMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedSectionCard extends StatelessWidget {
  final Widget child;

  const _OutlinedSectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        border: Border.all(color: AppColors.slateBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState();

  @override
  Widget build(BuildContext context) {
    return const _OutlinedSectionCard(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: AppColors.slateTextLight,
              size: 25,
            ),
            SizedBox(height: 5),
            _EmptyMessage(
              text: 'Tidak ada hasil yang cocok untuk pencarian ini',
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  final String text;

  const _EmptyMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.poppins(fontSize: 10, color: AppColors.slateTextMuted),
    );
  }
}

class _EmptySectionNote extends StatelessWidget {
  final String text;

  const _EmptySectionNote(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.slateTextMuted),
    );
  }
}
