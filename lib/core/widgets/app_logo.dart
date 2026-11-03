import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

enum AppLogoVariant { noBackground, backgroundCircle }

/// Logo besar untuk dialog status (berhasil/gagal) dengan padding kanvas SVG
/// dipotong, sehingga ukuran logo naik tanpa menambah tinggi dialog.
class StatusDialogLogo extends StatelessWidget {
  const StatusDialogLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        heightFactor: AppLogo.statusDialogHeightFactor,
        child: const AppLogo(
          variant: AppLogoVariant.backgroundCircle,
          size: AppLogo.statusDialogSize,
        ),
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  final AppLogoVariant variant;
  final double size;
  final double paddingFactor;

  /// Ukuran logo pada dialog status (berhasil/gagal), dipakai bersama.
  static const double statusDialogSize = 168;

  /// Tinggi tampil logo dialog status relatif terhadap [statusDialogSize];
  /// kanvas SVG berpadding, jadi sisanya dipotong agar dialog tidak kosong.
  static const double statusDialogHeightFactor = 0.6;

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
