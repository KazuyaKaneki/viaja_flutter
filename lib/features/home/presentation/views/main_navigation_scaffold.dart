import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_missing_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_secondary_v2_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_secondary_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';

class MainNavigationScaffold extends ConsumerWidget {
  const MainNavigationScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final homeViewModel = ref.read(homeViewModelProvider.notifier);
    final hideNavbar = homeState.selectedNavIndex == 1 &&
        ref.watch(isExplorationNavbarHiddenProvider);

    Widget currentBody = const HomeMainView();
    if (homeState.selectedNavIndex == 3) {
      currentBody = const FeedsMainView();
    } else if (homeState.selectedNavIndex == 2) {
      currentBody = const HubMisiView(showBackButton: false);
    } else if (homeState.selectedNavIndex == 1) {
      currentBody = const ExplorationMainView();
    } else if (homeState.selectedNavIndex == 3) {
      currentBody = const FeedsMainView();
    } else if (homeState.selectedNavIndex == 4) {
      currentBody = const ProfileMainView();
    } else {
      switch (homeState.variation) {
        case HomeVariation.main:
          currentBody = const HomeMainView();
          break;
        case HomeVariation.secondary:
          currentBody = const HomeSecondaryView();
          break;
        case HomeVariation.secondaryV2:
          currentBody = const HomeSecondaryV2View();
          break;
        case HomeVariation.missingPermission:
          currentBody = const HomeMissingPermissionView();
          break;
      }
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.pageBackground,
      body: homeState.selectedNavIndex == 0
          ? SafeArea(bottom: false, child: currentBody)
          : currentBody,
      floatingActionButton:
          (DemoConfig.isDemoMenuVisible && homeState.selectedNavIndex == 0)
          ? _buildStateSwitcher(context, ref, homeState, homeViewModel)
          : null,
      bottomNavigationBar: IgnorePointer(
        ignoring: hideNavbar,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOutCubic,
          offset: hideNavbar ? const Offset(0, 1.5) : Offset.zero,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: hideNavbar ? 0.0 : 1.0,
            child: _buildBottomNavbar(homeState, homeViewModel),
          ),
        ),
      ),
    );
  }

  Widget _buildStateSwitcher(
    BuildContext context,
    WidgetRef ref,
    HomeState state,
    HomeViewModel viewModel,
  ) {
    String stateLabel;
    switch (state.variation) {
      case HomeVariation.main:
        stateLabel = 'Main';
        break;
      case HomeVariation.secondary:
        stateLabel = 'Secondary';
        break;
      case HomeVariation.secondaryV2:
        stateLabel = 'Secondary V2';
        break;
      case HomeVariation.missingPermission:
        stateLabel = 'GPS Off';
        break;
    }

    return PopupMenuButton<Object>(
      onSelected: (action) {
        if (action is HomeVariation) {
          viewModel.setVariation(action);
        } else if (action is EventDemoScenario) {
          ref.read(eventViewModelProvider.notifier).applyScenario(action);
        } else if (action == 'RESET_EVENT') {
          ref.read(eventViewModelProvider.notifier).resetEvent();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<Object>(
          enabled: false,
          height: 28,
          child: Text(
            'VARIASI HOME',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.infoCyan,
            ),
          ),
        ),
        const PopupMenuItem<Object>(
          value: HomeVariation.main,
          child: Text('Home Main (Active Event)'),
        ),
        const PopupMenuItem<Object>(
          value: HomeVariation.secondary,
          child: Text('Home Secondary (En Route)'),
        ),
        const PopupMenuItem<Object>(
          value: HomeVariation.secondaryV2,
          child: Text('Home Secondary V2 (Arrived)'),
        ),
        const PopupMenuItem<Object>(
          value: HomeVariation.missingPermission,
          child: Text('Home Missing Permission (GPS Off)'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<Object>(
          enabled: false,
          height: 28,
          child: Text(
            'DEMO EVENT',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.rewardAmber,
            ),
          ),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.awal,
          child: Text('1. Awal (Berjalan, 0 Kunci)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.satuKunci,
          child: Text('2. Satu Kunci (Rank #2)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.duaKunci,
          child: Text('3. Dua Kunci (Rank #1)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.tigaKunci,
          child: Text('4. Tiga Kunci (Lengkap)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.selesaiPeserta,
          child: Text('5. Selesai: Peserta (+100 XP)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.selesaiPemegangKunci,
          child: Text('6. Selesai: Kunci (+300 XP)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.selesaiPemenang,
          child: Text('7. Selesai: Pemenang (+500 XP)'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.selesaiTanpaPemenang,
          child: Text('8. Selesai: Tanpa Pemenang'),
        ),
        const PopupMenuItem<Object>(
          value: EventDemoScenario.selesaiXpSudahDiklaim,
          child: Text('9. Selesai: XP Sudah Diklaim'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<Object>(
          value: 'RESET_EVENT',
          child: Text('↺ Reset Event ke Awal'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.slateTextDark.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.layers_rounded,
              color: AppColors.cardWhite,
              size: 14,
            ),
            const SizedBox(width: 5),
            Text(
              stateLabel,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              color: AppColors.cardWhite,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavbar(HomeState state, HomeViewModel viewModel) {
    const int navCount = 5;
    final double targetAlignX =
        -1.0 + (state.selectedNavIndex / (navCount - 1)) * 2.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 7, 18, 24),
        child: SizedBox(
          height: 56,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 350),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment(targetAlignX, 0.0),
                      child: FractionallySizedBox(
                        widthFactor: 1 / navCount,
                        child: Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.brandBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(
                          outlineIcon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          isSelected: state.selectedNavIndex == 0,
                          onTap: () => viewModel.setNavIndex(0),
                        ),
                        _buildNavItem(
                          outlineIcon: Icons.map_outlined,
                          activeIcon: Icons.map_rounded,
                          isSelected: state.selectedNavIndex == 1,
                          onTap: () => viewModel.setNavIndex(1),
                        ),
                        _buildNavItem(
                          outlineIcon: Icons.flag_outlined,
                          activeIcon: Icons.flag_rounded,
                          isSelected: state.selectedNavIndex == 2,
                          onTap: () => viewModel.setNavIndex(2),
                        ),
                        _buildNavItem(
                          outlineIcon: Icons.groups_outlined,
                          activeIcon: Icons.groups_rounded,
                          isSelected: state.selectedNavIndex == 3,
                          onTap: () => viewModel.setNavIndex(3),
                        ),
                        _buildNavItem(
                          outlineIcon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          isSelected: state.selectedNavIndex == 4,
                          onTap: () => viewModel.setNavIndex(4),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData outlineIcon,
    required IconData activeIcon,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: SizedBox(
        width: 50,
        height: 50,
        child: Center(
          child: TweenAnimationBuilder<Color?>(
            duration: const Duration(milliseconds: 250),
            tween: ColorTween(
              begin: AppColors.slateTextLight,
              end: isSelected ? AppColors.cardWhite : AppColors.slateTextLight,
            ),
            builder: (context, color, child) {
              return Icon(
                isSelected ? activeIcon : outlineIcon,
                color: color,
                size: 24,
              );
            },
          ),
        ),
      ),
    );
  }
}
