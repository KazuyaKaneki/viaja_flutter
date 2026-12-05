import 'package:flutter/material.dart';

/// Aset logo Viaja (v-pin) yang dipakai di seluruh halaman aplikasi.
const String viajaLogoAsset = 'assets/images/logo.png';

enum AppLogoVariant { noBackground, backgroundCircle }

/// Logo besar untuk dialog status (berhasil/gagal).
///
/// Aset v-pin sudah membawa lingkaran putihnya sendiri, jadi kedua varian
/// dirender dari gambar yang sama.
class StatusDialogLogo extends StatelessWidget {
  const StatusDialogLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppLogo(
      variant: AppLogoVariant.backgroundCircle,
      size: AppLogo.statusDialogSize,
    );
  }
}

class AppLogo extends StatelessWidget {
  final AppLogoVariant variant;
  final double size;

  /// Ukuran logo pada dialog status (berhasil/gagal), dipakai bersama.
  static const double statusDialogSize = 104;

  const AppLogo({
    super.key,
    this.variant = AppLogoVariant.noBackground,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image.asset(
          viajaLogoAsset,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
