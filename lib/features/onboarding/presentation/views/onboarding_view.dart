import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/onboarding/presentation/widgets/onboarding_snowfall_background.dart';

class OnboardingView extends ConsumerStatefulWidget {
  const OnboardingView({super.key});

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  final PageController _pageController = PageController();

  static const List<Map<String, String>> _pages = [
    {
      'image': 'assets/images/image-step2.png',
      'title': 'Rencanakan tujuan\nsebelum berangkat',
      'subtitle':
          'Buka peta untuk melihat tempat wisata terdekat, lengkap dengan detail lokasi dan jaraknya.',
    },
    {
      'image': 'assets/images/image-step3.png',
      'title': 'Simpan foto dan\nulasan spot',
      'subtitle':
          'Bagikan foto tempat yang sudah kamu kunjungi ke Feeds agar penjelajah lain punya referensi nyata.',
    },
    {
      'image': 'assets/images/image-step4png.png',
      'title': 'Check-in di lokasi,\nraih lencana',
      'subtitle':
          'Konfirmasi kedatanganmu lewat GPS di titik misi waypoint untuk mengumpulkan XP dan lencana.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    ref.read(sessionProvider.notifier).completeOnboarding();
    ref.read(onboardingViewModelProvider.notifier).setPage(0);
    AppNav.pushReplacement(
      context,
      AppRoutes.welcome,
      builder: (_) => const WelcomeView(),
    );
  }

  void _goPrevious() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goNext(int currentPage) {
    if (currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingViewModelProvider);
    final screenType = ResponsiveLayout.of(context);
    final isDesktop = screenType == ScreenType.desktop;
    final hasSkip = currentPage < _pages.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        body: OnboardingSnowfallBackground(
          calmTextZone: true,
          showLowerFlake: true,
          child: SafeArea(
            child: Column(
              children: [
                ResponsiveCenter(
                  maxWidth: isDesktop ? 1040 : 540,
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '${currentPage + 1} / ${_pages.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onboardingCounterText,
                        ),
                      ),
                      if (hasSkip)
                        TextButton(
                          onPressed: _finishOnboarding,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            'Lewati',
                            style: GoogleFonts.poppins(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 44),
                    ],
                  ),
                ),
                Expanded(
                  child: ResponsiveCenter(
                    maxWidth: isDesktop ? 980 : 540,
                    alignment: Alignment.center,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        ref
                            .read(onboardingViewModelProvider.notifier)
                            .setPage(index);
                      },
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return OnboardingPageWidget(
                          image: _pages[index]['image']!,
                          title: _pages[index]['title']!,
                          subtitle: _pages[index]['subtitle']!,
                        );
                      },
                    ),
                  ),
                ),
                ResponsiveCenter(
                  maxWidth: isDesktop ? 980 : 540,
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (currentPage > 0) ...[
                            Semantics(
                              label: 'Kembali',
                              button: true,
                              child: Material(
                                color: AppColors.white.withValues(alpha: 0.14),
                                shape: CircleBorder(
                                  side: BorderSide(
                                    color: AppColors.white.withValues(
                                      alpha: 0.32,
                                    ),
                                    width: 1,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: _goPrevious,
                                  customBorder: const CircleBorder(),
                                  child: const SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      size: 18,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(_pages.length, (index) {
                              final isActive = currentPage == index;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                margin: EdgeInsets.only(
                                  right: index < _pages.length - 1 ? 6.0 : 0.0,
                                ),
                                width: isActive ? 26.0 : 8.0,
                                height: 6.0,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.white
                                      : AppColors.white.withValues(alpha: 0.32),
                                  borderRadius: BorderRadius.circular(3.0),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.onboardingShadow,
                                blurRadius: 28,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => _goNext(currentPage),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.white,
                                foregroundColor: AppColors.onboardingCtaText,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  currentPage < _pages.length - 1
                                      ? 'Lanjut'
                                      : 'Masuk ke Viaja',
                                  maxLines: 1,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onboardingCtaText,
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}

class OnboardingPageWidget extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;

  const OnboardingPageWidget({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _LuminousHaloImage(image: image, haloSize: 292),
            const SizedBox(width: 48),
            Expanded(
              child: _EditorialCopyBlock(
                title: title,
                subtitle: subtitle,
                titleSize: 28,
                subtitleSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxFromHeight = (constraints.maxHeight * 0.54).clamp(170.0, 292.0);
        final maxFromWidth = (constraints.maxWidth - 64).clamp(170.0, 292.0);
        final haloSize = math.min(maxFromHeight, maxFromWidth);
        final gapAfterHalo = (constraints.maxHeight * 0.05).clamp(14.0, 28.0);

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: _LuminousHaloImage(image: image, haloSize: haloSize),
                ),
                SizedBox(height: gapAfterHalo),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: _EditorialCopyBlock(
                    title: title,
                    subtitle: subtitle,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LuminousHaloImage extends StatelessWidget {
  final String image;
  final double haloSize;

  const _LuminousHaloImage({
    required this.image,
    required this.haloSize,
  });

  @override
  Widget build(BuildContext context) {
    final artSize = haloSize * 0.855;
    return Container(
      width: haloSize,
      height: haloSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.onboardingHaloFill,
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.50),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.onboardingShadow,
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(
          image,
          width: artSize,
          height: artSize,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _EditorialCopyBlock extends StatelessWidget {
  final String title;
  final String subtitle;
  final double titleSize;
  final double subtitleSize;

  const _EditorialCopyBlock({
    required this.title,
    required this.subtitle,
    this.titleSize = 24,
    this.subtitleSize = 14.5,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.left,
          style: GoogleFonts.poppins(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
            letterSpacing: -0.5,
            height: 1.24,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          textAlign: TextAlign.left,
          style: GoogleFonts.poppins(
            fontSize: subtitleSize,
            color: AppColors.onboardingBodyLight,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}
