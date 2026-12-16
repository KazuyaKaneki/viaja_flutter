import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/notifications/push_notification_service.dart';
import 'package:viaja_app/core/permissions/web_permissions.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

class NotificationPermissionView extends ConsumerWidget {
  const NotificationPermissionView({super.key});

  Future<void> _requestAndFinish(BuildContext context, WidgetRef ref) async {
    if (kIsWeb) {
      await requestWebNotificationPermission();
    } else {
      await PushNotificationService.instance.requestPermission();
    }
    final session = ref.read(sessionProvider).value;
    if (session != null && session.isLoggedIn && session.hasAccessToken) {
      unawaited(
        PushNotificationService.instance.syncDeviceToken(
          ref.read(apiClientProvider),
          authToken: session.accessToken!,
        ),
      );
    }
    if (!context.mounted) return;
    _finishPermissionFlow(context, ref);
  }

  void _finishPermissionFlow(BuildContext context, WidgetRef ref) {
    ref.read(sessionProvider.notifier).completePermissions();
    AppNav.go(
      context,
      AppRoutes.home,
      builder: (_) => const MainNavigationScaffold(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.isDarkMode ? context.pageBg : AppColors.white,
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 560,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.borderColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.borderColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 28,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.buttonBlue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '3 dari 3',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => _finishPermissionFlow(context, ref),
                    child: Text(
                      'Lewati',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: context.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? AppColors.rewardAmberDark.withValues(alpha: 0.16)
                              : AppColors.rewardAmberPastel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: context.isDarkMode
                                ? AppColors.rewardAmberDark.withValues(
                                    alpha: 0.4,
                                  )
                                : AppColors.rewardAmberBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_active_rounded,
                              size: 14,
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber
                                  : AppColors.rewardAmberDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'UPDATE REAL-TIME',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber
                                    : AppColors.rewardAmberDark,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        child: Center(
                          child: Lottie.asset(
                            'assets/lottie/permission_notification.json',
                            fit: BoxFit.contain,
                            repeat: true,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.auto_awesome_rounded,
                              size: 96,
                              color: context.brandColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aktifkan Notifikasi',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dapatkan pembaruan event, progres misi, aktivitas komunitas, dan pengumuman penting langsung di perangkatmu.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: context.textMuted,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.subtleBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: context.borderColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: context.isDarkMode
                                          ? context.brandColor.withValues(
                                              alpha: 0.16,
                                            )
                                          : AppColors.skyBlueBadge,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.celebration_rounded,
                                      size: 18,
                                      color: context.brandColor,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Event & Misi',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'Update Real-time',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: context.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.subtleBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: context.borderColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: context.isDarkMode
                                          ? AppColors.successGreen.withValues(
                                              alpha: 0.16,
                                            )
                                          : AppColors.statMintPastel,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.forum_rounded,
                                      size: 18,
                                      color: context.isDarkMode
                                          ? const Color(0xFF4ADE80)
                                          : AppColors.successGreenDark,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Info Komunitas',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'Pengumuman & Aktivitas',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: context.textMuted,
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
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: context.subtleBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: context.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Datamu aman. Kamu bisa mengubah izin kapan saja di Pengaturan.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: context.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _requestAndFinish(context, ref),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Izinkan Notifikasi',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _finishPermissionFlow(context, ref),
                    child: Text(
                      'Nanti Saja',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: context.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
