import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

class AppTheme {
  static const ButtonStyle _pressableButtonStyle = ButtonStyle(
    animationDuration: AppMotion.pressDuration,
    foregroundBuilder: viajaButtonPressBuilder,
  );

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? const Color(0xFF38BDF8) : AppColors.primaryBlue,
      onPrimary: isDark ? const Color(0xFF082F49) : Colors.white,
      secondary: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
      onSecondary: isDark ? const Color(0xFF082F49) : Colors.white,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
      surface: isDark ? const Color(0xFF111A2B) : Colors.white,
      onSurface: isDark ? const Color(0xFFE5EEFB) : const Color(0xFF0F172A),
      surfaceContainerLowest: isDark ? const Color(0xFF0B1220) : const Color(0xFFF8FAFC),
      surfaceContainerLow: isDark ? const Color(0xFF0F1726) : const Color(0xFFF8FAFC),
      surfaceContainer: isDark ? const Color(0xFF172236) : const Color(0xFFF1F5F9),
      surfaceContainerHigh: isDark ? const Color(0xFF1B2940) : const Color(0xFFEFF4F8),
      surfaceContainerHighest: isDark ? const Color(0xFF22314A) : const Color(0xFFE2E8F0),
      outline: isDark ? const Color(0xFF32465F) : const Color(0xFFE2E8F0),
      outlineVariant: isDark ? const Color(0xFF24344D) : const Color(0xFFCBD5E1),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isDark ? const Color(0xFFE5EEFB) : const Color(0xFF0F172A),
      onInverseSurface: isDark ? const Color(0xFF0F172A) : Colors.white,
      inversePrimary: const Color(0xFF0369A1),
    );

    final baseText = GoogleFonts.poppinsTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: baseText,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0B1220) : Colors.white,
      canvasColor: scheme.surface,
      cardColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: scheme.onSurface),
        contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: scheme.onSurface.withValues(alpha: 0.85)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        clipBehavior: Clip.antiAlias,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF0F1726) : Colors.white,
        hintStyle: GoogleFonts.poppins(color: isDark ? const Color(0xFF7F93AD) : const Color(0xFF94A3B8)),
        labelStyle: GoogleFonts.poppins(color: isDark ? const Color(0xFF9FB0C9) : const Color(0xFF64748B)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outline)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outline)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.primary, width: 1.4)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurface.withValues(alpha: 0.8),
        textColor: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface.withValues(alpha: 0.9)),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF22314A) : const Color(0xFF0F172A),
        contentTextStyle: GoogleFonts.poppins(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: GoogleFonts.poppins(color: scheme.onSurface),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? scheme.primary : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? scheme.primary.withValues(alpha: 0.35) : null),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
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
      elevatedButtonTheme: const ElevatedButtonThemeData(style: _pressableButtonStyle),
      filledButtonTheme: const FilledButtonThemeData(style: _pressableButtonStyle),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: _pressableButtonStyle),
      textButtonTheme: const TextButtonThemeData(style: _pressableButtonStyle),
      iconButtonTheme: const IconButtonThemeData(style: _pressableButtonStyle),
    );
  }
}

extension ViajaThemeContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  Color get pageBg =>
      isDarkMode ? const Color(0xFF0B1220) : AppColors.pageBackground;
  Color get cardBg =>
      isDarkMode ? const Color(0xFF111A2B) : AppColors.cardWhite;
  Color get subtleBg =>
      isDarkMode ? const Color(0xFF172236) : AppColors.pageBackgroundAlt;
  Color get elevatedBg =>
      isDarkMode ? const Color(0xFF1B2940) : AppColors.cardWhite;
  Color get borderColor =>
      isDarkMode ? const Color(0xFF24344D) : AppColors.slateBorder;
  Color get borderLight =>
      isDarkMode ? const Color(0xFF32465F) : AppColors.slateBorderLight;
  Color get dividerColor =>
      isDarkMode ? const Color(0xFF24344D) : AppColors.slateDivider;
  Color get textPrimary =>
      isDarkMode ? const Color(0xFFE5EEFB) : AppColors.slateTextDark;
  Color get textSecondary =>
      isDarkMode ? const Color(0xFF9FB0C9) : AppColors.slateTextMedium;
  Color get textMuted =>
      isDarkMode ? const Color(0xFF7F93AD) : AppColors.slateTextLight;
  Color get brandColor =>
      isDarkMode ? const Color(0xFF38BDF8) : AppColors.brandBlue;
}