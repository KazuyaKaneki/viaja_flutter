import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_app_bar.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_bottom_bar.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_hero_card.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_milestone_card.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_stat_grid.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_visited_list_card.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_weekly_chart_card.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

class JourneyView extends ConsumerWidget {
  const JourneyView({super.key});

  static const int _explorationTabIndex = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(journeyViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.coastalPageBg,
      body: Column(
        children: [
          JourneyAppBar(
            onBack: () => Navigator.of(context).maybePop(),
            onShare: () => _share(context, state.shareText),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(serverJourneyProvider.notifier).refresh();
              },
              child: ListView(
                key: const ValueKey('journey-scroll'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.coastalSkyHeaderGradient,
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: JourneyHeroCard(state: state),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    child: Column(
                      children: [
                        JourneyStatGrid(state: state),
                        const SizedBox(height: 16),
                        JourneyMilestoneCard(state: state),
                        const SizedBox(height: 16),
                        JourneyWeeklyChartCard(state: state),
                        const SizedBox(height: 16),
                        JourneyVisitedListCard(
                          state: state,
                          onVisitTap: (visit) => _openVisit(context, ref, visit),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: JourneyBottomBar(
        onExplore: () => _goToExploration(context, ref),
      ),
    );
  }

  void _openVisit(BuildContext context, WidgetRef ref, JourneyVisit visit) {
    final destinationId = visit.destinationId;
    if (visit.target == JourneyVisitTarget.detail && destinationId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DestinationDetailView(destinationId: destinationId),
        ),
      );
      return;
    }
    if (destinationId != null) {
      ref
          .read(explorationFocusDestinationProvider.notifier)
          .focus(destinationId);
    }
    _goToExploration(context, ref);
  }

  void _goToExploration(BuildContext context, WidgetRef ref) {
    ref.read(homeViewModelProvider.notifier).setNavIndex(_explorationTabIndex);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _share(BuildContext context, String text) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.slateTextDark,
          content: Text(
            'Teks perjalanan disalin. Bagikan ke temanmu!',
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.white),
          ),
        ),
      );
  }
}
