import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

/// A photo taken for a photo waypoint.
class PickedWaypointPhoto {
  final Uint8List bytes;
  final String fileName;

  const PickedWaypointPhoto({required this.bytes, required this.fileName});
}

/// Thrown when the OS refuses camera access while taking a waypoint photo.
class CameraPermissionDeniedException implements Exception {
  final String message;

  const CameraPermissionDeniedException([
    this.message =
        'Izin kamera ditolak. Aktifkan izin kamera di Pengaturan untuk mengambil foto verifikasi.',
  ]);
}

typedef WaypointPhotoPicker = Future<PickedWaypointPhoto?> Function();

/// Opens the app's OS permission settings; tests override it.
final waypointAppSettingsOpenerProvider = Provider<Future<bool> Function()>((
  ref,
) {
  return Geolocator.openAppSettings;
});

bool _isPermissionDenied(PlatformException error) {
  final code = error.code.toLowerCase();
  final message = (error.message ?? '').toLowerCase();
  return code == 'camera_access_denied' ||
      code.contains('denied') ||
      code.contains('permission') ||
      message.contains('denied') ||
      message.contains('permission');
}

/// Opens the camera (never the gallery: the photo must be taken on the
/// spot). Null when the user cancels. Tests override it.
final waypointPhotoPickerProvider = Provider<WaypointPhotoPicker>((ref) {
  return () async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return null;
      return PickedWaypointPhoto(
        bytes: await file.readAsBytes(),
        fileName: file.name.isEmpty ? 'waypoint.jpg' : file.name,
      );
    } on PlatformException catch (error) {
      if (_isPermissionDenied(error)) {
        throw const CameraPermissionDeniedException();
      }
      rethrow;
    }
  };
});
