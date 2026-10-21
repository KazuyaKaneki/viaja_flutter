import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/filter_search_modal.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_discover_widgets.dart';

class SearchEntryView extends ConsumerStatefulWidget {
  final bool isFromHome;

  const SearchEntryView({super.key, this.isFromHome = false});

  @override
  ConsumerState<SearchEntryView> createState() => _SearchEntryViewState();
}

class _SearchEntryViewState extends ConsumerState<SearchEntryView> {
  late final TextEditingController _controller;

  static const _categoryIcons = {
    'Gunung & Alam': Icons.landscape_outlined,
    'Wisata Budaya': Icons.account_balance_outlined,
    'Bahari & Pantai': Icons.waves_rounded,
  };

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(searchViewModelProvider).query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final query = value.trim();
    FocusScope.of(context).unfocus();
    final viewModel = ref.read(searchViewModelProvider.notifier);
    if (query.isEmpty) {
      viewModel.setQuery('');
    } else {
      viewModel.submitSearch(query);
    }
    _openResults();
  }

  void _openResults() {
    if (widget.isFromHome) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => const SearchMainView(isStandalone: true),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _openAllDestinations() {
    FocusScope.of(context).unfocus();
    _controller.clear();
    ref.read(searchViewModelProvider.notifier).openAllDiscoverDestinations();
    _openResults();
  }

  void _openDestination(Destination destination) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            DestinationDetailView(destinationId: destination.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final trending = viewModel.trendingDestinations;
    final popular = viewModel.popularDestinations;

    return Scaffold(
      backgroundColor: AppColors.cardWhite,
      body: Column(
        children: [
          AppSearchHeader(
            showBack: true,
            searchBar: AppSearchBar(
              controller: _controller,
              autofocus: true,
              readOnly: false,
              onSubmitted: _submitSearch,
              onChanged: viewModel.setQuery,
              onClear: () {
                _controller.clear();
                viewModel.setQuery('');
              },
              onFilterTap: () => showSearchFilterModal(context, ref),
            ),
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.searchHorizontalPadding,
                20,
                AppDimensions.searchHorizontalPadding,
                24,
              ),
              children: [
                SearchSectionHeader(
                  title: 'Pencarian Terakhir',
                  trailing: state.searchHistory.isEmpty ? null : 'Hapus Semua',
                  onTrailingTap: viewModel.clearSearchHistory,
                ),
                const SizedBox(height: 12),
                if (state.searchHistory.isEmpty)
                  const _EmptySectionCard(text: 'Belum ada riwayat pencarian.')
                else
                  ...state.searchHistory.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SearchHistoryTile(
                        item: item,
                        onTap: () => _submitSearch(item),
                        onRemove: () => viewModel.removeSearchHistory(item),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                const SearchSectionHeader(title: 'Kategori'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SearchCategoryPill(
                      label: 'Semua',
                      icon: Icons.apps_rounded,
                      selected: state.discoverCategory == null,
                      onTap: () => viewModel.setDiscoverCategory(null),
                    ),
                    ...SearchViewModel.discoverCategories.map(
                      (category) => SearchCategoryPill(
                        label: category,
                        icon: _categoryIcons[category] ?? Icons.place_outlined,
                        selected: state.discoverCategory == category,
                        onTap: () => viewModel.setDiscoverCategory(category),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SearchSectionHeader(title: 'Sedang Tren'),
                const SizedBox(height: 12),
                if (trending.isEmpty)
                  const _EmptySectionCard(
                    text: 'Belum ada destinasi di kategori ini.',
                  )
                else
                  ...List.generate(trending.length, (index) {
                    final destination = trending[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TrendingDestinationTile(
                        rank: index + 1,
                        destination: destination,
                        onTap: () => _openDestination(destination),
                      ),
                    );
                  }),
                const SizedBox(height: 14),
                SearchSectionHeader(
                  title: 'Destinasi Populer',
                  trailing: 'Lihat Semua',
                  onTrailingTap: _openAllDestinations,
                ),
                const SizedBox(height: 12),
                if (popular.isEmpty)
                  const _EmptySectionCard(
                    text: 'Belum ada destinasi di kategori ini.',
                  )
                else
                  ...popular.map(
                    (destination) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PopularDestinationCard(
                        destination: destination,
                        isFavorite: state.favorites.contains(destination.id),
                        onTap: () => _openDestination(destination),
                        onFavoriteTap: () =>
                            viewModel.toggleFavorite(destination.id),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  final String text;

  const _EmptySectionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        border: Border.all(color: AppColors.slateBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 10,
          color: AppColors.slateTextMuted,
        ),
      ),
    );
  }
}
