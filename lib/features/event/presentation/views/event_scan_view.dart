import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/utils/event_navigation.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_scan_view_model.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_key_found_sheet.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_scan_panel.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_camera_fallback.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_controls.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_dialogs.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_frame_overlay.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_scanner.dart';

class EventScanView extends ConsumerWidget {
  final String? locationId;

  const EventScanView({super.key, this.locationId});

  Future<void> _handleResult(
    BuildContext context,
    WidgetRef ref,
    Future<EventValidationResult?> pending,
  ) async {
    final result = await pending;
    if (result == null || !result.isSuccess || !context.mounted) return;
    HapticFeedback.mediumImpact();
    final eventState = ref.read(eventViewModelProvider);
    await EventKeyFoundSheet.show(
      context: context,
      locationName: result.locationName ?? 'pos',
      keysFound: eventState.userKeysCount,
      totalKeys: eventState.totalDestinations,
      completionTime: eventState.currentUserEntry.formattedDuration,
      onBackToEvent: () {
        Navigator.of(context)
          ..pop()
          ..maybePop();
      },
      onOpenLeaderboard: () {
        Navigator.of(context).pop();
        AppNav.pushReplacement(
          context,
          AppRoutes.eventLeaderboard,
          fallback: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => eventLeaderboardPage(context),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openManualCode(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(eventScanViewModelProvider(locationId).notifier);
    final code = await ScanQrDialogs.showManualCode(
      context: context,
      validate: viewModel.validateManualCode,
      title: 'Kode Rahasia Event',
      description:
          'Ketik $eventCodeLengthLabel karakter kode rahasia pada plakat event jika QR sulit terbaca.',
      hint: 'Misal: EVENT01',
      submitLabel: 'Validasi Kode',
      maxLength: eventCodeMaxLength,
    );
    if (code == null || !context.mounted) return;
    await _handleResult(context, ref, viewModel.submitManualCode(code));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventScanViewModelProvider(locationId));
    final viewModel = ref.read(eventScanViewModelProvider(locationId).notifier);
    final eventState = ref.watch(eventViewModelProvider);
    final stops = ref.watch(eventStopsProximityProvider);
    final target =
        (locationId != null ? eventStopById(stops, locationId!) : null) ??
        ref.watch(eventScannableStopProvider) ??
        ref.watch(eventNextPendingStopProvider);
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
                      AppColors.eventNavyStart.withValues(alpha: 0.7),
                      AppColors.transparent,
                      AppColors.transparent,
                      AppColors.eventNavyStart.withValues(alpha: 0.7),
                    ],
                    stops: const [0.0, 0.18, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),
          ResponsiveCenter(
            maxWidth: 640,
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
                        onTap: () => Navigator.of(context).maybePop(),
                        borderRadius: BorderRadius.circular(24),
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.close_rounded,
                            color: AppColors.cardWhite,
                            size: 26,
                            semanticLabel: 'Tutup',
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Scan Kode Event',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                          ),
                          Text(
                            eventState.activeBabak.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.infoCyan,
                            ),
                          ),
                        ],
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
                        icon: Icons.vpn_key_rounded,
                        label: eventState.userProgressText,
                      ),
                    ),
                    const Spacer(),
                    ScanQrRoundIconButton(
                      icon: state.isTorchOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      tooltip: state.isTorchOn
                          ? 'Matikan flash'
                          : 'Nyalakan flash',
                      isActive: state.isTorchOn,
                      onTap: !kIsWeb && controlsEnabled && state.isTorchAvailable
                          ? viewModel.toggleTorch
                          : null,
                    ),
                    const SizedBox(width: 8),
                    ScanQrRoundIconButton(
                      icon: Icons.flip_camera_ios_rounded,
                      tooltip: 'Ganti kamera',
                      onTap: !kIsWeb && controlsEnabled
                          ? viewModel.switchCamera
                          : null,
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
                        240.0,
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
                      onTap: target == null
                          ? null
                          : () => _openManualCode(context, ref),
                    ),
                  ],
                ),
              ),
              EventScanPanel(
                state: state,
                target: target,
                progressLabel: eventState.userProgressText,
                onManualCode: () => _openManualCode(context, ref),
                onVerify: () =>
                    _handleResult(context, ref, viewModel.verifyDetectedCode()),
                onRescan: viewModel.rescan,
                onNavigate: target == null
                    ? null
                    : () => navigateToEventLocation(
                        context,
                        ref,
                        target.location.id,
                      ),
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }
}
