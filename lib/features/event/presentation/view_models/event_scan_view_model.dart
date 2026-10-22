import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';

/// Event codes are 5 (seeded checkpoints) to 12 letters and digits.
const int eventCodeMinLength = 5;
const int eventCodeMaxLength = 12;
const String eventCodeLengthLabel = '$eventCodeMinLength–$eventCodeMaxLength';

class EventScanState {
  final ScanQrStatus status;
  final ScanCameraStatus cameraStatus;
  final bool isTorchOn;
  final bool isTorchAvailable;
  final bool useFrontCamera;
  final int cameraRetryToken;
  final String? detectedCode;
  final String? message;
  final EventValidationStatus? outcome;
  final String? claimedLocationName;
  final bool isSubmitting;

  const EventScanState({
    this.status = ScanQrStatus.waiting,
    this.cameraStatus = ScanCameraStatus.initializing,
    this.isTorchOn = false,
    this.isTorchAvailable = true,
    this.useFrontCamera = false,
    this.cameraRetryToken = 0,
    this.detectedCode,
    this.message,
    this.outcome,
    this.claimedLocationName,
    this.isSubmitting = false,
  });

  bool get isScanningPaused => status != ScanQrStatus.waiting;

  bool get isCameraBlocked =>
      cameraStatus == ScanCameraStatus.permissionDenied ||
      cameraStatus == ScanCameraStatus.unavailable;

  bool get isOutOfRange => outcome == EventValidationStatus.outOfRange;

  String get statusLabel {
    switch (status) {
      case ScanQrStatus.waiting:
        return 'Menunggu kode...';
      case ScanQrStatus.detected:
        return 'Kode terdeteksi';
      case ScanQrStatus.analyzing:
        return 'Membaca QR dari galeri...';
      case ScanQrStatus.invalid:
        return isOutOfRange ? 'Di luar lokasi event' : 'Tidak valid';
      case ScanQrStatus.success:
        return 'Kunci ditemukan';
    }
  }

  EventScanState copyWith({
    ScanQrStatus? status,
    ScanCameraStatus? cameraStatus,
    bool? isTorchOn,
    bool? isTorchAvailable,
    bool? useFrontCamera,
    int? cameraRetryToken,
    String? Function()? detectedCode,
    String? Function()? message,
    EventValidationStatus? Function()? outcome,
    String? Function()? claimedLocationName,
    bool? isSubmitting,
  }) {
    return EventScanState(
      status: status ?? this.status,
      cameraStatus: cameraStatus ?? this.cameraStatus,
      isTorchOn: isTorchOn ?? this.isTorchOn,
      isTorchAvailable: isTorchAvailable ?? this.isTorchAvailable,
      useFrontCamera: useFrontCamera ?? this.useFrontCamera,
      cameraRetryToken: cameraRetryToken ?? this.cameraRetryToken,
      detectedCode: detectedCode != null ? detectedCode() : this.detectedCode,
      message: message != null ? message() : this.message,
      outcome: outcome != null ? outcome() : this.outcome,
      claimedLocationName: claimedLocationName != null
          ? claimedLocationName()
          : this.claimedLocationName,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class EventScanViewModel extends Notifier<EventScanState> {
  EventScanViewModel(this.targetLocationId);

  final String? targetLocationId;

  @override
  EventScanState build() => const EventScanState();

  EventStopProximity? get target {
    final stops = ref.read(eventStopsProximityProvider);
    final requested = targetLocationId;
    if (requested != null) {
      final match = eventStopById(stops, requested);
      if (match != null) return match;
    }
    return ref.read(eventScannableStopProvider) ??
        ref.read(eventNextPendingStopProvider);
  }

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
    final value = rawValue.trim().toUpperCase();
    if (value.isEmpty || state.status != ScanQrStatus.waiting) return;
    state = state.copyWith(
      status: ScanQrStatus.detected,
      detectedCode: () => value,
      message: () => null,
      outcome: () => null,
    );
  }

  String? validateManualCode(String rawValue) {
    final code = rawValue.trim();
    if (code.length < eventCodeMinLength || code.length > eventCodeMaxLength) {
      return 'Kode rahasia terdiri dari $eventCodeLengthLabel karakter';
    }
    if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(code)) {
      return 'Kode hanya boleh berisi huruf dan angka';
    }
    return null;
  }

  Future<EventValidationResult?> submitManualCode(String rawValue) async {
    if (validateManualCode(rawValue) != null) return null;
    return _claim(rawValue.trim().toUpperCase());
  }

  Future<EventValidationResult?> verifyDetectedCode() async {
    final code = state.detectedCode;
    if (state.status != ScanQrStatus.detected || code == null) return null;
    return _claim(code);
  }

  Future<void> scanFromGallery() async {
    if (state.status == ScanQrStatus.analyzing ||
        state.status == ScanQrStatus.success) {
      return;
    }
    final previous = state;
    state = state.copyWith(status: ScanQrStatus.analyzing);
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
          outcome: () => EventValidationStatus.invalidCode,
          message: () => 'QR tidak ditemukan di gambar',
        );
      case GalleryScanOutcome.unsupported:
        state = state.copyWith(
          status: ScanQrStatus.invalid,
          detectedCode: () => null,
          outcome: () => EventValidationStatus.invalidCode,
          message: () => 'Pindai dari galeri belum didukung di perangkat ini',
        );
    }
  }

  void rescan() {
    state = state.copyWith(
      status: ScanQrStatus.waiting,
      detectedCode: () => null,
      message: () => null,
      outcome: () => null,
      claimedLocationName: () => null,
    );
  }

  Future<EventValidationResult?> _claim(String code) async {
    if (state.isSubmitting) return null;
    final stop = target;
    if (stop == null) {
      return _fail(
        code,
        const EventValidationResult(
          status: EventValidationStatus.alreadyClaimed,
          message: 'Semua kode rahasia event ini sudah kamu temukan.',
        ),
      );
    }
    if (!stop.isInRange) {
      return _fail(
        code,
        EventValidationResult(
          status: EventValidationStatus.outOfRange,
          message:
              'Kamu masih ${stop.distanceLabel} dari '
              '${stop.location.name}. Kode hanya sah dalam radius '
              '${stop.location.radiusMeters.round()} m.',
          locationName: stop.location.name,
        ),
      );
    }
    state = state.copyWith(isSubmitting: true);
    final result = await ref
        .read(eventViewModelProvider.notifier)
        .claimKey(stop.location.id, code);
    if (!ref.mounted) return result;
    state = state.copyWith(isSubmitting: false);
    if (!result.isSuccess) return _fail(code, result);
    state = state.copyWith(
      status: ScanQrStatus.success,
      detectedCode: () => code,
      outcome: () => result.status,
      message: () => result.message,
      claimedLocationName: () => result.locationName,
    );
    return result;
  }

  EventValidationResult _fail(String code, EventValidationResult result) {
    state = state.copyWith(
      status: ScanQrStatus.invalid,
      detectedCode: () => code,
      outcome: () => result.status,
      message: () => result.message,
    );
    return result;
  }
}

final eventScanViewModelProvider = NotifierProvider.autoDispose
    .family<EventScanViewModel, EventScanState, String?>(
      EventScanViewModel.new,
    );
