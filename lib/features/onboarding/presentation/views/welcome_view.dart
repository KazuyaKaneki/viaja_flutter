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
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';

class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenType = ResponsiveLayout.of(context);
    final isDesktop = screenType == ScreenType.desktop;
    final isTablet = screenType == ScreenType.tablet;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: context.pageBg,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (isDesktop) {
              return _buildDesktopLayout(context, ref, constraints);
            }

            final heroHeight = (constraints.maxHeight * 0.56).clamp(
              340.0,
              470.0,
            );
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: heroHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/welcome_nusantara_hero.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: AppColors.screenGradient,
                                ),
                              );
                            },
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              height: 180,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.coastalSkyDeep.withValues(
                                      alpha: 0.9,
                                    ),
                                    AppColors.coastalSkyDeep.withValues(
                                      alpha: 0.45,
                                    ),
                                    AppColors.coastalSkyDeep.withValues(
                                      alpha: 0.0,
                                    ),
                                  ],
                                  stops: const [0.0, 0.65, 1.0],
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 165,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    context.pageBg.withValues(alpha: 0.0),
                                    context.pageBg.withValues(alpha: 0.85),
                                    context.pageBg,
                                  ],
                                  stops: const [0.0, 0.72, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight -
                              MediaQuery.paddingOf(context).vertical,
                        ),
                        child: ResponsiveCenter(
                          maxWidth: isTablet ? 540 : double.infinity,
                          alignment: Alignment.topCenter,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Padding(
                                padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                                child: _WelcomeBrandHeader(),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  220,
                                  20,
                                  24,
                                ),
                                child: _WelcomeActionCard(
                                  onLogin: () => _goToLogin(context, ref),
                                  onRegister: () => _goToRegister(context, ref),
                                ),
                              ),
                            ],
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

  void _goToLogin(BuildContext context, WidgetRef ref) {
    ref.read(authViewModelProvider.notifier).resetForm();
    AppNav.push(
      context,
      AppRoutes.login,
      builder: (_) => const LoginView(),
    );
  }

  void _goToRegister(BuildContext context, WidgetRef ref) {
    ref.read(authViewModelProvider.notifier).resetForm();
    AppNav.push(
      context,
      AppRoutes.register,
      builder: (_) => const RegisterView(),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    WidgetRef ref,
    BoxConstraints constraints,
  ) {
    final heroPanelHeight = (constraints.maxHeight - 64).clamp(480.0, 620.0);
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: ResponsiveCenter(
            maxWidth: 1100,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: Container(
                    height: heroPanelHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.coastalSkyDeep.withValues(
                            alpha: 0.16,
                          ),
                          blurRadius: 36,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/welcome_nusantara_hero.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: AppColors.screenGradient,
                                ),
                              );
                            },
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.coastalSkyDeep.withValues(
                                    alpha: 0.78,
                                  ),
                                  AppColors.coastalSkyDeep.withValues(
                                    alpha: 0.15,
                                  ),
                                  AppColors.slateTextDark.withValues(
                                    alpha: 0.78,
                                  ),
                                ],
                                stops: const [0.0, 0.45, 1.0],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const _WelcomeBrandHeader(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: AppColors.white.withValues(
                                            alpha: 0.3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'EKSPLORASI NUSANTARA',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Temukan spot terbaik & abadikan setiap perjalananmu.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.white,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 36),
                SizedBox(
                  width: 460,
                  child: _WelcomeActionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 32,
                    ),
                    onLogin: () => _goToLogin(context, ref),
                    onRegister: () => _goToRegister(context, ref),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeBrandHeader extends StatelessWidget {
  const _WelcomeBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.slateTextDark.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const AppLogo(
            variant: AppLogoVariant.noBackground,
            size: 54,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Viaja',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
                height: 1.15,
              ),
            ),
            Text(
              'es: viaja; en: travel',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.coastalSkyLight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WelcomeActionCard extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final EdgeInsetsGeometry padding;

  const _WelcomeActionCard({
    required this.onLogin,
    required this.onRegister,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: context.isDarkMode
              ? context.borderColor
              : AppColors.coastalSkyBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.32)
                : AppColors.coastalSkyDeep.withValues(alpha: 0.12),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.coastalSkyLight,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.explore_outlined,
                  size: 14,
                  color: context.isDarkMode
                      ? context.brandColor
                      : AppColors.coastalNavy,
                ),
                const SizedBox(width: 6),
                Text(
                  'Halo Petualang!',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.coastalNavy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Mulai Petualangan,\nTemukan Cerita Baru',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Jelajahi destinasi tersembunyi di sekitarmu, selesaikan misi GPS, dan kumpulkan reward XP di setiap langkah.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          AuthPrimaryButton(
            label: 'Masuk',
            trailingIcon: Icons.arrow_forward_rounded,
            height: 52,
            borderRadius: 16,
            onPressed: onLogin,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: onRegister,
              style: OutlinedButton.styleFrom(
                backgroundColor: context.cardBg,
                foregroundColor: context.brandColor,
                side: BorderSide(
                  color: context.brandColor,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Daftar Akun Baru',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
