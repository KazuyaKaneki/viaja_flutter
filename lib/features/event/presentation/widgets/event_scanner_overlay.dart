import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class EventScannerOverlay extends StatelessWidget {
  final double size;

  const EventScannerOverlay({super.key, this.size = 260});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.infoCyan.withValues(alpha: 0.25),
                      width: 1,
                    ),
                    color: AppColors.black.withValues(alpha: 0.15),
                  ),
                ),
              ),
              const Positioned.fill(
                child: Center(
                  child: Icon(
                    Icons.qr_code_2_rounded,
                    color: AppColors.infoCyan,
                    size: 64,
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: size / 2 - 1,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.transparent,
                        AppColors.infoCyan,
                        AppColors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.infoCyan.withValues(alpha: 0.8),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
              _buildCornerBracket(top: 0, left: 0, isTop: true, isLeft: true),
              _buildCornerBracket(top: 0, right: 0, isTop: true, isLeft: false),
              _buildCornerBracket(
                bottom: 0,
                left: 0,
                isTop: false,
                isLeft: true,
              ),
              _buildCornerBracket(
                bottom: 0,
                right: 0,
                isTop: false,
                isLeft: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cardWhite.withValues(alpha: 0.12),
            ),
          ),
          child: Text(
            'Arahkan kamera ke stiker QR Code di lokasi',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.cardWhite,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildCornerBracket({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
  }) {
    const armLength = 32.0;
    const strokeWidth = 3.5;
    const radius = 12.0;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: armLength,
        height: armLength,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? const BorderSide(
                    color: AppColors.infoCyan,
                    width: strokeWidth,
                  )
                : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(
                    color: AppColors.infoCyan,
                    width: strokeWidth,
                  )
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(
                    color: AppColors.infoCyan,
                    width: strokeWidth,
                  )
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(
                    color: AppColors.infoCyan,
                    width: strokeWidth,
                  )
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: isTop && isLeft
                ? const Radius.circular(radius)
                : Radius.zero,
            topRight: isTop && !isLeft
                ? const Radius.circular(radius)
                : Radius.zero,
            bottomLeft: !isTop && isLeft
                ? const Radius.circular(radius)
                : Radius.zero,
            bottomRight: !isTop && !isLeft
                ? const Radius.circular(radius)
                : Radius.zero,
          ),
        ),
      ),
    );
  }
}
