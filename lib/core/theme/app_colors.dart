import 'package:flutter/material.dart';

class AppColors {
  static const Color gradientTop = Color(0xFF1E88E5);
  static const Color gradientBottom = Color(0xFF64B5F6);
  static const Color primaryBlue = Color(0xFF0088CC);
  static const Color buttonBlue = Color(0xFF0286C9);
  static const Color titleBlue = Color(0xFF409EED);
  static const Color lightBlueTitle = Color(0xFF49A4EF);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textGray = Color(0xFF3E3E3F);
  static const Color textRed = Color(0xFFFF0000);
  static const Color inputBackground = Color(0xFFD9D9D9);
  static const Color inputBorder = Color(0xFFCCC3D6);
  static const Color cardBackground = Colors.white;
  static const Color coralAccent = Color(0xFFFF6B4A);
  static const Color skyBlueBadge = Color(0xFFEFF6FF);

  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientTop, gradientBottom],
    stops: [0.0, 0.79],
  );

  static const LinearGradient iconCircleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientTop, gradientBottom],
  );
}
