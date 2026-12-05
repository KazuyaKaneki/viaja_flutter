import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_discover_widgets.dart';

final explorationOtherRegionResultsProvider =
    Provider.family<List<Destination>, String>((ref, query) {
      ref.watch(searchViewModelProvider.select((s) => s.destinations));
      // Only hide what the nearby results already show; far destinations
      // filtered out by the radius are offered here.
      final shown = ref.watch(
        explorationViewModelProvider.select((s) => s.destinations),
      );
      final shownIds = {for (final d in shown) d.id};
      return ref
          .read(searchViewModelProvider.notifier)
          .destinationsMatching(query)
          .where((d) => !shownIds.contains(d.id))
          .toList(growable: false);
    });

class ExplorationOtherRegionResults extends ConsumerWidget {
  final List<Destination> destinations;

  const ExplorationOtherRegionResults({super.key, required this.destinations});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(
      searchViewModelProvider.select((s) => s.favorites),
    );
    final viewModel = ref.read(searchViewModelProvider.notifier);
    return Padding(
      key: const ValueKey('exploration-other-region-results'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.travel_explore_rounded,
                size: 18,
                color: AppColors.brandBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Di wilayah lain',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              Text(
                '${destinations.length} tempat',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Cocok dengan pencarianmu, tapi berada di luar wilayah peta saat ini.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (final destination in destinations)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PopularDestinationCard(
                key: ValueKey('other-region-${destination.id}'),
                destination: destination,
                isFavorite: favorites.contains(destination.id),
                onFavoriteTap: () => viewModel.toggleFavorite(destination.id),
                onTap: () => AppNav.push(
                  context,
                  AppRoutes.destination(destination.id),
                  fallback: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DestinationDetailView(destinationId: destination.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
