import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';

class ScanQrScannerConfig {
  final bool isPaused;
  final bool isTorchOn;
  final bool useFrontCamera;
  final int retryToken;
  final ValueChanged<String> onDetect;
  final ValueChanged<ScanCameraStatus> onCameraStatusChanged;
  final ValueChanged<bool> onTorchAvailabilityChanged;

  const ScanQrScannerConfig({
    required this.isPaused,
    required this.isTorchOn,
    required this.useFrontCamera,
    required this.retryToken,
    required this.onDetect,
    required this.onCameraStatusChanged,
    required this.onTorchAvailabilityChanged,
  });
}

typedef ScanQrScannerBuilder = Widget Function(ScanQrScannerConfig config);

final scanQrScannerBuilderProvider = Provider<ScanQrScannerBuilder>(
  (ref) =>
      (config) => MobileScannerPreview(config: config),
);

bool get isLiveScannerSupported {
  if (kIsWeb) return true;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      return true;
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.windows:
      return false;
  }
}

class MobileScannerPreview extends StatefulWidget {
  final ScanQrScannerConfig config;

  const MobileScannerPreview({super.key, required this.config});

  @override
  State<MobileScannerPreview> createState() => _MobileScannerPreviewState();
}

class _MobileScannerPreviewState extends State<MobileScannerPreview>
    with WidgetsBindingObserver {
  MobileScannerController? _controller;
  ScanCameraStatus? _reportedStatus;
  bool? _reportedTorchAvailable;

  ScanQrScannerConfig get _config => widget.config;

  @override
  void initState() {
    super.initState();
    if (!isLiveScannerSupported) {
      _report(ScanCameraStatus.unavailable);
      return;
    }
    final controller = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
      facing: _config.useFrontCamera ? CameraFacing.front : CameraFacing.back,
      torchEnabled: _config.isTorchOn,
    );
    controller.addListener(_onControllerChanged);
    _controller = controller;
    WidgetsBinding.instance.addObserver(this);
  }

  void _report(ScanCameraStatus status) {
    if (_reportedStatus == status) return;
    _reportedStatus = status;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _config.onCameraStatusChanged(status);
    });
  }

  void _reportTorch(bool isAvailable) {
    if (_reportedTorchAvailable == isAvailable) return;
    _reportedTorchAvailable = isAvailable;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _config.onTorchAvailabilityChanged(isAvailable);
    });
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    final error = value.error;
    if (error != null) {
      _report(
        error.errorCode == MobileScannerErrorCode.permissionDenied
            ? ScanCameraStatus.permissionDenied
            : ScanCameraStatus.unavailable,
      );
      return;
    }
    if (value.isRunning) {
      _report(
        value.availableCameras == 0
            ? ScanCameraStatus.unavailable
            : ScanCameraStatus.ready,
      );
      _reportTorch(value.torchState != TorchState.unavailable);
    }
  }

  @override
  void didUpdateWidget(covariant MobileScannerPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (controller == null) return;
    final old = oldWidget.config;
    if (old.retryToken != _config.retryToken) {
      _reportedStatus = null;
      unawaited(_restart());
      return;
    }
    if (old.isPaused != _config.isPaused) {
      unawaited(
        _config.isPaused ? _safe(controller.pause) : _safe(controller.start),
      );
    }
    if (old.useFrontCamera != _config.useFrontCamera) {
      unawaited(_safe(controller.switchCamera));
    }
    if (old.isTorchOn != _config.isTorchOn) {
      final isOn = controller.value.torchState == TorchState.on;
      if (isOn != _config.isTorchOn) {
        unawaited(_safe(controller.toggleTorch));
      }
    }
  }

  Future<void> _restart() async {
    final controller = _controller;
    if (controller == null) return;
    await _safe(controller.stop);
    if (!mounted) return;
    await _safe(
      () => controller.start(
        cameraDirection: _config.useFrontCamera
            ? CameraFacing.front
            : CameraFacing.back,
      ),
    );
  }

  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } on MobileScannerException catch (error) {
      if (!mounted) return;
      _report(
        error.errorCode == MobileScannerErrorCode.permissionDenied
            ? ScanCameraStatus.permissionDenied
            : ScanCameraStatus.unavailable,
      );
    } catch (_) {
      if (mounted) _report(ScanCameraStatus.unavailable);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_config.isPaused) unawaited(_safe(controller.start));
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        unawaited(_safe(controller.stop));
      case AppLifecycleState.detached:
        break;
    }
  }

  void _handleCapture(BarcodeCapture capture) {
    if (_config.isPaused) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _config.onDetect(raw);
        return;
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_onControllerChanged);
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const ColoredBox(color: AppColors.eventSurfaceDark);
    }
    return MobileScanner(
      controller: controller,
      onDetect: _handleCapture,
      fit: BoxFit.cover,
      placeholderBuilder: (context) =>
          const ColoredBox(color: AppColors.eventSurfaceDark),
      errorBuilder: (context, error) =>
          const ColoredBox(color: AppColors.eventSurfaceDark),
    );
  }
}
