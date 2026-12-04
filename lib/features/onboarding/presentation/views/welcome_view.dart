import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/widgets/auth_components.dart';

class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.coastalPageBg,
        body: LayoutBuilder(
          builder: (context, constraints) {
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
                                    AppColors.coastalPageBg.withValues(
                                      alpha: 0.0,
                                    ),
                                    AppColors.coastalPageBg.withValues(
                                      alpha: 0.85,
                                    ),
                                    AppColors.coastalPageBg,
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                12,
                                20,
                                0,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.slateTextDark
                                              .withValues(alpha: 0.14),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.fromLTRB(
                                20,
                                220,
                                20,
                                24,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 24,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardWhite,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: AppColors.coastalSkyBorder,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.coastalSkyDeep.withValues(
                                      alpha: 0.12,
                                    ),
                                    blurRadius: 32,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.coastalSkyLight,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.explore_outlined,
                                          size: 14,
                                          color: AppColors.coastalNavy,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Halo Petualang!',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.coastalNavy,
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
                                      color: AppColors.slateTextDark,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Jelajahi destinasi tersembunyi di sekitarmu, selesaikan misi GPS, dan kumpulkan reward XP di setiap langkah.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColors.streakBodyText,
                                      height: 1.55,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  AuthPrimaryButton(
                                    label: 'Masuk',
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    height: 52,
                                    borderRadius: 16,
                                    onPressed: () {
                                      ref
                                          .read(authViewModelProvider.notifier)
                                          .resetForm();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const LoginView(),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        ref
                                            .read(
                                              authViewModelProvider.notifier,
                                            )
                                            .resetForm();
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterView(),
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: AppColors.cardWhite,
                                        foregroundColor:
                                            AppColors.coastalSkyDeep,
                                        side: const BorderSide(
                                          color: AppColors.coastalSkyDeep,
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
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
                            ),
                          ],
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
}
