import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const int scanQrXpReward = 150;
const int scanManualCodeMinLength = 4;
const int scanManualCodeMaxLength = 6;

class ScanCodeValidation {
  final bool isValid;
  final String code;
  final String posName;
  final String message;

  const ScanCodeValidation({
    required this.isValid,
    required this.code,
    this.posName = '',
    this.message = '',
  });
}

enum GalleryScanOutcome { found, notFound, cancelled, unsupported }

class GalleryScanResult {
  final GalleryScanOutcome outcome;
  final String? code;

  const GalleryScanResult(this.outcome, {this.code});
}

abstract class ScanQrRepository {
  ScanCodeValidation validate(String rawValue);
}

class MockScanQrRepository implements ScanQrRepository {
  static const Map<String, String> knownPlakatCodes = {
    'VIAJA-BOROBUDUR': 'QR Plakat Candi Borobudur',
    'VIAJA-PRAMBANAN': 'QR Plakat Candi Prambanan',
    'VIAJA-LAWANGSEWU': 'QR Plakat Lawang Sewu',
    'VIAJA-KOTALAMA': 'QR Plakat Kota Lama Semarang',
    'VIAJA-RELIEF01': 'QR Relief Karmawibhangga',
    'VIAJA-PRASASTI01': 'QR Batu Prasasti Canggal',
  };

  static final RegExp _manualCodePattern = RegExp(
    '^[A-Z0-9]{$scanManualCodeMinLength,$scanManualCodeMaxLength}\$',
  );

  const MockScanQrRepository();

  @override
  ScanCodeValidation validate(String rawValue) {
    final code = rawValue.trim().toUpperCase();
    final plakatName = knownPlakatCodes[code];
    if (plakatName != null) {
      return ScanCodeValidation(isValid: true, code: code, posName: plakatName);
    }
    if (_manualCodePattern.hasMatch(code)) {
      return ScanCodeValidation(
        isValid: true,
        code: code,
        posName: 'Kode Pos: $code',
      );
    }
    return ScanCodeValidation(
      isValid: false,
      code: code,
      message: 'Kode bukan plakat Viaja',
    );
  }
}

abstract class ScanQrImageReader {
  Future<GalleryScanResult> pickAndDecode();
}

class MobileScannerImageReader implements ScanQrImageReader {
  const MobileScannerImageReader();

  @override
  Future<GalleryScanResult> pickAndDecode() async {
    if (kIsWeb) {
      return const GalleryScanResult(GalleryScanOutcome.unsupported);
    }
    final XFile? image;
    try {
      image = await ImagePicker().pickImage(source: ImageSource.gallery);
    } catch (_) {
      return const GalleryScanResult(GalleryScanOutcome.unsupported);
    }
    if (image == null) {
      return const GalleryScanResult(GalleryScanOutcome.cancelled);
    }
    final controller = MobileScannerController(autoStart: false);
    try {
      final capture = await controller.analyzeImage(
        image.path,
        formats: const [BarcodeFormat.qrCode],
      );
      final value = capture?.barcodes
          .map((barcode) => barcode.rawValue)
          .firstWhere(
            (raw) => raw != null && raw.isNotEmpty,
            orElse: () => null,
          );
      if (value == null) {
        return const GalleryScanResult(GalleryScanOutcome.notFound);
      }
      return GalleryScanResult(GalleryScanOutcome.found, code: value);
    } on UnsupportedError {
      return const GalleryScanResult(GalleryScanOutcome.unsupported);
    } catch (_) {
      return const GalleryScanResult(GalleryScanOutcome.notFound);
    } finally {
      await controller.dispose();
    }
  }
}

final scanQrRepositoryProvider = Provider<ScanQrRepository>(
  (ref) => const MockScanQrRepository(),
);

final scanQrImageReaderProvider = Provider<ScanQrImageReader>(
  (ref) => const MobileScannerImageReader(),
);
