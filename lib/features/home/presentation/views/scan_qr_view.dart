import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_bottom_panel.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_camera_fallback.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_controls.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_dialogs.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_frame_overlay.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_scanner.dart';

class ScanQrView extends ConsumerWidget {
  const ScanQrView({super.key});

  Future<void> _showSuccess(
    BuildContext context,
    ScanCodeValidation? result,
  ) async {
    if (result == null || !result.isValid || !context.mounted) return;
    HapticFeedback.mediumImpact();
    await ScanQrDialogs.showSuccess(
      context: context,
      posName: result.posName,
      xpAwarded: result.xpAwarded ?? 0,
      onBack: () => AppNav.maybePop(context, true),
    );
  }

  Future<void> _openManualCode(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(scanQrViewModelProvider.notifier);
    final code = await ScanQrDialogs.showManualCode(
      context: context,
      validate: viewModel.validateManualCode,
    );
    if (code == null || !context.mounted) return;
    final result = await viewModel.submitManualCode(code);
    if (!context.mounted) return;
    await _showSuccess(context, result);
  }

  Future<void> _verify(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(scanQrViewModelProvider.notifier)
        .verifyDetectedCode();
    if (!context.mounted) return;
    await _showSuccess(context, result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanQrViewModelProvider);
    final viewModel = ref.read(scanQrViewModelProvider.notifier);
    final scannerBuilder = ref.watch(scanQrScannerBuilderProvider);
    final mediaQuery = MediaQuery.of(context);
    final controlsEnabled =
        !state.isCameraBlocked && state.cameraStatus == ScanCameraStatus.ready;

    return Scaffold(
      backgroundColor: AppColors.eventSurfaceDark,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: scannerBuilder(
              ScanQrScannerConfig(
                isPaused: state.isScanningPaused,
                isTorchOn: state.isTorchOn,
                useFrontCamera: state.useFrontCamera,
                retryToken: state.cameraRetryToken,
                onDetect: (value) {
                  HapticFeedback.lightImpact();
                  viewModel.onCodeDetected(value);
                },
                onCameraStatusChanged: viewModel.onCameraStatusChanged,
                onTorchAvailabilityChanged:
                    viewModel.onTorchAvailabilityChanged,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.black.withValues(alpha: 0.5),
                      AppColors.transparent,
                      AppColors.transparent,
                      AppColors.black.withValues(alpha: 0.6),
                    ],
                    stops: const [0.0, 0.18, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),
          ResponsiveCenter(
            maxWidth: 680,
            child: Column(
              children: [
              SizedBox(height: mediaQuery.padding.top + 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => AppNav.maybePop(context),
                        borderRadius: BorderRadius.circular(24),
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.close_rounded,
                            color: AppColors.cardWhite,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Scan QR',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Row(
                  children: [
                    Flexible(
                      child: ScanQrInfoChip(
                        icon: state.isCameraBlocked
                            ? Icons.keyboard_rounded
                            : Icons.qr_code_2_rounded,
                        label: state.isCameraBlocked
                            ? 'Kode · Manual'
                            : state.useFrontCamera
                            ? 'QR · Kamera Depan'
                            : 'QR · Plakat',
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Spacer(),
                    ScanQrRoundIconButton(
                      icon: state.isTorchOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      tooltip: state.isTorchOn
                          ? 'Matikan flash'
                          : 'Nyalakan flash',
                      isActive: state.isTorchOn,
                      onTap: controlsEnabled && state.isTorchAvailable
                          ? viewModel.toggleTorch
                          : null,
                    ),
                    const SizedBox(width: 8),
                    ScanQrRoundIconButton(
                      icon: Icons.flip_camera_ios_rounded,
                      tooltip: 'Ganti kamera',
                      onTap: controlsEnabled ? viewModel.switchCamera : null,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (state.isCameraBlocked) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: ScanQrCameraFallback(
                            cameraStatus: state.cameraStatus,
                            onRetry: viewModel.retryCamera,
                          ),
                        ),
                      );
                    }
                    final frameSize = math.max(
                      0.0,
                      math.min(
                        260.0,
                        math.min(
                          constraints.maxWidth - 64,
                          constraints.maxHeight - 32,
                        ),
                      ),
                    );
                    return Center(
                      child: ScanQrFrameOverlay(
                        status: state.status,
                        size: frameSize,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ScanQrPillButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Galeri',
                      onTap: state.status == ScanQrStatus.analyzing
                          ? null
                          : viewModel.scanFromGallery,
                    ),
                    const SizedBox(width: 8),
                    ScanQrPillButton(
                      icon: Icons.keyboard_rounded,
                      label: 'Kode Manual',
                      onTap:
                          state.status == ScanQrStatus.analyzing ||
                              state.status == ScanQrStatus.success
                          ? null
                          : () => _openManualCode(context, ref),
                    ),
                  ],
                ),
              ),
              ScanQrBottomPanel(
                state: state,
                onManualCode: () => _openManualCode(context, ref),
                onVerify: () => _verify(context, ref),
                onRescan: viewModel.rescan,
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }
}
