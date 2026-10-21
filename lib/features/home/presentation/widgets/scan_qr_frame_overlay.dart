import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';

Color scanQrStatusColor(ScanQrStatus status) {
  switch (status) {
    case ScanQrStatus.waiting:
      return AppColors.successGreen;
    case ScanQrStatus.detected:
      return AppColors.brandBlueLight;
    case ScanQrStatus.analyzing:
      return AppColors.rewardAmber;
    case ScanQrStatus.invalid:
      return AppColors.badgeRed;
    case ScanQrStatus.success:
      return AppColors.successGreen;
  }
}

class ScanQrFrameOverlay extends StatelessWidget {
  final ScanQrStatus status;
  final double size;

  const ScanQrFrameOverlay({
    super.key,
    required this.status,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final accent = status == ScanQrStatus.waiting
        ? AppColors.brandBlueLight
        : scanQrStatusColor(status);
    final borderColor = status == ScanQrStatus.waiting
        ? AppColors.cardWhite.withValues(alpha: 0.85)
        : accent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor, width: 2.5),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: accent.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Center(
            child: status == ScanQrStatus.success
                ? Icon(
                    Icons.check_circle_rounded,
                    color: accent,
                    size: size * 0.28,
                  )
                : status == ScanQrStatus.invalid
                    ? Icon(
                        Icons.error_rounded,
                        color: accent,
                        size: size * 0.28,
                      )
                    : Container(
                        height: 2,
                        width: size - 30,
                        color: accent.withValues(alpha: 0.85),
                      ),
          ),
        ],
      ),
    );
  }
}
