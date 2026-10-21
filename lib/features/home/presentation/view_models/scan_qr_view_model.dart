import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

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
        return 'Membaca QR dari galeri...';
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

  ScanCodeValidation? verifyDetectedCode() {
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

  ScanCodeValidation? submitManualCode(String rawValue) {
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
    );
  }

  ScanCodeValidation _claim(String rawValue) {
    final validation = _repository.validate(rawValue);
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
    ref.read(userProgressProvider.notifier).addXp(scanQrXpReward);
    state = state.copyWith(
      status: ScanQrStatus.success,
      detectedCode: () => validation.code,
      successPosName: () => validation.posName,
      errorMessage: () => null,
      claimedCodes: {...state.claimedCodes, validation.code},
    );
    return validation;
  }
}

final scanQrViewModelProvider =
    NotifierProvider.autoDispose<ScanQrViewModel, ScanQrState>(
      ScanQrViewModel.new,
    );
