import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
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
      backgroundColor: context.isDarkMode
          ? context.pageBg
          : AppColors.coastalPageBg,
      body: Column(
        children: [
          JourneyAppBar(
            onBack: () => AppNav.maybePop(context),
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
                    decoration: BoxDecoration(
                      gradient: context.isDarkMode
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFF0A2540),
                                context.pageBg,
                              ],
                            )
                          : AppColors.coastalSkyHeaderGradient,
                    ),
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      4,
                      ResponsiveLayout.horizontalPadding(context),
                      10,
                    ),
                    child: ResponsiveCenter(
                      maxWidth: 1080,
                      child: JourneyHeroCard(state: state),
                    ),
                  ),
                  ResponsiveCenter(
                    maxWidth: 1080,
                    padding: EdgeInsets.fromLTRB(
                      ResponsiveLayout.horizontalPadding(context),
                      6,
                      ResponsiveLayout.horizontalPadding(context),
                      20,
                    ),
                    child: _buildBodyContent(context, ref, state),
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

  Widget _buildBodyContent(
    BuildContext context,
    WidgetRef ref,
    JourneyState state,
  ) {
    final screenType = ResponsiveLayout.of(context);
    final milestoneCard = JourneyMilestoneCard(state: state);
    final weeklyChartCard = JourneyWeeklyChartCard(state: state);
    final visitedListCard = JourneyVisitedListCard(
      state: state,
      onVisitTap: (visit) => _openVisit(context, ref, visit),
    );

    if (screenType == ScreenType.desktop) {
      return Column(
        children: [
          JourneyStatGrid(state: state),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    milestoneCard,
                    const SizedBox(height: 16),
                    weeklyChartCard,
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(flex: 6, child: visitedListCard),
            ],
          ),
        ],
      );
    }

    if (screenType == ScreenType.tablet) {
      return Column(
        children: [
          JourneyStatGrid(state: state),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: milestoneCard),
              const SizedBox(width: 16),
              Expanded(child: weeklyChartCard),
            ],
          ),
          const SizedBox(height: 16),
          visitedListCard,
        ],
      );
    }

    return Column(
      children: [
        JourneyStatGrid(state: state),
        const SizedBox(height: 16),
        milestoneCard,
        const SizedBox(height: 16),
        weeklyChartCard,
        const SizedBox(height: 16),
        visitedListCard,
      ],
    );
  }

  void _openVisit(BuildContext context, WidgetRef ref, JourneyVisit visit) {
    final destinationId = visit.destinationId;
    if (visit.target == JourneyVisitTarget.detail && destinationId != null) {
      AppNav.push(
        context,
        AppRoutes.destination(destinationId),
        builder: (_) => DestinationDetailView(destinationId: destinationId),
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
    AppNav.popToRoot(
      context,
      goLocation: AppRoutes.tabPath(_explorationTabIndex),
    );
  }

  Future<void> _share(BuildContext context, String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final snackBg = context.isDarkMode
        ? context.elevatedBg
        : AppColors.slateTextDark;
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: snackBg,
          content: Text(
            'Teks perjalanan disalin. Bagikan ke temanmu!',
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.white),
          ),
        ),
      );
  }
}
