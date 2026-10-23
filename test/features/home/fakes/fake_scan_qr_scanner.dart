import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

import '../../../helpers/fake_check_in_gateway.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_scanner.dart';

class FakeScanQrScanner {
  final ScanCameraStatus initialStatus;
  ScanQrScannerConfig? config;
  final List<int> retryTokens = [];

  FakeScanQrScanner({this.initialStatus = ScanCameraStatus.ready});

  Widget build(ScanQrScannerConfig scannerConfig) {
    config = scannerConfig;
    if (!retryTokens.contains(scannerConfig.retryToken)) {
      retryTokens.add(scannerConfig.retryToken);
    }
    return _FakeScannerView(
      config: scannerConfig,
      initialStatus: initialStatus,
    );
  }

  void emit(String value) => config!.onDetect(value);
}

class _FakeScannerView extends StatefulWidget {
  final ScanQrScannerConfig config;
  final ScanCameraStatus initialStatus;

  const _FakeScannerView({required this.config, required this.initialStatus});

  @override
  State<_FakeScannerView> createState() => _FakeScannerViewState();
}

class _FakeScannerViewState extends State<_FakeScannerView> {
  @override
  void initState() {
    super.initState();
    _reportStatus();
  }

  @override
  void didUpdateWidget(covariant _FakeScannerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.retryToken != widget.config.retryToken) {
      _reportStatus();
    }
  }

  void _reportStatus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.config.onCameraStatusChanged(widget.initialStatus);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class FakeScanQrImageReader implements ScanQrImageReader {
  final GalleryScanResult result;

  const FakeScanQrImageReader(this.result);

  @override
  Future<GalleryScanResult> pickAndDecode() async => result;
}

List<Override> scanQrTestOverrides(
  FakeScanQrScanner scanner, {
  ScanQrImageReader? imageReader,
  CheckInGateway? checkInGateway,
}) {
  return [
    checkInGatewayProvider.overrideWithValue(
      checkInGateway ?? FakeCheckInGateway(),
    ),
    scanQrScannerBuilderProvider.overrideWithValue(scanner.build),
    scanQrImageReaderProvider.overrideWithValue(
      imageReader ??
          const FakeScanQrImageReader(
            GalleryScanResult(GalleryScanOutcome.cancelled),
          ),
    ),
  ];
}
