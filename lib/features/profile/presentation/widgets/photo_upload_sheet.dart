import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_image_crop_screen.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Uploads picked files; returns null on success or an error message.
typedef PhotoFilesUploader = Future<String?> Function(List<String> filePaths);

class PhotoUploadSheet extends StatefulWidget {
  static const List<String> sampleSlotPaths = [];

  final ValueChanged<ProfilePhoto>? onPhotoUploaded;

  /// Signed in: every picked file goes to the server through this.
  final PhotoFilesUploader? onUploadFiles;

  /// Slots shown when the sheet opens.
  final List<String> initialSlotPaths;

  const PhotoUploadSheet({
    super.key,
    this.onPhotoUploaded,
    this.onUploadFiles,
    this.initialSlotPaths = const [],
  });

  static Future<void> show(
    BuildContext context, {
    ValueChanged<ProfilePhoto>? onPhotoUploaded,
    PhotoFilesUploader? onUploadFiles,
    List<String> initialSlotPaths = const [],
  }) {
    return showViajaBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => PhotoUploadSheet(
        onPhotoUploaded: onPhotoUploaded,
        onUploadFiles: onUploadFiles,
        initialSlotPaths: initialSlotPaths,
      ),
    );
  }

  /// Signed in: uploads to the server gallery (empty slots); offline: adds
  /// a local sample photo.
  static Future<void> showForProfile(
    BuildContext context,
    ProfileViewModel viewModel,
  ) {
    if (!viewModel.isServerAccount) {
      return show(context, onPhotoUploaded: viewModel.addPhoto);
    }
    return show(
      context,
      initialSlotPaths: const [],
      onUploadFiles: (paths) async {
        final ok = await viewModel.uploadPhotos(paths);
        return ok ? null : (viewModel.errorMessage ?? 'Gagal mengunggah foto');
      },
    );
  }

  @override
  State<PhotoUploadSheet> createState() => _PhotoUploadSheetState();
}

class _PhotoUploadSheetState extends State<PhotoUploadSheet> {
  late final List<String> _slotImagePaths = List.of(widget.initialSlotPaths);
  bool _isUploading = false;

  Future<void> _uploadToServer(PhotoFilesUploader upload) async {
    setState(() => _isUploading = true);
    final messenger = ScaffoldMessenger.of(context);
    final error = await upload(List.of(_slotImagePaths));
    if (!mounted) return;
    setState(() => _isUploading = false);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    AppNav.pop(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Foto berhasil diunggah!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_slotImagePaths.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal 4 foto telah tercapai.')),
      );
      return;
    }
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final cropped = await AppImageCropScreen.crop(
        context,
        sourcePath: file.path,
        title: 'Potong Foto Galeri',
      );
      if (cropped != null && mounted) {
        setState(() {
          _slotImagePaths.add(cropped);
        });
      }
    } catch (_) {}
  }

  void _removePhotoAt(int index) {
    if (index >= 0 && index < _slotImagePaths.length) {
      setState(() {
        _slotImagePaths.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tambah Foto Galeri',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSourceCard(
                      icon: Icons.camera_alt_rounded,
                      title: 'Ambil Kamera',
                      subtitle: 'Potret langsung momen di lokasi',
                      onTap: () => _pickImage(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSourceCard(
                      icon: Icons.photo_library_rounded,
                      title: 'Pilih dari Galeri',
                      subtitle: 'Upload foto dari galeri HP',
                      onTap: () => _pickImage(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FOTO TERPILIH',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    '${_slotImagePaths.length}/4 Foto',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: context.brandColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _buildSlotItem(i)),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.14)
                      : AppColors.brandBluePastel.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.35)
                        : AppColors.brandBluePastel,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: context.brandColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Maksimal 4 foto (format JPG/PNG maks. 10MB per foto). Pastikan foto jelas dan orisinal.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.isDarkMode
                              ? context.textSecondary
                              : AppColors.brandBlueDark,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _slotImagePaths.isEmpty || _isUploading
                      ? null
                      : () {
                          final upload = widget.onUploadFiles;
                          if (upload != null) {
                            _uploadToServer(upload);
                            return;
                          }
                          if (widget.onPhotoUploaded != null &&
                              _slotImagePaths.isNotEmpty) {
                            final now = DateTime.now().millisecondsSinceEpoch;
                            for (var i = 0; i < _slotImagePaths.length; i++) {
                              final path = _slotImagePaths[i];
                              widget.onPhotoUploaded!(
                                ProfilePhoto(
                                  id: 'uploaded-$now-$i',
                                  title: _getPhotoTitle(path),
                                  location: _getPhotoLocation(path),
                                  date: 'Hari Ini',
                                  likesCount: 1,
                                  imagePath: path,
                                  caption:
                                      'Dokumentasi momen baru di destinasi impian bersama Viaja.',
                                ),
                              );
                            }
                          }
                          AppNav.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Foto berhasil diunggah!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: _isUploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.cardWhite,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Unggah Foto',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: TextButton(
                  onPressed: _isUploading
                      ? null
                      : () => AppNav.pop(context),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 106,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.subtleBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.brandBluePastel,
              ),
              child: Icon(icon, size: 18, color: context.brandColor),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: context.textMuted,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (ctx, err, stack) => Container(
          color: ctx.dividerColor,
          child: Icon(
            Icons.image,
            size: 24,
            color: ctx.textMuted,
          ),
        ),
      );
    }
    return AppImagePath.image(
      path,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (ctx, err, stack) => Container(
        color: ctx.dividerColor,
        child: Icon(
          Icons.image,
          size: 24,
          color: ctx.textMuted,
        ),
      ),
    );
  }

  Widget _buildSlotItem(int index) {
    if (index < _slotImagePaths.length) {
      final imgPath = _slotImagePaths[index];
      return AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _buildSlotImage(imgPath),
            ),
            if (index == 0)
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBlue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Utama',
                    style: GoogleFonts.poppins(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 2,
              right: 2,
              child: InkWell(
                onTap: () => _removePhotoAt(index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.badgeRed,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 13,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (index == _slotImagePaths.length) {
      return InkWell(
        onTap: () => _pickImage(ImageSource.gallery),
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.14)
                  : AppColors.brandBluePastel.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.brandColor),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_alt_outlined,
                  size: 16,
                  color: context.brandColor,
                ),
                const SizedBox(height: 2),
                Text(
                  'Tambah',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: context.brandColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      return AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: context.subtleBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.borderColor),
          ),
          alignment: Alignment.center,
          child: Text(
            'Slot ${index + 1}',
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: context.textMuted,
            ),
          ),
        ),
      );
    }
  }

  String _getPhotoTitle(String path) => 'Foto Eksplorasi';

  String _getPhotoLocation(String path) => 'Indonesia';
}
