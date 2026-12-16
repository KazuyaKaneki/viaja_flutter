import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/features/home/domain/models/home_section_style.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_section_style_view_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/network/network_status_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/event_hero_variant_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_missing_permission_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';

class MainNavigationScaffold extends ConsumerWidget {
  final int? routeTabIndex;

  const MainNavigationScaffold({super.key, this.routeTabIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(accountSyncProvider);
    final homeState = ref.watch(homeViewModelProvider);
    final homeViewModel = ref.read(homeViewModelProvider.notifier);

    final activeIndex = routeTabIndex ?? homeState.selectedNavIndex;

    if (routeTabIndex != null && routeTabIndex != homeState.selectedNavIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          homeViewModel.setNavIndex(routeTabIndex!);
        }
      });
    }

    void selectTab(int index) {
      homeViewModel.setNavIndex(index);
      GoRouter.maybeOf(context)?.go(AppRoutes.tabPath(index));
    }
    final isOnline = ref.watch(networkStatusProvider);
    final hideNavbar =
        activeIndex == 1 &&
        ref.watch(isExplorationNavbarHiddenProvider);

    Widget currentBody = const HomeMainView();
    if (activeIndex == 4) {
      currentBody = const ProfileMainView();
    } else if (activeIndex == 3) {
      currentBody = const FeedsMainView();
    } else if (activeIndex == 2) {
      currentBody = const HubMisiView(showBackButton: false);
    } else if (activeIndex == 1) {
      currentBody = const ExplorationMainView();
    } else {
      switch (homeState.variation) {
        case HomeVariation.main:
          currentBody = const HomeMainView();
          break;
        case HomeVariation.missingPermission:
          currentBody = const HomeMissingPermissionView();
          break;
      }
    }

    final Widget refreshableBody = activeIndex == 3
        // FeedsMainView already owns a RefreshIndicator; wrapping it again
        // shows two spinners on tablet/desktop.
        ? currentBody
        : RefreshIndicator(
            onRefresh: () =>
                _refreshSelectedTab(ref, activeIndex),
            child: currentBody,
          );

    final Widget tabBody =
        (DemoConfig.isDemoMenuVisible &&
            (activeIndex == 0 ||
                activeIndex == 2 ||
                activeIndex == 4))
        ? Stack(
            children: [
              Positioned.fill(child: refreshableBody),
              Positioned(
                right: 0,
                top: MediaQuery.sizeOf(context).height * 0.42,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (activeIndex == 0)
                      _buildStateSwitcher(
                        context,
                        ref,
                        homeState,
                        homeViewModel,
                      ),
                    const SizedBox(height: 6),
                    if (activeIndex == 4)
                      _buildProfileStyleSwitcher(ref)
                    else
                      _buildHeroSwitcher(
                        ref,
                        activeIndex == 2
                            ? EventHeroPlacement.hubMisi
                            : EventHeroPlacement.home,
                      ),
                  ],
                ),
              ),
            ],
          )
        : refreshableBody;

    final Widget activeTabBody = KeyedSubtree(
      key: ValueKey('main-tab-$activeIndex-${homeState.variation.name}'),
      child: tabBody,
    );

    final reducedMotion = AppMotion.isReducedMotion(context);
    final Widget animatedTabBody = _TabEntranceTransition(
      transitionKey: ValueKey('main-tab-$activeIndex-${homeState.variation.name}'),
      tabIndex: activeIndex,
      reducedMotion: reducedMotion,
      child: activeTabBody,
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            selectTab(0),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            selectTab(1),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            selectTab(2),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            selectTab(3),
        const SingleActivator(LogicalKeyboardKey.digit5, control: true): () =>
            selectTab(4),
        const SingleActivator(LogicalKeyboardKey.f5): () =>
            _refreshSelectedTab(ref, activeIndex),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_isEditingText()) return;
          if (activeIndex != 0) {
            selectTab(0);
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: AppColors.transparent,
            statusBarIconBrightness:
                (activeIndex == 0 ||
                    activeIndex == 2 ||
                    activeIndex == 3)
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness:
                (activeIndex == 0 ||
                    activeIndex == 2 ||
                    activeIndex == 3)
                ? Brightness.dark
                : Brightness.light,
          ),
          child: PopScope(
            canPop: activeIndex == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && activeIndex != 0) {
                selectTab(0);
              }
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenType = ResponsiveLayout.fromWidth(
                  constraints.maxWidth,
                );
                final useSideNav = screenType != ScreenType.mobile;
                final isDesktop = screenType == ScreenType.desktop;

                return Scaffold(
                  extendBody: !useSideNav,
                  backgroundColor: context.pageBg,
                  body: Column(
                    children: [
                      if (!isOnline) _buildOfflineBanner(context),
                      Expanded(
                        child: useSideNav
                            ? Row(
                                children: [
                                  _MainSideNavigationRail(
                                    selectedIndex: activeIndex,
                                    extended: isDesktop,
                                    onSelect: selectTab,
                                    onRefresh: () => _refreshSelectedTab(
                                      ref,
                                      activeIndex,
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: 1,
                                    thickness: 1,
                                    color: context.borderColor,
                                  ),
                                  Expanded(child: animatedTabBody),
                                ],
                              )
                            : animatedTabBody,
                      ),
                    ],
                  ),
                  bottomNavigationBar: useSideNav
                      ? null
                      : IgnorePointer(
                          ignoring: hideNavbar,
                          child: AnimatedSlide(
                            duration: reducedMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 240),
                            curve: AppMotion.easeDrawer,
                            offset: hideNavbar
                                ? const Offset(0, 1.5)
                                : Offset.zero,
                            child: AnimatedOpacity(
                              duration: reducedMotion
                                  ? const Duration(milliseconds: 120)
                                  : const Duration(milliseconds: 180),
                              opacity: hideNavbar ? 0.0 : 1.0,
                              child: _buildBottomNavbar(
                                homeState,
                                selectTab,
                              ),
                            ),
                          ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner(BuildContext context) {
    return Material(
      color: AppColors.slateTextDark,
      child: SafeArea(
        bottom: false,
        child: Container(
          key: const ValueKey('offline-connection-banner'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.wifi_off_rounded,
                color: Theme.of(context).colorScheme.surface,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tidak ada koneksi, menampilkan data terakhir',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// True while a text field (search, comment, form) owns the keyboard focus.
  /// Escape must not navigate away mid-edit.
  bool _isEditingText() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    return focusContext.widget is EditableText ||
        focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  Future<void> _refreshSelectedTab(WidgetRef ref, int selectedNavIndex) async {
    switch (selectedNavIndex) {
      case 0:
        await Future.wait([
          ref.read(accountSyncProvider.notifier).refresh(),
          ref.read(eventViewModelProvider.notifier).refreshFromServer(),
        ]);
        break;
      case 1:
        await ref.read(destinationDirectoryProvider.notifier).refresh();
        break;
      case 2:
        await Future.wait([
          ref.read(hubMisiViewModelProvider.notifier).refresh(),
          ref.read(eventViewModelProvider.notifier).refreshFromServer(),
        ]);
        break;
      case 3:
        await ref.read(feedsViewModelProvider.notifier).refreshFromServer();
        break;
      case 4:
        await ref.read(accountSyncProvider.notifier).refresh();
        break;
    }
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
        stateLabel = 'GPS Aktif';
        break;
      case HomeVariation.missingPermission:
        stateLabel = 'GPS Mati';
        break;
    }

    return PopupMenuButton<Object>(
      tooltip: 'Demo: $stateLabel',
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
            'Aktif: $stateLabel',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMuted,
            ),
          ),
        ),
        PopupMenuItem<Object>(
          enabled: false,
          height: 28,
          child: Text(
            'SIMULASI LOKASI',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.infoCyan,
            ),
          ),
        ),
        PopupMenuItem<Object>(
          key: const ValueKey('demo-gps-toggle'),
          value: state.variation == HomeVariation.missingPermission
              ? HomeVariation.main
              : HomeVariation.missingPermission,
          child: Text(
            state.variation == HomeVariation.missingPermission
                ? 'Aktifkan kembali GPS'
                : 'Simulasikan GPS mati',
          ),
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
        padding: const EdgeInsets.fromLTRB(6, 8, 4, 8),
        decoration: BoxDecoration(
          color: AppColors.slateTextDark.withValues(alpha: 0.55),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(12),
          ),
        ),
        child: Icon(
          Icons.layers_rounded,
          color: Theme.of(context).colorScheme.surface,
          size: 14,
        ),
      ),
    );
  }

  Widget _buildHeroSwitcher(WidgetRef ref, EventHeroPlacement placement) {
    final active = ref.watch(
      eventHeroVariantProvider.select((s) => s.variantFor(placement)),
    );
    final arrival = ref.watch(homeArrivalViewModelProvider);
    final sectionStyle = ref.watch(homeSectionStyleProvider);
    final isHome = placement == EventHeroPlacement.home;

    return PopupMenuButton<Object>(
      key: const ValueKey('demo-hero-switcher'),
      tooltip: 'Demo: Kartu Event',
      onSelected: (action) {
        if (action is _HeroVariantChoice) {
          ref
              .read(eventHeroVariantProvider.notifier)
              .setVariant(action.placement, action.variant);
        } else if (action == 'ARRIVAL_TOGGLE') {
          final arrivalNotifier = ref.read(
            homeArrivalViewModelProvider.notifier,
          );
          if (arrival.isAtDestination) {
            arrivalNotifier.leaveDestination();
          }
        } else if (action == 'ARRIVAL_RESET') {
          ref.read(homeArrivalViewModelProvider.notifier).reset();
        } else if (action is HomeSectionStyle) {
          ref.read(homeSectionStyleProvider.notifier).setStyle(action);
        }
      },
      itemBuilder: (context) => [
        ..._buildHeroVariantItems(
          isHome ? 'KARTU EVENT · HOME' : 'KARTU EVENT · HUB MISI',
          placement,
          active,
        ),
        if (isHome) ...[
          const PopupMenuDivider(),
          PopupMenuItem<Object>(
            enabled: false,
            height: 28,
            child: Text(
              'CHECK-IN HOME',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.successGreen,
              ),
            ),
          ),
          if (arrival.isAtDestination)
            const PopupMenuItem<Object>(
              value: 'ARRIVAL_TOGGLE',
              child: Text('Tinggalkan lokasi (kartu navigasi)'),
            ),
          const PopupMenuItem<Object>(
            value: 'ARRIVAL_RESET',
            child: Text('↺ Reset Check-in'),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<Object>(
            enabled: false,
            height: 28,
            child: Text(
              'BAGIAN BAWAH HOME',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.streakOrange,
              ),
            ),
          ),
          for (final style in HomeSectionStyle.values)
            PopupMenuItem<Object>(
              key: ValueKey('home-section-style-${style.name}'),
              value: style,
              child: Row(
                children: [
                  Icon(
                    style == sectionStyle
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: style == sectionStyle
                        ? AppColors.streakOrange
                        : AppColors.slateTextLight,
                  ),
                  const SizedBox(width: 8),
                  Text(style.displayName),
                ],
              ),
            ),
        ],
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 8, 4, 8),
        decoration: BoxDecoration(
          color: AppColors.slateTextDark.withValues(alpha: 0.55),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(12),
          ),
        ),
        child: const Icon(
          Icons.style_rounded,
          color: AppColors.cardWhite,
          size: 14,
        ),
      ),
    );
  }

  Widget _buildProfileStyleSwitcher(WidgetRef ref) {
    final active = ref.watch(profileStyleProvider);
    return PopupMenuButton<ProfileStyle>(
      key: const ValueKey('demo-profile-style-switcher'),
      tooltip: 'Demo: Tampilan Profil & Badge',
      onSelected: ref.read(profileStyleProvider.notifier).setStyle,
      itemBuilder: (context) => [
        PopupMenuItem<ProfileStyle>(
          enabled: false,
          height: 28,
          child: Text(
            'PROFIL & BADGE',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.brandBlue,
            ),
          ),
        ),
        for (final style in ProfileStyle.values)
          PopupMenuItem<ProfileStyle>(
            key: ValueKey('profile-style-${style.name}'),
            value: style,
            child: Row(
              children: [
                Icon(
                  style == active
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: style == active
                      ? AppColors.brandBlue
                      : AppColors.slateTextLight,
                ),
                const SizedBox(width: 8),
                Text(style.displayName),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 8, 4, 8),
        decoration: BoxDecoration(
          color: AppColors.slateTextDark.withValues(alpha: 0.55),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(12),
          ),
        ),
        child: const Icon(
          Icons.style_rounded,
          color: AppColors.cardWhite,
          size: 14,
        ),
      ),
    );
  }

  List<PopupMenuEntry<Object>> _buildHeroVariantItems(
    String title,
    EventHeroPlacement placement,
    EventHeroVariant active,
  ) {
    return [
      PopupMenuItem<Object>(
        enabled: false,
        height: 28,
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.infoCyanDark,
          ),
        ),
      ),
      for (final variant in EventHeroVariant.values)
        PopupMenuItem<Object>(
          key: ValueKey('hero-variant-${placement.name}-${variant.name}'),
          value: _HeroVariantChoice(placement, variant),
          child: Row(
            children: [
              Icon(
                variant == active
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 16,
                color: variant == active
                    ? AppColors.infoCyanDark
                    : AppColors.slateTextLight,
              ),
              const SizedBox(width: 8),
              Text(variant.displayName),
            ],
          ),
        ),
    ];
  }

  Widget _buildBottomNavbar(HomeState state, ValueChanged<int> onSelect) {
    return MainBottomNavBar(
      selectedIndex: state.selectedNavIndex,
      onSelect: onSelect,
    );
  }
}

class MainBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const MainBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const int navCount = 5;
    final double targetAlignX = -1.0 + (selectedIndex / (navCount - 1)) * 2.0;
    final reducedMotion = AppMotion.isReducedMotion(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 20),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, minHeight: 58),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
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
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      curve: AppMotion.easeInOut,
                      alignment: Alignment(targetAlignX, 0.0),
                      child: FractionallySizedBox(
                        widthFactor: 1 / navCount,
                        heightFactor: 1.0,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.brandBlue,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      _buildNavItem(
                        label: 'Beranda',
                        outlineIcon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        isSelected: selectedIndex == 0,
                        onTap: () => onSelect(0),
                      ),
                      _buildNavItem(
                        label: 'Jelajah',
                        outlineIcon: Icons.map_outlined,
                        activeIcon: Icons.map_rounded,
                        isSelected: selectedIndex == 1,
                        onTap: () => onSelect(1),
                      ),
                      _buildNavItem(
                        label: 'Misi',
                        outlineIcon: Icons.flag_outlined,
                        activeIcon: Icons.flag_rounded,
                        isSelected: selectedIndex == 2,
                        onTap: () => onSelect(2),
                      ),
                      _buildNavItem(
                        label: 'Feeds',
                        outlineIcon: Icons.groups_outlined,
                        activeIcon: Icons.groups_rounded,
                        isSelected: selectedIndex == 3,
                        onTap: () => onSelect(3),
                      ),
                      _buildNavItem(
                        label: 'Profil',
                        outlineIcon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        isSelected: selectedIndex == 4,
                        onTap: () => onSelect(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String label,
    required IconData outlineIcon,
    required IconData activeIcon,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: isSelected,
        excludeSemantics: true,
        child: AppPressable(
          pressedScale: AppMotion.navPressScale,
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: TweenAnimationBuilder<Color?>(
                  duration: const Duration(milliseconds: 200),
                  curve: AppMotion.easeOut,
                  tween: ColorTween(
                    begin: AppColors.slateTextLight,
                    end: isSelected
                        ? AppColors.cardWhite
                        : AppColors.slateTextLight,
                  ),
                  builder: (context, color, child) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedScale(
                          scale: isSelected ? 1.06 : 1.0,
                          duration: AppMotion.tabDuration,
                          curve: AppMotion.easeOut,
                          child: Icon(
                            isSelected ? activeIcon : outlineIcon,
                            color: color,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            height: 1.15,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MainSideNavigationRail extends StatelessWidget {
  final int selectedIndex;
  final bool extended;
  final ValueChanged<int> onSelect;
  final VoidCallback onRefresh;

  const _MainSideNavigationRail({
    required this.selectedIndex,
    required this.extended,
    required this.onSelect,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: extended ? 220 : 80,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                right: false,
                child: NavigationRail(
                  extended: extended,
                  minWidth: 80,
                  minExtendedWidth: 220,
                  backgroundColor: context.cardBg,
                  selectedIndex: selectedIndex.clamp(0, 4),
                  onDestinationSelected: onSelect,
                  useIndicator: true,
                  indicatorColor: AppColors.brandBlue,
                  selectedIconTheme: IconThemeData(
                    color: Theme.of(context).colorScheme.surface,
                    size: 22,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: AppColors.slateTextLight,
                    size: 22,
                  ),
                  selectedLabelTextStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                  unselectedLabelTextStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextLight,
                  ),
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: extended ? 16 : 8,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 38,
                          height: 38,
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        if (extended) ...[
                          const SizedBox(width: 10),
                          Text(
                            'Viaja',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('Beranda'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.map_outlined),
                      selectedIcon: Icon(Icons.map_rounded),
                      label: Text('Jelajah'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.flag_outlined),
                      selectedIcon: Icon(Icons.flag_rounded),
                      label: Text('Misi'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups_rounded),
                      label: Text('Feeds'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profil'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: IconButton(
                tooltip: 'Muat ulang',
                onPressed: onRefresh,
                color: AppColors.slateTextMuted,
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroVariantChoice {
  final EventHeroPlacement placement;
  final EventHeroVariant variant;

  const _HeroVariantChoice(this.placement, this.variant);
}

/// Incoming-only tab transition (`240ms`, `AppMotion.easeDrawer`) with
/// directional slide, scale, and fade while avoiding holding two heavy
/// `FlutterMap` tab trees mounted concurrently.
class _TabEntranceTransition extends StatefulWidget {
  final Key transitionKey;
  final int tabIndex;
  final bool reducedMotion;
  final Widget child;

  const _TabEntranceTransition({
    required this.transitionKey,
    required this.tabIndex,
    required this.reducedMotion,
    required this.child,
  });

  @override
  State<_TabEntranceTransition> createState() => _TabEntranceTransitionState();
}

class _TabEntranceTransitionState extends State<_TabEntranceTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  late final Animation<double> _fade;
  double _slideDirection = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.tabDuration,
      value: widget.reducedMotion ? 1.0 : 0.0,
    );
    _curved = CurvedAnimation(parent: _controller, curve: AppMotion.easeDrawer);
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );
    if (!widget.reducedMotion) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _TabEntranceTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transitionKey != widget.transitionKey) {
      if (widget.tabIndex > oldWidget.tabIndex) {
        _slideDirection = 1.0;
      } else if (widget.tabIndex < oldWidget.tabIndex) {
        _slideDirection = -1.0;
      } else {
        _slideDirection = 0.0;
      }
      if (widget.reducedMotion) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reducedMotion) {
      return widget.child;
    }
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(_fade),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(_slideDirection * 0.06, 0),
          end: Offset.zero,
        ).animate(_curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.975, end: 1.0).animate(_curved),
          child: widget.child,
        ),
      ),
    );
  }
}
