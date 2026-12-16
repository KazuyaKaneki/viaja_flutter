import 'package:flutter/material.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';

/// Shown instead of the app when a release build was made without a valid
/// server address, so the problem is visible instead of every screen failing.
class ConfigErrorApp extends StatelessWidget {
  final String message;

  const ConfigErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viaja',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(
        body: SafeArea(
          child: Builder(
            builder: (context) => ResponsiveCenter(
              maxWidth: 520,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ViajaLottie(
                    asset: ViajaLottieAssets.connectionError,
                    width: 110,
                    height: 110,
                    repeat: false,
                    fallback: Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: context.brandColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Konfigurasi server belum lengkap',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
