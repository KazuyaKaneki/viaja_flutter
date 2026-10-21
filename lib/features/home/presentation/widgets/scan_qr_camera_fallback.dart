import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';

class ScanQrCameraFallback extends StatelessWidget {
  final ScanCameraStatus cameraStatus;
  final VoidCallback onRetry;

  const ScanQrCameraFallback({
    super.key,
    required this.cameraStatus,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDenied = cameraStatus == ScanCameraStatus.permissionDenied;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        width: 300,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          color: AppColors.eventSurfaceDark.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.eventCardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.brandBlue.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDenied
                    ? Icons.no_photography_rounded
                    : Icons.videocam_off_rounded,
                color: AppColors.brandBlueLight,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isDenied ? 'Izin kamera ditolak' : 'Kamera tidak tersedia',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isDenied
                  ? 'Izinkan akses kamera di pengaturan untuk memindai plakat, atau gunakan kode manual.'
                  : 'Perangkat ini tidak memiliki kamera yang bisa dipakai. Gunakan kode manual di bawah.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
                color: AppColors.cardWhite,
              ),
              label: Text(
                'Coba Lagi',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AppColors.cardWhite.withValues(alpha: 0.3),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
