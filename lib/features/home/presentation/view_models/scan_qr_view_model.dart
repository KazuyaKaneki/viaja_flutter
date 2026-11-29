import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

enum ScanQrStatus { waiting, detected, analyzing, invalid, success }

enum ScanCameraStatus { initializing, ready, permissionDenied, unavailable }

class ScanQrState {
  final ScanQrStatus status;
  final ScanCameraStatus cameraStatus;
  final bool isTorchOn;
  final bool isTorchAvailable;
  final bool useFrontCamera;
  final int cameraRetryToken;
  final String? detectedCode;
  final String? successPosName;
  final String? errorMessage;
  final Set<String> claimedCodes;

  /// True while a plakat check-in waits for the server.
  final bool isSubmitting;

  /// XP the server awarded for the last successful check-in.
  final int? awardedXp;

  const ScanQrState({
    this.status = ScanQrStatus.waiting,
    this.cameraStatus = ScanCameraStatus.initializing,
    this.isTorchOn = false,
    this.isTorchAvailable = true,
    this.useFrontCamera = false,
    this.cameraRetryToken = 0,
    this.detectedCode,
    this.successPosName,
    this.errorMessage,
    this.claimedCodes = const {},
    this.isSubmitting = false,
    this.awardedXp,
  });

  bool get isScanningPaused => status != ScanQrStatus.waiting;

  bool get isCameraBlocked =>
      cameraStatus == ScanCameraStatus.permissionDenied ||
      cameraStatus == ScanCameraStatus.unavailable;

  String get statusLabel {
    switch (status) {
      case ScanQrStatus.waiting:
        return 'Menunggu kode...';
      case ScanQrStatus.detected:
        return 'Kode terdeteksi';
      case ScanQrStatus.analyzing:
        return isSubmitting
            ? 'Memverifikasi lokasi...'
            : 'Membaca QR dari galeri...';
      case ScanQrStatus.invalid:
        return 'Tidak valid';
      case ScanQrStatus.success:
        return 'Check-in berhasil';
    }
  }

  ScanQrState copyWith({
    ScanQrStatus? status,
    ScanCameraStatus? cameraStatus,
    bool? isTorchOn,
    bool? isTorchAvailable,
    bool? useFrontCamera,
    int? cameraRetryToken,
    String? Function()? detectedCode,
    String? Function()? successPosName,
    String? Function()? errorMessage,
    Set<String>? claimedCodes,
    bool? isSubmitting,
    int? Function()? awardedXp,
  }) {
    return ScanQrState(
      status: status ?? this.status,
      cameraStatus: cameraStatus ?? this.cameraStatus,
      isTorchOn: isTorchOn ?? this.isTorchOn,
      isTorchAvailable: isTorchAvailable ?? this.isTorchAvailable,
      useFrontCamera: useFrontCamera ?? this.useFrontCamera,
      cameraRetryToken: cameraRetryToken ?? this.cameraRetryToken,
      detectedCode: detectedCode != null ? detectedCode() : this.detectedCode,
      successPosName: successPosName != null
          ? successPosName()
          : this.successPosName,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      claimedCodes: claimedCodes ?? this.claimedCodes,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      awardedXp: awardedXp != null ? awardedXp() : this.awardedXp,
    );
  }
}

class ScanQrViewModel extends Notifier<ScanQrState> {
  @override
  ScanQrState build() => const ScanQrState();

  ScanQrRepository get _repository => ref.read(scanQrRepositoryProvider);

  void onCameraStatusChanged(ScanCameraStatus cameraStatus) {
    if (state.cameraStatus == cameraStatus) return;
    state = state.copyWith(
      cameraStatus: cameraStatus,
      isTorchOn: cameraStatus == ScanCameraStatus.ready ? null : false,
    );
  }

  void onTorchAvailabilityChanged(bool isAvailable) {
    if (state.isTorchAvailable == isAvailable) return;
    state = state.copyWith(
      isTorchAvailable: isAvailable,
      isTorchOn: isAvailable ? null : false,
    );
  }

  void retryCamera() {
    state = state.copyWith(
      cameraStatus: ScanCameraStatus.initializing,
      cameraRetryToken: state.cameraRetryToken + 1,
    );
  }

  void toggleTorch() {
    if (state.isCameraBlocked || !state.isTorchAvailable) return;
    state = state.copyWith(isTorchOn: !state.isTorchOn);
  }

  void switchCamera() {
    if (state.isCameraBlocked) return;
    state = state.copyWith(
      useFrontCamera: !state.useFrontCamera,
      isTorchOn: false,
      isTorchAvailable: true,
    );
  }

  void onCodeDetected(String rawValue) {
    final value = rawValue.trim();
    if (value.isEmpty || state.status != ScanQrStatus.waiting) return;
    state = state.copyWith(
      status: ScanQrStatus.detected,
      detectedCode: () => value,
      errorMessage: () => null,
    );
  }

  Future<ScanCodeValidation?> verifyDetectedCode() async {
    final code = state.detectedCode;
    if (state.status != ScanQrStatus.detected || code == null) return null;
    return _claim(code);
  }

  String? validateManualCode(String rawValue) {
    final code = rawValue.trim();
    if (code.length < scanManualCodeMinLength ||
        code.length > scanManualCodeMaxLength) {
      return 'Masukkan minimal 4 - 6 digit kode';
    }
    if (!_repository.validate(code).isValid) {
      return 'Kode hanya boleh berisi huruf dan angka';
    }
    return null;
  }

  Future<ScanCodeValidation?> submitManualCode(String rawValue) async {
    if (validateManualCode(rawValue) != null) return null;
    return _claim(rawValue.trim());
  }

  Future<void> scanFromGallery() async {
    if (state.status == ScanQrStatus.analyzing ||
        state.status == ScanQrStatus.success) {
      return;
    }
    final previous = state;
    state = state.copyWith(
      status: ScanQrStatus.analyzing,
      errorMessage: () => null,
    );
    final result = await ref.read(scanQrImageReaderProvider).pickAndDecode();
    if (!ref.mounted) return;
    switch (result.outcome) {
      case GalleryScanOutcome.found:
        state = state.copyWith(status: ScanQrStatus.waiting);
        onCodeDetected(result.code ?? '');
      case GalleryScanOutcome.cancelled:
        state = previous;
      case GalleryScanOutcome.notFound:
        state = state.copyWith(
          status: ScanQrStatus.invalid,
          detectedCode: () => null,
          errorMessage: () => 'QR tidak ditemukan di gambar',
        );
      case GalleryScanOutcome.unsupported:
        state = state.copyWith(
          status: ScanQrStatus.invalid,
          detectedCode: () => null,
          errorMessage: () =>
              'Pindai dari galeri belum didukung di perangkat ini',
        );
    }
  }

  void rescan() {
    state = state.copyWith(
      status: ScanQrStatus.waiting,
      detectedCode: () => null,
      successPosName: () => null,
      errorMessage: () => null,
      awardedXp: () => null,
    );
  }

  static const String missionArtifactMessage =
      'Kode ini milik misi. Pindai dari layar misi yang sedang berjalan.';
  static const String eventPostMessage =
      'Ini kode pos event. Masukkan lewat halaman Event.';
  static const String unknownDestinationMessage =
      'Destinasi untuk plakat ini belum tersedia.';

  ScanCodeValidation _fail(String code, String message) {
    state = state.copyWith(
      status: ScanQrStatus.invalid,
      detectedCode: () => code,
      errorMessage: () => message,
      isSubmitting: false,
    );
    return ScanCodeValidation(isValid: false, code: code, message: message);
  }

  ExplorationDestination? _destinationNamed(String name) {
    final key = DestinationOverlay.normalizeName(name);
    for (final destination
        in ref.read(explorationRepositoryProvider).getAllDestinations()) {
      if (DestinationOverlay.normalizeName(destination.name) == key) {
        return destination;
      }
    }
    return null;
  }

  /// Plakat codes check in through the server (GPS and radius are still
  /// verified there); mission and event codes belong to their own screens.
  Future<ScanCodeValidation> _claim(String rawValue) async {
    final validation = await _repository.validateAsync(rawValue);
    if (!ref.mounted) return validation;
    if (!validation.isValid) {
      state = state.copyWith(
        status: ScanQrStatus.invalid,
        detectedCode: () => validation.code,
        errorMessage: () => validation.message,
      );
      return validation;
    }
    if (state.claimedCodes.contains(validation.code)) {
      final claimed = ScanCodeValidation(
        isValid: false,
        code: validation.code,
        message: 'Kode ini sudah diklaim',
      );
      state = state.copyWith(
        status: ScanQrStatus.invalid,
        detectedCode: () => claimed.code,
        errorMessage: () => claimed.message,
      );
      return claimed;
    }
    switch (validation.kind) {
      case ScanCodeKind.missionArtifact:
        return _fail(validation.code, missionArtifactMessage);
      case ScanCodeKind.eventPost:
        return _fail(validation.code, eventPostMessage);
      case ScanCodeKind.destination:
        break;
    }
    final name = validation.destinationName;
    final destination = name == null ? null : _destinationNamed(name);
    if (destination == null) {
      return _fail(validation.code, unknownDestinationMessage);
    }

    state = state.copyWith(
      status: ScanQrStatus.analyzing,
      detectedCode: () => validation.code,
      errorMessage: () => null,
      isSubmitting: true,
    );
    final outcome = await ref
        .read(checkedInDestinationsProvider.notifier)
        .submit(destination, method: CheckInMethod.qr, code: validation.code);
    if (!ref.mounted) return validation;
    final result = outcome.result;
    if (result == null) {
      return _fail(validation.code, outcome.error ?? 'Check-in gagal.');
    }

    state = state.copyWith(
      status: ScanQrStatus.success,
      detectedCode: () => validation.code,
      successPosName: () => validation.posName,
      errorMessage: () => null,
      claimedCodes: {...state.claimedCodes, validation.code},
      isSubmitting: false,
      awardedXp: () => result.xpAwarded,
    );
    return ScanCodeValidation(
      isValid: true,
      code: validation.code,
      posName: validation.posName,
      kind: validation.kind,
      destinationName: destination.name,
      xpAwarded: result.xpAwarded,
    );
  }
}

final scanQrViewModelProvider =
    NotifierProvider.autoDispose<ScanQrViewModel, ScanQrState>(
      ScanQrViewModel.new,
    );
