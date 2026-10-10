import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/filter_search_modal.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_destination_card.dart';

class SearchMainView extends ConsumerWidget {
  const SearchMainView({super.key});

  static const _categories = [
    _CategoryOption(label: 'Semua', filterValue: null),
    _CategoryOption(
      label: 'Gunung & Alam',
      filterValue: 'Gunung & Alam',
      color: AppColors.successGreen,
    ),
    _CategoryOption(
      label: 'Wisata Budaya',
      filterValue: 'Wisata Budaya',
      color: AppColors.rewardAmber,
    ),
    _CategoryOption(
      label: 'Bahari & Pantai',
      filterValue: 'Bahari & Pantai',
      color: AppColors.infoCyanDark,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final destinations = viewModel.filteredDestinations;
    final relatedCount = destinations.length > 1 ? destinations.length - 1 : 0;

    return Column(
      children: [
        _SearchHeader(
          query: state.query,
          onSearchTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (context) => const SearchEntryView(),
            ),
          ),
          onClearQuery: () => viewModel.setQuery(''),
          onFilterTap: () => showSearchFilterModal(context, ref),
        ),
        Expanded(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 15, 18, 0),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SortTab(
                            label: 'Destinasi Terdekat',
                            icon: Icons.near_me_outlined,
                            selected: state.sort == DestinationSort.nearest,
                            onTap: () =>
                                viewModel.setSort(DestinationSort.nearest),
                          ),
                        ),
                        Expanded(
                          child: _SortTab(
                            label: 'Destinasi Populer',
                            icon: Icons.local_fire_department_outlined,
                            selected: state.sort == DestinationSort.popular,
                            onTap: () =>
                                viewModel.setSort(DestinationSort.popular),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 9, 18, 0),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final option = _categories[index];
                      final selected = state.category == option.filterValue;
                      return _CategoryChip(
                        option: option,
                        count: viewModel.categoryCount(option.filterValue),
                        selected: selected,
                        onTap: () => viewModel.setCategory(option.filterValue),
                      );
                    },
                  ),
                ),
              ),
              if (destinations.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptySearch(onReset: () {
                    viewModel.setQuery('');
                    viewModel.setCategory(null);
                  }),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  sliver: SliverList.separated(
                    itemCount: destinations.length + (relatedCount > 0 ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 15),
                    itemBuilder: (context, index) {
                      if (relatedCount > 0 && index == 1) {
                        return _RelatedDestinationsHeader(count: relatedCount);
                      }
                      final destinationIndex =
                          relatedCount > 0 && index > 1 ? index - 1 : index;
                      return _buildCard(
                        context,
                        ref,
                        destinations[destinationIndex],
                        state.favorites.contains(destinations[destinationIndex].id),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    WidgetRef ref,
    Destination destination,
    bool isFavorite,
  ) {
    final viewModel = ref.read(searchViewModelProvider.notifier);
    return SearchDestinationCard(
      destination: destination,
      isFavorite: isFavorite,
      onFavoriteTap: () => viewModel.toggleFavorite(destination.id),
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              DestinationDetailView(destinationId: destination.id),
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  final String query;
  final VoidCallback onSearchTap;
  final VoidCallback onClearQuery;
  final VoidCallback onFilterTap;

  const _SearchHeader({
    required this.query,
    required this.onSearchTap,
    required this.onClearQuery,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.brandBlue,
      ),
      child: Container(
        color: AppColors.brandBlue,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 17),
            child: Column(
              children: [
                Text(
                  'Pencarian Wisata',
                  style: GoogleFonts.poppins(
                    color: AppColors.cardWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 42,
                  padding: const EdgeInsets.only(left: 13, right: 7),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: AppColors.transparent,
                          child: InkWell(
                            onTap: onSearchTap,
                            borderRadius: BorderRadius.circular(24),
                            child: SizedBox(
                              height: 42,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.slateTextDark,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      query.isEmpty
                                          ? 'Cari destinasi, waypoint, atau event...'
                                          : query,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: query.isEmpty
                                            ? AppColors.slateTextLight
                                            : AppColors.slateTextDark,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (query.isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Material(
                          color: AppColors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: onClearQuery,
                            borderRadius: BorderRadius.circular(18),
                            child: const SizedBox(
                              width: 25,
                              height: 25,
                              child: Icon(
                                Icons.close_rounded,
                                color: AppColors.slateTextMuted,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 7),
                      Material(
                        color: AppColors.brandBlue,
                        borderRadius: BorderRadius.circular(6),
                        child: InkWell(
                          onTap: onFilterTap,
                          borderRadius: BorderRadius.circular(6),
                          child: const SizedBox(
                            width: 25,
                            height: 25,
                            child: Icon(
                              Icons.tune_rounded,
                              color: AppColors.cardWhite,
                              size: 16,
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
    );
  }
}

class _SortTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SortTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandBlue : AppColors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 30,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? AppColors.cardWhite : AppColors.brandBlue,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: selected
                        ? AppColors.cardWhite
                        : AppColors.slateTextMedium,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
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

class _CategoryChip extends StatelessWidget {
  final _CategoryOption option;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.option,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = option.filterValue == null
        ? '${option.label} ($count)'
        : '${option.label} ($count)';
    return Material(
      color: selected ? AppColors.brandBlue : AppColors.cardWhite,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 32,
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 12 : 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.brandBlue : AppColors.slateBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!selected && option.color != null) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: option.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: selected
                      ? AppColors.cardWhite
                      : AppColors.slateTextMedium,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryOption {
  final String label;
  final String? filterValue;
  final Color? color;

  const _CategoryOption({
    required this.label,
    required this.filterValue,
    this.color,
  });
}

class _RelatedDestinationsHeader extends StatelessWidget {
  final int count;

  const _RelatedDestinationsHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Destinasi Rekomendasi Terkait',
              style: GoogleFonts.poppins(
                color: AppColors.slateTextDark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$count Tempat',
            style: GoogleFonts.poppins(
              color: AppColors.brandBlue,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptySearch({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.travel_explore_rounded,
              color: AppColors.brandBlue,
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              'Destinasi belum ditemukan',
              style: GoogleFonts.poppins(
                color: AppColors.slateTextDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Coba kata kunci atau filter yang berbeda.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: AppColors.slateTextMuted,
                fontSize: 11,
              ),
            ),
            TextButton(
              onPressed: onReset,
              child: Text(
                'Hapus filter',
                style: GoogleFonts.poppins(
                  color: AppColors.brandBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
