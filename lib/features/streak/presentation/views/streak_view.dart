import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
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
      backgroundColor: AppColors.coastalPageBg,
      body: Column(
        children: [
          StreakAppBar(
            onBack: () => Navigator.of(context).maybePop(),
            onShare: () => _share(context, state.shareText),
          ),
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
                    decoration: const BoxDecoration(
                      gradient: AppColors.coastalSkyHeaderGradient,
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: StreakHeroCard(state: state),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    child: Column(
                      children: [
                        StreakWeekCard(state: state),
                        const SizedBox(height: 16),
                        StreakTargetCard(state: state),
                        const SizedBox(height: 16),
                        StreakShieldCard(
                          state: state,
                          onShowInfo: () => showStreakShieldInfo(context, state),
                        ),
                        const SizedBox(height: 16),
                        StreakCalendarCard(
                          state: state,
                          onPreviousMonth: viewModel.showPreviousMonth,
                          onNextMonth: viewModel.showNextMonth,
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
      bottomNavigationBar: StreakBottomBar(
        onCompleteMission: () => _goToTab(context, ref, _hubMisiTabIndex),
        onFindDestination: () => _goToTab(context, ref, _explorationTabIndex),
      ),
    );
  }

  void _goToTab(BuildContext context, WidgetRef ref, int index) {
    ref.read(homeViewModelProvider.notifier).setNavIndex(index);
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
            'Teks streak disalin. Bagikan ke temanmu!',
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.white),
          ),
        ),
      );
  }
}
