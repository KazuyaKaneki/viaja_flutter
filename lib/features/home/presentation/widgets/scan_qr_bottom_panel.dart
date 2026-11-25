import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_frame_overlay.dart';

class ScanQrBottomPanel extends StatelessWidget {
  final ScanQrState state;
  final VoidCallback onManualCode;
  final VoidCallback onVerify;
  final VoidCallback onRescan;

  const ScanQrBottomPanel({
    super.key,
    required this.state,
    required this.onManualCode,
    required this.onVerify,
    required this.onRescan,
  });

  String get _instruction {
    if (state.isCameraBlocked) {
      return 'Kamera belum aktif. Ketik kode 4 - 6 karakter yang tertera di plakat atau prasasti.';
    }
    return 'Arahkan kamera ke QR plakat, relief, atau batu prasasti';
  }

  String? get _statusDetail {
    switch (state.status) {
      case ScanQrStatus.waiting:
        return state.isCameraBlocked ? 'Kode manual' : 'Kamera aktif';
      case ScanQrStatus.detected:
        return state.detectedCode;
      case ScanQrStatus.analyzing:
        return null;
      case ScanQrStatus.invalid:
        return state.errorMessage;
      case ScanQrStatus.success:
        final xp = state.awardedXp ?? 0;
        return xp > 0 ? '+$xp XP' : 'XP hari ini sudah diterima';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return ClippedSheetSurface(
      color: AppColors.eventSurfaceDark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      padding: EdgeInsets.fromLTRB(24, 20, 24, bottomPadding + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Pindai Plakat',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Kode $scanManualCodeMinLength - $scanManualCodeMaxLength karakter',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _instruction,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextLight,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          _ScanStatusTile(
            status: state.status,
            label: state.statusLabel,
            detail: _statusDetail,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _primaryAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                disabledBackgroundColor: AppColors.brandBlue.withValues(
                  alpha: 0.45,
                ),
                disabledForegroundColor: AppColors.cardWhite.withValues(
                  alpha: 0.7,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
              child: Text(
                _primaryLabel,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: AppColors.brandBlue,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Pindai plakat destinasi untuk check-in dan XP',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _primaryLabel {
    switch (state.status) {
      case ScanQrStatus.waiting:
        return 'Masukkan Kode Manual';
      case ScanQrStatus.detected:
        return 'Verifikasi';
      case ScanQrStatus.analyzing:
        return 'Memproses...';
      case ScanQrStatus.invalid:
      case ScanQrStatus.success:
        return 'Pindai Ulang';
    }
  }

  VoidCallback? get _primaryAction {
    switch (state.status) {
      case ScanQrStatus.waiting:
        return onManualCode;
      case ScanQrStatus.detected:
        return onVerify;
      case ScanQrStatus.analyzing:
        return null;
      case ScanQrStatus.invalid:
      case ScanQrStatus.success:
        return onRescan;
    }
  }
}

class _ScanStatusTile extends StatelessWidget {
  final ScanQrStatus status;
  final String label;
  final String? detail;

  const _ScanStatusTile({
    required this.status,
    required this.label,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final color = scanQrStatusColor(status);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: status == ScanQrStatus.waiting
              ? AppColors.eventCardBorder
              : color.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.cardWhite,
              ),
            ),
          ),
          if (detail != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                detail!,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: status == ScanQrStatus.waiting
                      ? AppColors.slateTextLight
                      : color,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
