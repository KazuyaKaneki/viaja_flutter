import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';

const int explorationNavIndex = 1;

void openExplorationResults(
  BuildContext context,
  WidgetRef ref, {
  required String query,
  ExplorationTab? tab,
}) {
  FocusScope.of(context).unfocus();
  ref
      .read(explorationViewModelProvider.notifier)
      .showSearchResults(query: query, tab: tab);
  ref.read(homeViewModelProvider.notifier).setNavIndex(explorationNavIndex);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

void openSearchEntry(BuildContext context) {
  AppNav.push(
    context,
    AppRoutes.search,
    fallback: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SearchEntryView())),
  );
}

Future<bool> showExplorationFilter(BuildContext context) async {
  final applied = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    constraints: ResponsiveLayout.sheetConstraints(context),
    builder: (context) => const ExplorationFilterModal(),
  );
  return applied ?? false;
}
