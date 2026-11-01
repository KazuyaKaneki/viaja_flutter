import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

enum AppLogoVariant { noBackground, backgroundCircle }

class AppLogo extends StatelessWidget {
  final AppLogoVariant variant;
  final double size;
  final double paddingFactor;

  /// Ukuran logo pada dialog status (berhasil/gagal), dipakai bersama.
  static const double statusDialogSize = 168;

  const AppLogo({
    super.key,
    required this.variant,
    required this.size,
    this.paddingFactor = 0.18,
  });

  @override
  Widget build(BuildContext context) {
    if (variant == AppLogoVariant.backgroundCircle) {
      return SvgPicture.asset(
        'assets/svg/Viaja Logo SVG background circle.svg',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * paddingFactor),
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        'assets/svg/Viaja Logo SVG no bg.svg',
        fit: BoxFit.contain,
      ),
    );
  }
}
