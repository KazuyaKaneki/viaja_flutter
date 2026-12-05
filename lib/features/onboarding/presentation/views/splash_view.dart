import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';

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
        fallback: () => Navigator.of(context)
            .pushReplacement(MaterialPageRoute(builder: (_) => target)),
      );
    });
  }

  void _skipOnboarding() {
    _hasRouted = true;
    ref.read(sessionProvider.notifier).completeOnboarding();
    AppNav.pushReplacement(
      context,
      AppRoutes.welcome,
      fallback: () => Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const WelcomeView())),
    );
  }

  void _startOnboarding() {
    _hasRouted = true;
    AppNav.pushReplacement(
      context,
      AppRoutes.onboarding,
      fallback: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingView()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoCircleSize = (screenWidth * 0.42).clamp(150.0, 180.0);
    final session = ref.watch(sessionProvider).value;
    final showActions =
        session != null && !session.isLoggedIn && !session.hasSeenOnboarding;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.screenGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final mountainHeight = (constraints.maxHeight * 0.18).clamp(
                96.0,
                160.0,
              );
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: ResponsiveCenter(
                    maxWidth: 480,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: 12),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppLogo(
                              variant: AppLogoVariant.noBackground,
                              size: logoCircleSize,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Viaja!',
                              style: GoogleFonts.poppins(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: AppColors.cardWhite,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child: Text(
                                'Menjelajah destinasi impianmu dengan mudah dan nyaman.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.cardWhite.withValues(
                                    alpha: 0.90,
                                  ),
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(32),
                            ),
                            child: Image.asset(
                              'assets/images/mountain-welcome.png',
                              width: double.infinity,
                              height: mountainHeight,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Visibility(
                            visible: showActions,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _startOnboarding,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.cardWhite,
                                      foregroundColor: AppColors.brandBlue,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      'Mulai',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandBlue,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardWhite.withValues(
                                      alpha: 0.18,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.cardWhite.withValues(
                                        alpha: 0.35,
                                      ),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: TextButton(
                                    onPressed: _skipOnboarding,
                                    style: TextButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      'Lewati',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.cardWhite,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                );
            },
          ),
        ),
      ),
    );
  }
}
