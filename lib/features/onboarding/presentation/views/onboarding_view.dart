import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';

class OnboardingView extends ConsumerStatefulWidget {
  const OnboardingView({super.key});

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  final PageController _pageController = PageController();

  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/images/image-step2.png',
      'title': 'Rencanakan perjalananmu dengan mudah',
      'subtitle': 'Temukan destinasi dan mulai petualanganmu dengan satu aplikasi yang lebih rapi.',
    },
    {
      'image': 'assets/images/image-step3.png',
      'title': 'Dokumentasikan Setiap Perjalananmu',
      'subtitle': 'Simpan foto kenangan, tulis ulasan spot tersembunyi, dan jadilah inspirasi bagi sesama penjelajah nusantara.',
    },
    {
      'image': 'assets/images/image-step4png.png',
      'title': 'Check-in, Selesaikan Misi & Raih Lencana',
      'subtitle': 'Check-in di destinasi nyata, selesaikan misi waypoint, tebus kunci event, dan kumpulkan lencana penjelajah.',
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
      fallback: () => Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const WelcomeView())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingViewModelProvider);
    final screenType = ResponsiveLayout.of(context);
    final isDesktop = screenType == ScreenType.desktop;
    final isTabletOrDesktop = screenType != ScreenType.mobile;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.screenGradient),
        child: SafeArea(
          child: Column(
            children: [
              ResponsiveCenter(
                maxWidth: isDesktop ? 1040 : 640,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                    child: TextButton(
                      onPressed: _finishOnboarding,
                      child: Text(
                        'Lewati',
                        style: GoogleFonts.poppins(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    width: currentPage == index ? 24.0 : 8.0,
                    height: 8.0,
                    decoration: BoxDecoration(
                      color: currentPage == index
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                  ),
                ),
              ),
              ResponsiveCenter(
                maxWidth: isTabletOrDesktop ? 420 : double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 24,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _finishOnboarding();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.primaryBlue,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        currentPage < _pages.length - 1
                            ? 'Selanjutnya'
                            : 'Selesai',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Image.asset(image, height: 300, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 48),
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: AppColors.white.withValues(alpha: 0.9),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Image.asset(image, height: 260, fit: BoxFit.contain)),
          const SizedBox(height: 32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
