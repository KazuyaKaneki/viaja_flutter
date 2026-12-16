import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_app_bar.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_bottom_bar.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_calendar_card.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_hero_card.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_shield_card.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_target_card.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_week_card.dart';

class StreakView extends ConsumerWidget {
  const StreakView({super.key});

  static const int _hubMisiTabIndex = 2;
  static const int _explorationTabIndex = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(streakViewModelProvider);
    final viewModel = ref.read(streakViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: context.isDarkMode
          ? context.pageBg
          : AppColors.coastalPageBg,
      body: Column(
        children: [
          StreakAppBar(onBack: () => AppNav.maybePop(context)),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(serverStreakProvider.notifier).refresh();
              },
              child: ListView(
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
                      child: StreakHeroCard(state: state),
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
                    child: _buildBodyContent(context, state, viewModel),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StreakBottomBar(
        onCompleteMission: () => _goToTab(context, ref, _hubMisiTabIndex),
        onFindDestination: () => _goToTab(context, ref, _explorationTabIndex),
      ),
    );
  }

  Widget _buildBodyContent(
    BuildContext context,
    StreakState state,
    StreakViewModel viewModel,
  ) {
    final screenType = ResponsiveLayout.of(context);
    final weekCard = StreakWeekCard(state: state);
    final targetCard = StreakTargetCard(state: state);
    final shieldCard = StreakShieldCard(
      state: state,
      onShowInfo: () => showStreakShieldInfo(context, state),
    );
    final calendarCard = StreakCalendarCard(
      state: state,
      onPreviousMonth: viewModel.showPreviousMonth,
      onNextMonth: viewModel.showNextMonth,
    );

    if (screenType == ScreenType.desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              children: [
                weekCard,
                const SizedBox(height: 16),
                targetCard,
                const SizedBox(height: 16),
                shieldCard,
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 5, child: calendarCard),
        ],
      );
    }

    if (screenType == ScreenType.tablet) {
      return Column(
        children: [
          weekCard,
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: targetCard),
              const SizedBox(width: 16),
              Expanded(child: shieldCard),
            ],
          ),
          const SizedBox(height: 16),
          calendarCard,
        ],
      );
    }

    return Column(
      children: [
        weekCard,
        const SizedBox(height: 16),
        targetCard,
        const SizedBox(height: 16),
        shieldCard,
        const SizedBox(height: 16),
        calendarCard,
      ],
    );
  }

  void _goToTab(BuildContext context, WidgetRef ref, int index) {
    ref.read(homeViewModelProvider.notifier).setNavIndex(index);
    AppNav.popToRoot(context, goLocation: AppRoutes.tabPath(index));
  }
}
