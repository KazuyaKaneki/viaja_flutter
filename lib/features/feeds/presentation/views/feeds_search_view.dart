import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';

class FeedsSearchView extends ConsumerStatefulWidget {
  const FeedsSearchView({super.key});

  @override
  ConsumerState<FeedsSearchView> createState() => _FeedsSearchViewState();
}

class _FeedsSearchViewState extends ConsumerState<FeedsSearchView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(feedsViewModelProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedsViewModelProvider);
    final viewModel = ref.read(feedsViewModelProvider.notifier);
    final query = state.searchQuery;
    final destinations = viewModel.searchDestinations(query);
    final normalizedQuery = query.trim().toLowerCase();
    final travelers = state.recommendedTravelers.where((traveler) {
      return '${traveler.name} ${traveler.handle}'
          .toLowerCase()
          .contains(normalizedQuery);
    }).toList();
    final hashtags = state.popularHashtags
        .where((hashtag) => hashtag.toLowerCase().contains(normalizedQuery))
        .toList();
    final resultCount = destinations.length + travelers.length + hashtags.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.brandBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.cardWhite,
        body: Column(
          children: [
            _SearchHeader(
              controller: _searchController,
              onBack: () => Navigator.of(context).maybePop(),
              onChanged: viewModel.setSearchQuery,
              onSubmitted: viewModel.addSearchHistory,
              onClear: () {
                _searchController.clear();
                viewModel.clearSearchQuery();
              },
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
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
                      ...destinations.map(
                        (destination) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _DestinationSearchTile(
                            destination: destination,
                            onTap: () {
                              viewModel.addSearchHistory(destination.name);
                              viewModel.setSearchQuery(destination.name);
                              _searchController.text = destination.name;
                              _searchController.selection =
                                  TextSelection.collapsed(
                                offset: _searchController.text.length,
                              );
                            },
                          ),
                        ),
                      ),
                      ...travelers.map(
                        (traveler) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TravelerSearchTile(
                            traveler: traveler,
                            isFollowing: state.followedTravelerIds
                                .contains(traveler.id),
                            onFollow: () => viewModel.toggleFollow(traveler.id),
                          ),
                        ),
                      ),
                      if (hashtags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: hashtags.map((hashtag) {
                              return _HashtagChip(
                                label: hashtag,
                                isActive: true,
                                onTap: () {
                                  final value =
                                      hashtag.replaceFirst('#', '');
                                  _searchController.text = value;
                                  viewModel.setSearchQuery(value);
                                  viewModel.addSearchHistory(value);
                                },
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                    const SizedBox(height: 24),
                  ],
                  _SectionHeader(
                    title: 'Pencarian Terakhir',
                    trailing: state.searchHistory.isEmpty ? null : 'Hapus Semua',
                    onTrailingTap: viewModel.clearSearchHistory,
                  ),
                  const SizedBox(height: 12),
                  if (state.searchHistory.isEmpty)
                    const _OutlinedSectionCard(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: _EmptyMessage(text: 'Belum ada riwayat pencarian'),
                      ),
                    )
                  else
                    ...state.searchHistory.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SearchHistoryItemCard(
                          item: item,
                          onTap: () {
                            _searchController.text = item;
                            _searchController.selection =
                                TextSelection.collapsed(
                              offset: item.length,
                            );
                            viewModel.setSearchQuery(item);
                            viewModel.addSearchHistory(item);
                          },
                          onRemove: () => viewModel.removeSearchHistory(item),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const _SectionHeader(
                    title: 'Hashtag Populer',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.popularHashtags.asMap().entries.map(
                      (entry) {
                        final index = entry.key;
                        final hashtag = entry.value;
                        final isActive = index == 0;
                        return _HashtagChip(
                          label: hashtag,
                          isActive: isActive,
                          onTap: () {
                            final value = hashtag.replaceFirst('#', '');
                            _searchController.text = value;
                            viewModel.setSearchQuery(value);
                            viewModel.addSearchHistory(value);
                          },
                        );
                      },
                    ).toList(),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Rekomendasi Traveler',
                    trailing: 'Lihat Semua',
                    onTrailingTap: () {},
                  ),
                  const SizedBox(height: 12),
                  ...state.recommendedTravelers.map(
                    (traveler) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TravelerSearchTile(
                        traveler: traveler,
                        isFollowing:
                            state.followedTravelerIds.contains(traveler.id),
                        onFollow: () => viewModel.toggleFollow(traveler.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Destinasi Populer',
                    trailing: 'Lihat Semua',
                    onTrailingTap: () {},
                  ),
                  const SizedBox(height: 12),
                  ...state.popularDestinations.map(
                    (destination) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DestinationSearchTile(
                        destination: destination,
                        onTap: () {
                          viewModel.setSearchQuery(destination.name);
                          _searchController.text = destination.name;
                          viewModel.addSearchHistory(destination.name);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _SearchHeader({
    required this.controller,
    required this.onBack,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.brandBlue,
      padding: EdgeInsets.fromLTRB(18, topPadding + 10, 18, 16),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Material(
              color: AppColors.cardWhite,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onBack,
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
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.slateTextLight,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onChanged: onChanged,
                        onSubmitted: onSubmitted,
                        textInputAction: TextInputAction.search,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.navyDarkText,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          hintText: 'Cari destinasi, traveler, atau hashtag',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                      ),
                    ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, child) {
                        if (value.text.isEmpty) return const SizedBox.shrink();
                        return IconButton(
                          onPressed: onClear,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints.tightFor(
                            width: 28,
                            height: 28,
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.slateTextMuted,
                          ),
                        );
                      },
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
              fontSize: 14,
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
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Text(
                trailing!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              color: AppColors.slateTextLight,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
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
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.slateTextLight,
                  size: 18,
                ),
              ),
            ),
          ],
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
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? AppColors.brandBlue : AppColors.cardWhite,
          border: Border.all(
            color: isActive ? AppColors.brandBlue : AppColors.slateBorder,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '#',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.cardWhite : AppColors.slateTextLight,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              cleanLabel,
              style: GoogleFonts.poppins(
                fontSize: 11,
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

  const _TravelerSearchTile({
    required this.traveler,
    required this.isFollowing,
    required this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                FeedAvatar(imagePath: traveler.avatarPath, size: 44),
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
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBluePastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        traveler.level,
                        style: GoogleFonts.poppins(
                          fontSize: 8,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandBlueDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  traveler.handle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextLight,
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
                    ? AppColors.pageBackgroundAlt
                    : AppColors.brandBlue,
                foregroundColor: isFollowing
                    ? AppColors.slateTextMuted
                    : AppColors.cardWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: isFollowing
                      ? const BorderSide(color: AppColors.slateBorder)
                      : BorderSide.none,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFollowing
                        ? Icons.check_rounded
                        : Icons.person_add_rounded,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isFollowing ? 'Following' : 'Follow',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationSearchTile extends StatelessWidget {
  final FeedDestination destination;
  final VoidCallback onTap;

  const _DestinationSearchTile({
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 82,
              height: 82,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      destination.imagePath,
                      width: 82,
                      height: 82,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 82,
                        height: 82,
                        color: AppColors.brandBluePastel,
                        child: const Icon(
                          Icons.landscape_rounded,
                          color: AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.navyDarkText.withValues(alpha: 0.52),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.bookmark_border_rounded,
                        size: 14,
                        color: AppColors.cardWhite,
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
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.rewardAmber,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination.rating,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmber,
                        ),
                      ),
                      Text(
                        ' • ',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                      Text(
                        destination.category,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${destination.name}, ${destination.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyDarkText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.explore_outlined,
                        size: 13,
                        color: AppColors.slateTextMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        destination.postsCount,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jelajahi destinasi >',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandBlue,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
            _EmptyMessage(text: 'Tidak ada destinasi yang cocok'),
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
      style: GoogleFonts.poppins(
        fontSize: 10,
        color: AppColors.slateTextMuted,
      ),
    );
  }
}
