import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_dimensions.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_discover_widgets.dart';

class SearchEntryView extends ConsumerStatefulWidget {
  const SearchEntryView({super.key});

  @override
  ConsumerState<SearchEntryView> createState() => _SearchEntryViewState();
}

class _SearchEntryViewState extends ConsumerState<SearchEntryView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(explorationViewModelProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final query = value.trim();
    ref.read(searchViewModelProvider.notifier).recordSearch(query);
    openExplorationResults(context, ref, query: query);
  }

  Future<void> _openFilter() async {
    final applied = await showExplorationFilter(context);
    if (!applied || !mounted) return;
    openExplorationResults(context, ref, query: _controller.text.trim());
  }

  void _openAllDestinations() {
    openExplorationResults(
      context,
      ref,
      query: '',
      tab: ExplorationTab.popular,
    );
  }

  void _openDestination(Destination destination) {
    FocusScope.of(context).unfocus();
    AppNav.push(
      context,
      AppRoutes.destination(destination.id),
      fallback: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              DestinationDetailView(destinationId: destination.id),
        ),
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
              onClear: _controller.clear,
              onFilterTap: _openFilter,
            ),
          ),
          Expanded(
            child: ResponsiveCenter(
              maxWidth: 860,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.searchHorizontalPadding,
                  20,
                  AppDimensions.searchHorizontalPadding,
                  24,
                ),
                children: [
                  SearchSectionHeader(
                    title: 'Pencarian Terakhir',
                    trailing: state.searchHistory.isEmpty
                        ? null
                        : 'Hapus Semua',
                    onTrailingTap: viewModel.clearSearchHistory,
                  ),
                  const SizedBox(height: 12),
                  if (state.searchHistory.isEmpty)
                    const _EmptySectionCard(
                      text: 'Belum ada riwayat pencarian.',
                    )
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
                  const SearchSectionHeader(title: 'Sedang Tren'),
                  const SizedBox(height: 12),
                  if (trending.isEmpty)
                    const _EmptySectionCard(
                      text: 'Belum ada destinasi untuk ditampilkan.',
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
                      text: 'Belum ada destinasi untuk ditampilkan.',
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
