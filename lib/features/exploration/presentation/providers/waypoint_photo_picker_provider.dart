import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// A photo taken for a photo waypoint.
class PickedWaypointPhoto {
  final Uint8List bytes;
  final String fileName;

  const PickedWaypointPhoto({required this.bytes, required this.fileName});
}

typedef WaypointPhotoPicker = Future<PickedWaypointPhoto?> Function();

/// Opens the camera (never the gallery: the photo must be taken on the
/// spot). Null when the user cancels. Tests override it.
final waypointPhotoPickerProvider = Provider<WaypointPhotoPicker>((ref) {
  return () async {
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
  };
});
