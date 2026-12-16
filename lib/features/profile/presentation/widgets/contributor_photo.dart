import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Rules for photos a contributor sends (destination cover and gallery,
/// mission reference photos). The server enforces the same type and size.
const int contributorPhotoMaxBytes = 5 * 1024 * 1024;
const double contributorPhotoMaxSide = 1920;
const int contributorPhotoQuality = 85;
const Set<String> contributorPhotoExtensions = {'jpg', 'jpeg', 'png', 'webp'};

/// Null when the photo may be uploaded, else the message to show.
String? validateContributorPhoto({required String path, required int bytes}) {
  final isWebBlob =
      kIsWeb || path.startsWith('blob:') || path.startsWith('data:');
  if (!isWebBlob) {
    final dot = path.lastIndexOf('.');
    final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
    if (!contributorPhotoExtensions.contains(extension)) {
      return 'Foto harus berformat JPG, PNG, atau WebP.';
    }
  }
  if (bytes > contributorPhotoMaxBytes) {
    return 'Ukuran foto maksimal 5 MB.';
  }
  return null;
}

/// Shows a bottom sheet letting the contributor pick Camera or Gallery when
/// [context] is provided, then picks photo(s) shrunk to
/// [contributorPhotoMaxSide] on the longest side and compressed, and lets
/// the contributor crop each photo when [crop] is enabled.
Future<List<XFile>> pickContributorPhotos({
  int limit = 1,
  BuildContext? context,
  String title = 'Pilih Sumber Foto',
  CropAspectPreset initialPreset = CropAspectPreset.original,
  bool crop = true,
}) async {
  ImageSource? source = ImageSource.gallery;
  if (context != null) {
    source = await showContributorPhotoSourceSheet(context, title: title);
    if (source == null) return const [];
  }

  final picker = ImagePicker();
  try {
    final List<XFile> picked;
    if (source == ImageSource.camera || limit <= 1) {
      final file = await picker.pickImage(
        source: source,
        maxWidth: contributorPhotoMaxSide,
        maxHeight: contributorPhotoMaxSide,
        imageQuality: contributorPhotoQuality,
      );
      picked = [?file];
    } else {
      picked = await picker.pickMultiImage(
        maxWidth: contributorPhotoMaxSide,
        maxHeight: contributorPhotoMaxSide,
        imageQuality: contributorPhotoQuality,
        limit: limit,
      );
    }
    if (!crop || context == null || !context.mounted || picked.isEmpty) {
      return picked;
    }
    final croppedFiles = <XFile>[];
    for (var i = 0; i < picked.length; i++) {
      if (!context.mounted) break;
      final cropped = await AppImageCropScreen.crop(
        context,
        sourcePath: picked[i].path,
        initialPreset: initialPreset,
        title: picked.length > 1
            ? 'Potong Foto (${i + 1}/${picked.length})'
            : 'Potong Foto',
      );
      if (cropped != null) {
        croppedFiles.add(XFile(cropped));
      }
    }
    return croppedFiles;
  } catch (_) {
    return const [];
  }
}

/// Bottom sheet offering Kamera or Galeri as photo source.
Future<ImageSource?> showContributorPhotoSourceSheet(
  BuildContext context, {
  String title = 'Pilih Sumber Foto',
}) {
  return showViajaBottomSheet<ImageSource>(
    context: context,
    constraints: ResponsiveLayout.sheetConstraints(context),
    backgroundColor: context.cardBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: sheetContext.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              key: const ValueKey('contributor-photo-source-camera'),
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: sheetContext.isDarkMode
                      ? sheetContext.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.photo_camera_rounded,
                  color: sheetContext.brandColor,
                  size: 22,
                ),
              ),
              title: Text(
                'Kamera',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: sheetContext.textPrimary,
                ),
              ),
              subtitle: Text(
                'Ambil foto langsung menggunakan kamera',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: sheetContext.textSecondary,
                ),
              ),
              onTap: () => AppNav.pop(sheetContext, ImageSource.camera),
            ),
            const SizedBox(height: 6),
            ListTile(
              key: const ValueKey('contributor-photo-source-gallery'),
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: sheetContext.isDarkMode
                      ? AppColors.successGreen.withValues(alpha: 0.16)
                      : AppColors.successGreenPastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: AppColors.successGreen,
                  size: 22,
                ),
              ),
              title: Text(
                'Galeri',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: sheetContext.textPrimary,
                ),
              ),
              subtitle: Text(
                'Pilih foto dari penyimpanan perangkat',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: sheetContext.textSecondary,
                ),
              ),
              onTap: () => AppNav.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Size of the file at [path] in bytes; 0 when it cannot be read.
Future<int> contributorPhotoBytes(String path) async {
  try {
    if (kIsWeb || path.startsWith('blob:') || path.startsWith('data:')) {
      return await XFile(path).length();
    }
    return await File(path).length();
  } catch (_) {
    return 0;
  }
}
