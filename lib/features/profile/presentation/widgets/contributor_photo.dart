import 'dart:io';

import 'package:image_picker/image_picker.dart';

/// Rules for photos a contributor sends (destination cover and gallery,
/// mission reference photos). The server enforces the same type and size.
const int contributorPhotoMaxBytes = 5 * 1024 * 1024;
const double contributorPhotoMaxSide = 1920;
const int contributorPhotoQuality = 85;
const Set<String> contributorPhotoExtensions = {'jpg', 'jpeg', 'png', 'webp'};

/// Null when the photo may be uploaded, else the message to show.
String? validateContributorPhoto({required String path, required int bytes}) {
  final dot = path.lastIndexOf('.');
  final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  if (!contributorPhotoExtensions.contains(extension)) {
    return 'Foto harus berformat JPG, PNG, atau WebP.';
  }
  if (bytes > contributorPhotoMaxBytes) {
    return 'Ukuran foto maksimal 5 MB.';
  }
  return null;
}

/// Opens the gallery and returns the chosen photos, already shrunk to
/// [contributorPhotoMaxSide] on the longest side and compressed.
Future<List<XFile>> pickContributorPhotos({int limit = 1}) async {
  final picker = ImagePicker();
  if (limit <= 1) {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: contributorPhotoMaxSide,
      maxHeight: contributorPhotoMaxSide,
      imageQuality: contributorPhotoQuality,
    );
    return [?file];
  }
  return picker.pickMultiImage(
    maxWidth: contributorPhotoMaxSide,
    maxHeight: contributorPhotoMaxSide,
    imageQuality: contributorPhotoQuality,
    limit: limit,
  );
}

/// Size of the file at [path] in bytes; 0 when it cannot be read.
Future<int> contributorPhotoBytes(String path) async {
  try {
    return await File(path).length();
  } catch (_) {
    return 0;
  }
}
