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

class MainNavigationScaffold extends ConsumerWidget {
  const MainNavigationScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final homeViewModel = ref.read(homeViewModelProvider.notifier);

    Widget currentBody = const HomeMainView();
    if (homeState.selectedNavIndex == 2) {
      currentBody = const HubMisiView(showBackButton: false);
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            currentBody,
            if (homeState.selectedNavIndex == 0)
              Positioned(
                top: 70,
                right: 20,
                child: _buildStateSwitcher(homeState, homeViewModel),
              ),
          ],
        ),
      ),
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
          color: const Color(0xFF0F172A).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.layers_rounded, color: Colors.white, size: 14),
            const SizedBox(width: 5),
            Text(
              stateLabel,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavbar(HomeState state, HomeViewModel viewModel) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              index: 0,
              icon: Icons.home_filled,
              label: 'Beranda',
              isSelected: state.selectedNavIndex == 0,
              onTap: () => viewModel.setNavIndex(0),
            ),
            _buildNavItem(
              index: 1,
              icon: Icons.search_rounded,
              label: 'Cari',
              isSelected: false,
              onTap: null,
            ),
            _buildNavItem(
              index: 2,
              icon: Icons.flag_rounded,
              label: 'Misi',
              isSelected: state.selectedNavIndex == 2,
              onTap: () => viewModel.setNavIndex(2),
            ),
            _buildNavItem(
              index: 3,
              icon: Icons.explore_outlined,
              label: 'Feeds',
              isSelected: false,
              onTap: null,
            ),
            _buildNavItem(
              index: 4,
              icon: Icons.person_outline_rounded,
              label: 'Profil',
              isSelected: false,
              onTap: null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final color = isSelected ? AppColors.buttonBlue : const Color(0xFF94A3B8);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
