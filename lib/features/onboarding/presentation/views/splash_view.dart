import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/onboarding/presentation/widgets/alpine_mountain_illustration.dart';
import 'package:viaja_app/features/onboarding/presentation/widgets/onboarding_snowfall_background.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  bool _hasRouted = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<UserSession>>(sessionProvider, (
      previous,
      next,
    ) {
      final session = next.value;
      if (session != null) _routeFromSession(session);
    }, fireImmediately: true);
  }

  void _routeFromSession(UserSession session) {
    if (_hasRouted) return;
    String? route;
    Widget? destination;
    if (session.isLoggedIn && session.hasAccessToken) {
      if (session.hasCompletedPermissions) {
        route = AppRoutes.home;
        destination = const MainNavigationScaffold();
      } else {
        route = AppRoutes.locationPermission;
        destination = const LocationPermissionView();
      }
    } else if (session.hasSeenOnboarding) {
      route = AppRoutes.welcome;
      destination = const WelcomeView();
    }
    if (route == null || destination == null) return;
    _hasRouted = true;
    final targetRoute = route;
    final target = destination;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppNav.go(
        context,
        targetRoute,
        builder: (_) => target,
        clearStack: false,
      );
    });
  }

  void _skipOnboarding() {
    _hasRouted = true;
    ref.read(sessionProvider.notifier).completeOnboarding();
    AppNav.pushReplacement(
      context,
      AppRoutes.welcome,
      builder: (_) => const WelcomeView(),
    );
  }

  void _startOnboarding() {
    _hasRouted = true;
    AppNav.pushReplacement(
      context,
      AppRoutes.onboarding,
      builder: (_) => const OnboardingView(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveLayout.of(context);
    final isDesktop = screenType == ScreenType.desktop;
    final session = ref.watch(sessionProvider).value;
    final showActions =
        session != null && !session.isLoggedIn && !session.hasSeenOnboarding;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: isDesktop ? context.pageBg : context.cardBg,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (isDesktop) {
              return _buildDesktopLayout(constraints, showActions);
            }

            final heroHeight = (constraints.maxHeight * 0.60).clamp(
              340.0,
              540.0,
            );
            final mountainHeight = (heroHeight * 0.43).clamp(150.0, 232.0);
            final mediaBottom = MediaQuery.paddingOf(context).bottom;
            final minPanelHeight =
                (constraints.maxHeight - heroHeight - mediaBottom).clamp(
                  240.0,
                  double.infinity,
                );

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: heroHeight,
                      child: _SplashSnowfallHero(
                        heroHeight: heroHeight,
                        mountainHeight: mountainHeight,
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: context.cardBg,
                      child: SafeArea(
                        top: false,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: minPanelHeight,
                          ),
                          child: ResponsiveCenter(
                            maxWidth: 480,
                            alignment: Alignment.topLeft,
                            padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
                            child: _SplashActionPanel(
                              showActions: showActions,
                              onStart: _startOnboarding,
                              onSkip: _skipOnboarding,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BoxConstraints constraints, bool showActions) {
    final panelHeight = (constraints.maxHeight - 80).clamp(480.0, 620.0);
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: ResponsiveCenter(
            maxWidth: 960,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Container(
              height: panelHeight,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: context.isDarkMode
                        ? Colors.black.withValues(alpha: 0.35)
                        : AppColors.onboardingShadow,
                    blurRadius: 36,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: _SplashSnowfallHero(
                      heroHeight: panelHeight,
                      mountainHeight: (panelHeight * 0.42).clamp(180.0, 240.0),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 36,
                        vertical: 40,
                      ),
                      child: _SplashActionPanel(
                        showActions: showActions,
                        onStart: _startOnboarding,
                        onSkip: _skipOnboarding,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashSnowfallHero extends StatelessWidget {
  final double heroHeight;
  final double mountainHeight;

  const _SplashSnowfallHero({
    required this.heroHeight,
    required this.mountainHeight,
  });

  @override
  Widget build(BuildContext context) {
    final topBrandGap = (heroHeight * 0.12).clamp(20.0, 62.0);
    return OnboardingSnowfallBackground(
      showLowerFlake: false,
      calmTextZone: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AlpineMountainIllustration(height: mountainHeight),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: topBrandGap),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.onboardingShadow,
                            blurRadius: 28,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: AppLogo(
                          variant: AppLogoVariant.noBackground,
                          size: 86,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Viaja',
                      style: GoogleFonts.poppins(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                        letterSpacing: -0.8,
                        height: 1.08,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashActionPanel extends StatelessWidget {
  final bool showActions;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  const _SplashActionPanel({
    required this.showActions,
    required this.onStart,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Cari tempat baru\ndi sekitarmu',
              style: GoogleFonts.poppins(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
                letterSpacing: -0.5,
                height: 1.24,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Lihat destinasi wisata di peta dan simpan perjalananmu langsung dari ponsel.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: context.textSecondary,
                height: 1.55,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Visibility(
          visible: showActions,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.brandColor,
                    foregroundColor: context.isDarkMode
                        ? const Color(0xFF082F49)
                        : AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Mulai',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.isDarkMode
                          ? const Color(0xFF082F49)
                          : AppColors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(88, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(
                    'Lewati',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
