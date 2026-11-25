import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_scan_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_frame_overlay.dart';

class EventScanPanel extends StatelessWidget {
  final EventScanState state;
  final EventStopProximity? target;
  final String progressLabel;
  final VoidCallback onManualCode;
  final VoidCallback onVerify;
  final VoidCallback onRescan;
  final VoidCallback? onNavigate;

  const EventScanPanel({
    super.key,
    required this.state,
    required this.target,
    required this.progressLabel,
    required this.onManualCode,
    required this.onVerify,
    required this.onRescan,
    required this.onNavigate,
  });

  String get _instruction {
    final stop = target;
    if (stop == null) return 'Semua kode rahasia sudah kamu temukan.';
    if (!stop.isInRange) {
      return 'Kode baru sah saat kamu berada di radius '
          '${stop.location.radiusMeters.round()} m dari ${stop.location.name}.';
    }
    if (state.isCameraBlocked) {
      return 'Kamera belum aktif. Ketik $eventCodeLengthLabel karakter kode rahasia yang tertera di plakat event.';
    }
    return 'Arahkan kamera ke QR rahasia di ${stop.location.spotLabel.isEmpty ? stop.location.name : stop.location.spotLabel}.';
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
        return state.message;
      case ScanQrStatus.success:
        return progressLabel;
    }
  }

  bool get _shouldNavigate =>
      onNavigate != null &&
      (state.isOutOfRange ||
          (state.status == ScanQrStatus.waiting &&
              target != null &&
              !target!.isInRange));

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return ClippedSheetSurface(
      color: AppColors.eventSurfaceDark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      padding: EdgeInsets.fromLTRB(24, 18, 24, bottomPadding + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (target != null) _TargetStopCard(stop: target!),
          const SizedBox(height: 12),
          Text(
            _instruction,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.slateTextLight,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          _EventScanStatusTile(
            status: state.status,
            label: state.statusLabel,
            detail: _statusDetail,
            isOutOfRange: state.isOutOfRange,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              key: const ValueKey('event-scan-primary'),
              onPressed: _primaryAction,
              icon: Icon(_primaryIcon, size: 18),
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
              label: Text(
                _primaryLabel,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (state.isOutOfRange) ...[
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: onRescan,
                child: Text(
                  'Pindai ulang',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.infoCyan,
                  ),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 14,
                  color: AppColors.infoCyan,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Klasemen: poin terbanyak, jumlah kode, lalu waktu tebus terakhir',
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
        ],
      ),
    );
  }

  IconData get _primaryIcon {
    if (_shouldNavigate) return Icons.near_me_rounded;
    switch (state.status) {
      case ScanQrStatus.waiting:
        return Icons.keyboard_rounded;
      case ScanQrStatus.detected:
        return Icons.verified_rounded;
      case ScanQrStatus.analyzing:
        return Icons.hourglass_top_rounded;
      case ScanQrStatus.invalid:
      case ScanQrStatus.success:
        return Icons.qr_code_scanner_rounded;
    }
  }

  String get _primaryLabel {
    if (_shouldNavigate) return 'Navigasi ke Lokasi Event';
    switch (state.status) {
      case ScanQrStatus.waiting:
        return 'Masukkan Kode Rahasia';
      case ScanQrStatus.detected:
        return 'Validasi Kode';
      case ScanQrStatus.analyzing:
        return 'Memproses...';
      case ScanQrStatus.invalid:
      case ScanQrStatus.success:
        return 'Pindai Ulang';
    }
  }

  VoidCallback? get _primaryAction {
    if (_shouldNavigate) return onNavigate;
    switch (state.status) {
      case ScanQrStatus.waiting:
        return target == null ? null : onManualCode;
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

class _TargetStopCard extends StatelessWidget {
  final EventStopProximity stop;

  const _TargetStopCard({required this.stop});

  @override
  Widget build(BuildContext context) {
    final inRange = stop.isInRange || stop.isClaimed;
    final chipColor = inRange ? AppColors.successGreen : AppColors.streakOrange;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Image.asset(
              stop.location.photoAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  const ColoredBox(color: AppColors.eventCardDark),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pos ${stop.location.orderIndex} · ${stop.location.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              Text(
                stop.location.region,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          key: const ValueKey('event-scan-range-chip'),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: chipColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: chipColor.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                inRange ? Icons.my_location_rounded : Icons.near_me_rounded,
                size: 12,
                color: chipColor,
              ),
              const SizedBox(width: 4),
              Text(
                stop.isClaimed
                    ? 'Ditemukan'
                    : stop.isInRange
                    ? 'Di lokasi'
                    : stop.distanceLabel,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: chipColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EventScanStatusTile extends StatelessWidget {
  final ScanQrStatus status;
  final String label;
  final String? detail;
  final bool isOutOfRange;

  const _EventScanStatusTile({
    required this.status,
    required this.label,
    required this.detail,
    required this.isOutOfRange,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOutOfRange
        ? AppColors.streakOrange
        : scanQrStatusColor(status);
    final isMultiline = status == ScanQrStatus.invalid;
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
        crossAxisAlignment: isMultiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: isMultiline ? 6 : 0),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: isMultiline
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.35,
                            color: color,
                          ),
                        ),
                    ],
                  )
                : Row(
                    children: [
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
          ),
        ],
      ),
    );
  }
}
