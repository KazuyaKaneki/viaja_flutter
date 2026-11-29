import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

/// XP shown before the server answers (the default destination reward).
const int scanQrXpReward = 150;
const int scanManualCodeMinLength = 4;
const int scanManualCodeMaxLength = 6;

/// What a scanned code is for: a destination plakat (check-in), an
/// artifact inside a mission, or a manual event post code.
enum ScanCodeKind { destination, missionArtifact, eventPost }

class ScanCodeValidation {
  final bool isValid;
  final String code;
  final String posName;
  final String message;
  final ScanCodeKind kind;

  /// Destination name for plakat codes (matched against Exploration data).
  final String? destinationName;

  /// XP the server awarded, once a check-in succeeded.
  final int? xpAwarded;

  const ScanCodeValidation({
    required this.isValid,
    required this.code,
    this.posName = '',
    this.message = '',
    this.kind = ScanCodeKind.destination,
    this.destinationName,
    this.xpAwarded,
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

  Future<ScanCodeValidation> validateAsync(String rawValue) async =>
      validate(rawValue);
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

  /// Destination plakat codes and the destination each one checks in to.
  static const Map<String, String> plakatDestinationNames = {
    'VIAJA-BOROBUDUR': 'Candi Borobudur',
    'VIAJA-PRAMBANAN': 'Candi Prambanan',
    'VIAJA-LAWANGSEWU': 'Lawang Sewu',
    'VIAJA-KOTALAMA': 'Kota Lama Semarang',
  };

  static final RegExp _manualCodePattern = RegExp(
    '^[A-Z0-9]{$scanManualCodeMinLength,$scanManualCodeMaxLength}\$',
  );

  const MockScanQrRepository();

  @override
  Future<ScanCodeValidation> validateAsync(String rawValue) async =>
      validate(rawValue);

  @override
  ScanCodeValidation validate(String rawValue) {
    final code = rawValue.trim().toUpperCase();
    final plakatName = knownPlakatCodes[code];
    if (plakatName != null) {
      final destinationName = plakatDestinationNames[code];
      return ScanCodeValidation(
        isValid: true,
        code: code,
        posName: plakatName,
        kind: destinationName == null
            ? ScanCodeKind.missionArtifact
            : ScanCodeKind.destination,
        destinationName: destinationName,
      );
    }
    if (_manualCodePattern.hasMatch(code)) {
      return ScanCodeValidation(
        isValid: true,
        code: code,
        posName: 'Kode Pos: $code',
        kind: ScanCodeKind.eventPost,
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

class RemoteScanQrRepository implements ScanQrRepository {
  final ApiClient _client;
  final MockScanQrRepository _fallback;

  RemoteScanQrRepository(this._client, {MockScanQrRepository? fallback})
    : _fallback = fallback ?? const MockScanQrRepository();

  @override
  ScanCodeValidation validate(String rawValue) => _fallback.validate(rawValue);

  @override
  Future<ScanCodeValidation> validateAsync(String rawValue) async {
    final code = rawValue.trim().toUpperCase();
    final local = _fallback.validate(code);
    if (local.isValid && local.kind != ScanCodeKind.destination) {
      return local;
    }

    final token = _client.authToken;
    if (token != null && token.isNotEmpty) {
      try {
        final response = await _client.post(
          ApiConstants.gamificationValidateQr,
          body: {'code': code},
        );
        final data = response is Map<String, dynamic> ? response['data'] : null;
        if (data is Map<String, dynamic> && data['valid'] == true) {
          return ScanCodeValidation(
            isValid: true,
            code: (data['code'] ?? code).toString(),
            posName: (data['pos_name'] ?? 'QR Plakat').toString(),
            kind: ScanCodeKind.destination,
            destinationName: data['destination_name']?.toString(),
          );
        }
      } on ApiException catch (e) {
        if (e.statusCode == 422 || e.statusCode == 404) {
          return ScanCodeValidation(
            isValid: false,
            code: code,
            message: e.message.isNotEmpty ? e.message : 'Kode bukan plakat Viaja',
          );
        }
      } catch (_) {
        if (!SampleData.enabled) {
          return ScanCodeValidation(
            isValid: false,
            code: code,
            message: 'Gagal memverifikasi kode QR ke server.',
          );
        }
      }
    }

    if (SampleData.enabled) {
      return local;
    }

    return ScanCodeValidation(
      isValid: false,
      code: code,
      message: token == null || token.isEmpty
          ? 'Masuk ke akun terlebih dahulu untuk memindai QR.'
          : 'Kode bukan plakat Viaja',
    );
  }
}

final scanQrRepositoryProvider = Provider<ScanQrRepository>(
  (ref) => RemoteScanQrRepository(ref.watch(apiClientProvider)),
);

final scanQrImageReaderProvider = Provider<ScanQrImageReader>(
  (ref) => const MobileScannerImageReader(),
);
