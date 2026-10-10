import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_missing_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_secondary_v2_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_secondary_view.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';

class MainNavigationScaffold extends ConsumerWidget {
  const MainNavigationScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final homeViewModel = ref.read(homeViewModelProvider.notifier);

    Widget currentBody = const HomeMainView();
    if (homeState.selectedNavIndex == 2) {
      currentBody = const HubMisiView(showBackButton: false);
    } else if (homeState.selectedNavIndex == 1) {
      currentBody = const SearchMainView();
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
      backgroundColor: AppColors.cardWhite,
      body: homeState.selectedNavIndex == 1
          ? currentBody
          : SafeArea(child: currentBody),
      floatingActionButton: homeState.selectedNavIndex == 0
          ? _buildStateSwitcher(homeState, homeViewModel)
          : null,
      bottomNavigationBar: _buildBottomNavbar(homeState, homeViewModel),
    );
  }

  Widget _buildStateSwitcher(HomeState state, HomeViewModel viewModel) {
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

    return PopupMenuButton<HomeVariation>(
      onSelected: (variation) => viewModel.setVariation(variation),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: HomeVariation.main,
          child: Text('Home Main (Active Event)'),
        ),
        const PopupMenuItem(
          value: HomeVariation.secondary,
          child: Text('Home Secondary (En Route)'),
        ),
        const PopupMenuItem(
          value: HomeVariation.secondaryV2,
          child: Text('Home Secondary V2 (Arrived)'),
        ),
        const PopupMenuItem(
          value: HomeVariation.missingPermission,
          child: Text('Home Missing Permission (GPS Off)'),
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
            const Icon(Icons.layers_rounded, color: AppColors.cardWhite, size: 14),
            const SizedBox(width: 5),
            Text(
              stateLabel,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.cardWhite, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavbar(HomeState state, HomeViewModel viewModel) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 7, 18, 24),
        child: SizedBox(
          height: 54,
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: Icons.home_outlined,
                      isSelected: state.selectedNavIndex == 0,
                      onTap: () => viewModel.setNavIndex(0),
                    ),
                    _buildNavItem(
                      icon: Icons.map_outlined,
                      isSelected: state.selectedNavIndex == 1,
                      onTap: () => viewModel.setNavIndex(1),
                    ),
                    _buildNavItem(
                      icon: Icons.flag_outlined,
                      isSelected: state.selectedNavIndex == 2,
                      onTap: () => viewModel.setNavIndex(2),
                    ),
                    _buildNavItem(
                      icon: Icons.groups_outlined,
                      isSelected: state.selectedNavIndex == 3,
                      onTap: null,
                    ),
                    _buildNavItem(
                      icon: Icons.person_outline_rounded,
                      isSelected: state.selectedNavIndex == 4,
                      onTap: null,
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
    required IconData icon,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBlue : AppColors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.cardWhite : AppColors.slateTextLight,
          size: 24,
        ),
      ),
    );
  }
}
