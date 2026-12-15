import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

class AppTheme {
  static const ButtonStyle _pressableButtonStyle = ButtonStyle(
    animationDuration: AppMotion.pressDuration,
    foregroundBuilder: viajaButtonPressBuilder,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      scaffoldBackgroundColor: Colors.white,
      bottomSheetTheme: const BottomSheetThemeData(
        clipBehavior: Clip.antiAlias,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ViajaPageTransitionsBuilder(),
          TargetPlatform.iOS: ViajaPageTransitionsBuilder(),
          TargetPlatform.linux: ViajaPageTransitionsBuilder(),
          TargetPlatform.macOS: ViajaPageTransitionsBuilder(),
          TargetPlatform.windows: ViajaPageTransitionsBuilder(),
          TargetPlatform.fuchsia: ViajaPageTransitionsBuilder(),
        },
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        style: _pressableButtonStyle,
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: _pressableButtonStyle,
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        style: _pressableButtonStyle,
      ),
      textButtonTheme: const TextButtonThemeData(
        style: _pressableButtonStyle,
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: _pressableButtonStyle,
      ),
    );
  }
}
