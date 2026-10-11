import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/filter_search_modal.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';

class SearchEntryView extends ConsumerStatefulWidget {
  final bool isFromHome;

  const SearchEntryView({
    super.key,
    this.isFromHome = false,
  });

  @override
  ConsumerState<SearchEntryView> createState() => _SearchEntryViewState();
}

class _SearchEntryViewState extends ConsumerState<SearchEntryView> {
  late final TextEditingController _controller;
  final Set<String> _hiddenPopularSearches = {};
  bool _showAllPopular = false;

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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);
    final popularSearches = viewModel.popularSearches
        .where((item) => !_hiddenPopularSearches.contains(item))
        .toList(growable: false);
    final visiblePopularSearches = _showAllPopular
        ? popularSearches
        : popularSearches.take(2).toList(growable: false);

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
              child: Column(
                children: [
                  _SearchListCard(
                    title: 'Riwayat Pencarian',
                    icon: Icons.schedule_rounded,
                    actionLabel:
                        state.searchHistory.isEmpty ? null : 'Hapus Semua',
                    onAction: viewModel.clearSearchHistory,
                    items: state.searchHistory,
                    emptyLabel: 'Belum ada riwayat pencarian.',
                    onSelect: _submitSearch,
                    onRemove: viewModel.removeSearchHistory,
                  ),
                  const SizedBox(height: 12),
                  _SearchListCard(
                    title: 'Paling Banyak Dicari',
                    icon: Icons.bar_chart_rounded,
                    actionLabel: popularSearches.length > 2
                        ? _showAllPopular
                            ? 'Tampilkan Sedikit'
                            : 'Lihat Semua'
                        : null,
                    onAction: () => setState(
                      () => _showAllPopular = !_showAllPopular,
                    ),
                    items: visiblePopularSearches,
                    emptyLabel: 'Belum ada pencarian populer.',
                    onSelect: _submitSearch,
                    onRemove: (item) => setState(
                      () => _hiddenPopularSearches.add(item),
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

class _SearchListCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback onAction;
  final List<String> items;
  final String emptyLabel;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRemove;

  const _SearchListCard({
    required this.title,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
    required this.items,
    required this.emptyLabel,
    required this.onSelect,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 9, 7),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.brandBlue, size: 13),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (actionLabel != null)
                InkWell(
                  onTap: onAction,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    child: Text(
                      actionLabel!,
                      style: GoogleFonts.poppins(
                        color: AppColors.slateTextMuted,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 12, 2, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  emptyLabel,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextMuted,
                    fontSize: 10,
                  ),
                ),
              ),
            )
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              return Column(
                children: [
                  if (index > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.slateDivider,
                    ),
                  _SearchTermTile(
                    label: item,
                    onTap: () => onSelect(item),
                    onRemove: () => onRemove(item),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _SearchTermTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _SearchTermTile({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31,
      child: Row(
        children: [
          Container(
              width: 18,
              height: 18,
            decoration: const BoxDecoration(
              color: AppColors.brandBluePastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: AppColors.brandBlue,
              size: 10,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: AppColors.slateTextDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 22, height: 26),
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.slateTextLight,
              size: 14,
            ),
          ),
        ],
      ),
    );
  }
}
