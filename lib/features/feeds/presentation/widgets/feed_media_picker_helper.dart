import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class FeedMediaPickerHelper {
  static final ImagePicker _picker = ImagePicker();
  static final RegExp _videoExtensionPattern = RegExp(
    r'\.(mp4|mov|avi|mkv|webm|3gp|m4v)$',
    caseSensitive: false,
  );

  static bool _isVideoPath(String path) => _videoExtensionPattern.hasMatch(path.trim());

  static Future<String?> pickFromCamera({
    BuildContext? context,
    bool crop = true,
  }) async {
    return _pickImage(ImageSource.camera, context: context, crop: crop);
  }

  static Future<String?> pickFromGallery({
    BuildContext? context,
    bool crop = true,
  }) async {
    return _pickImage(ImageSource.gallery, context: context, crop: crop);
  }

  static Future<String?> pickMedia({
    BuildContext? context,
    bool crop = true,
  }) async {
    try {
      final XFile? file = await _picker.pickMedia(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null) {
        return null;
      }
      if (crop &&
          context != null &&
          context.mounted &&
          !_isVideoPath(file.path)) {
        return await AppImageCropScreen.crop(
          context,
          sourcePath: file.path,
          title: 'Potong Foto',
        );
      }
      return file.path;
    } on PlatformException catch (_) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Akses media / file tidak diizinkan atau tidak tersedia.',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            backgroundColor: AppColors.navyDarkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<List<String>> pickMultipleImages({
    BuildContext? context,
    bool crop = true,
  }) async {
    try {
      final List<XFile> files = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
        limit: 4,
      );
      if (!crop || context == null || !context.mounted) {
        return files.map((f) => f.path).toList();
      }
      final results = <String>[];
      for (var i = 0; i < files.length; i++) {
        if (!context.mounted) break;
        final cropped = await AppImageCropScreen.crop(
          context,
          sourcePath: files[i].path,
          title: files.length > 1
              ? 'Potong Foto (${i + 1}/${files.length})'
              : 'Potong Foto',
        );
        if (cropped != null) {
          results.add(cropped);
        }
      }
      return results;
    } catch (_) {
      return const [];
    }
  }

  static Future<String?> _pickImage(
    ImageSource source, {
    BuildContext? context,
    bool crop = true,
  }) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null) {
        return null;
      }
      if (crop && context != null && context.mounted) {
        return await AppImageCropScreen.crop(
          context,
          sourcePath: file.path,
          title: 'Potong Foto',
        );
      }
      return file.path;
    } on PlatformException catch (_) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Akses ${source == ImageSource.camera ? 'kamera' : 'galeri'} tidak diizinkan atau tidak tersedia.',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            backgroundColor: AppColors.navyDarkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> showSourceSelectorSheet(
    BuildContext context, {
    String title = 'Pilih Sumber Foto',
    bool crop = true,
  }) async {
    final ImageSource? selectedSource = await showViajaBottomSheet<ImageSource>(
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
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: sheetContext.isDarkMode
                        ? AppColors.brandBlue.withValues(alpha: 0.16)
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
                  'Ambil dari Kamera',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sheetContext.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Buka kamera dan ambil foto baru',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: sheetContext.textMuted,
                  ),
                ),
                onTap: () => AppNav.pop(sheetContext, ImageSource.camera),
              ),
              const SizedBox(height: 6),
              ListTile(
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
                  'Pilih dari Galeri',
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
                    color: sheetContext.textMuted,
                  ),
                ),
                onTap: () => AppNav.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedSource == null) {
      return null;
    }

    if (!context.mounted) return null;
    return _pickImage(selectedSource, context: context, crop: crop);
  }

  static Widget buildImageWidget(
    String path, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? errorPlaceholder,
  }) {
    if (isNetworkPath(path)) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (ctx, error, stackTrace) =>
            errorPlaceholder ??
            Container(
              width: width,
              height: height,
              color: ctx.subtleBg,
              child: Icon(
                Icons.broken_image_rounded,
                color: ctx.textMuted,
                size: 24,
              ),
            ),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (ctx, error, stackTrace) =>
            errorPlaceholder ??
            Container(
              width: width,
              height: height,
              color: ctx.subtleBg,
              child: Icon(
                Icons.broken_image_rounded,
                color: ctx.textMuted,
                size: 24,
              ),
            ),
      );
    }

    return AppImagePath.image(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (ctx, error, stackTrace) =>
          errorPlaceholder ??
          Container(
            width: width,
            height: height,
            color: ctx.subtleBg,
            child: Icon(
              Icons.broken_image_rounded,
              color: ctx.textMuted,
              size: 24,
            ),
          ),
    );
  }

  /// Images uploaded to the server come back as http(s) URLs.
  static bool isNetworkPath(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  static ImageProvider getImageProvider(String path) {
    return AppImagePath.provider(path) ?? AssetImage(path);
  }

  /// Provider for reading an image's natural size without sharing the image
  /// stream used for display (see [AppImagePath.providerForMeasurement]).
  static ImageProvider getImageProviderForMeasurement(String path) {
    return AppImagePath.providerForMeasurement(path) ?? AssetImage(path);
  }
}

/// An asset, network URL or file image; [fallback] when the path is empty
/// or the image fails to load.
Widget feedPathImage(
  String path, {
  required Widget fallback,
  BoxFit fit = BoxFit.cover,
}) {
  if (path.trim().isEmpty) return fallback;
  return Image(
    image: FeedMediaPickerHelper.getImageProvider(path),
    fit: fit,
    filterQuality: FilterQuality.high,
    errorBuilder: (context, error, stack) => fallback,
  );
}
