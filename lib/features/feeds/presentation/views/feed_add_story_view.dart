import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_location_resolver.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_dialogs.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';

class FeedAddStoryView extends ConsumerStatefulWidget {
  const FeedAddStoryView({super.key});

  @override
  ConsumerState<FeedAddStoryView> createState() => _FeedAddStoryViewState();
}

class _FeedAddStoryViewState extends ConsumerState<FeedAddStoryView> {
  final TextEditingController _captionController = TextEditingController();

  String? _selectedImagePath;
  String? _capturedPhotoPath;
  Uint8List? _capturedPhotoBytes;
  String? _capturedPhotoName;
  String _selectedAudience = 'Semua orang';

  CameraController? _cameraController;
  List<CameraDescription> _availableCameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraLoading = true;
  bool _isCameraInitialized = false;
  bool _isCameraUnavailable = false;
  String _cameraErrorMessage =
      'Izin kamera ditolak atau kamera tidak tersedia.';
  bool _isTakingPhoto = false;
  bool _isPublishing = false;
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    _openCamera(resetState: false);
  }

  Future<void> _openCamera({bool resetState = true}) async {
    if (resetState && mounted) {
      setState(() {
        _isCameraLoading = true;
        _isCameraUnavailable = false;
      });
    }
    try {
      final cameras = await availableCameras().timeout(
        const Duration(seconds: 5),
      );
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _isCameraLoading = false;
          _isCameraInitialized = false;
          _isCameraUnavailable = true;
          _cameraErrorMessage =
              'Kamera tidak tersedia atau izin kamera ditolak. Buka Pengaturan untuk mengaktifkan kamera, atau pilih foto dari Galeri.';
        });
        return;
      }
      _availableCameras = cameras;
      final backIdx = cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIdx != -1 ? backIdx : 0;
      await _initControllerWithCamera(cameras[_selectedCameraIndex]);
    } on CameraException catch (e) {
      if (!mounted) return;
      final isDenied =
          e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('restricted');
      setState(() {
        _isCameraLoading = false;
        _isCameraInitialized = false;
        _isCameraUnavailable = true;
        _cameraErrorMessage = isDenied
            ? 'Izin kamera ditolak. Buka Pengaturan untuk mengizinkan akses kamera, atau pilih foto dari Galeri.'
            : 'Kamera tidak dapat dibuka saat ini. Periksa izin kamera di Pengaturan atau pilih foto dari Galeri.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isCameraLoading = false;
        _isCameraInitialized = false;
        _isCameraUnavailable = true;
        _cameraErrorMessage =
            'Izin kamera ditolak atau kamera tidak tersedia. Buka Pengaturan untuk mengizinkan akses kamera, atau pilih foto dari Galeri.';
      });
    }
  }

  Future<void> _initControllerWithCamera(CameraDescription camera) async {
    final oldController = _cameraController;
    if (oldController != null) {
      await oldController.dispose();
    }
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      if (_isFlashOn && camera.lensDirection != CameraLensDirection.front) {
        try {
          await controller.setFlashMode(FlashMode.torch);
        } catch (_) {
          _isFlashOn = false;
        }
      } else {
        _isFlashOn = false;
      }
      setState(() {
        _cameraController = controller;
        _isCameraInitialized = true;
        _isCameraLoading = false;
        _isCameraUnavailable = false;
      });
    } on CameraException catch (e) {
      await controller.dispose();
      if (!mounted) return;
      final isDenied =
          e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('restricted');
      setState(() {
        _isCameraInitialized = false;
        _isCameraLoading = false;
        _isCameraUnavailable = true;
        _cameraErrorMessage = isDenied
            ? 'Izin kamera ditolak. Buka Pengaturan untuk mengizinkan akses kamera, atau pilih foto dari Galeri.'
            : 'Kamera gagal dijalankan. Periksa izin kamera di Pengaturan atau pilih foto dari Galeri.';
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _isCameraInitialized = false;
        _isCameraLoading = false;
        _isCameraUnavailable = true;
        _cameraErrorMessage =
            'Kamera tidak dapat dibuka saat ini. Buka Pengaturan atau pilih foto dari Galeri.';
      });
    }
  }

  Future<void> _flipCamera() async {
    if (_availableCameras.length < 2) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedCameraIndex =
          (_selectedCameraIndex + 1) % _availableCameras.length;
      _isCameraInitialized = false;
      _capturedPhotoPath = null;
    });
    await _initControllerWithCamera(_availableCameras[_selectedCameraIndex]);
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    HapticFeedback.lightImpact();
    final newFlash = !_isFlashOn;
    try {
      await _cameraController!.setFlashMode(
        newFlash ? FlashMode.torch : FlashMode.off,
      );
      setState(() {
        _isFlashOn = newFlash;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _captionController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  void _onClose() {
    Navigator.of(context).pop();
  }

  Future<void> _openGalleryPicker() async {
    final picked = await FeedMediaPickerHelper.pickFromGallery(
      context: context,
    );
    if (picked != null && picked.isNotEmpty && mounted) {
      setState(() {
        _capturedPhotoPath = picked;
        _selectedImagePath = picked;
        _capturedPhotoBytes = null;
        _capturedPhotoName = null;
      });
    }
  }

  Future<void> _snapPhoto() async {
    if (_isTakingPhoto) return;
    if (_capturedPhotoPath != null) {
      setState(() {
        _capturedPhotoPath = null;
        _selectedImagePath = null;
        _capturedPhotoBytes = null;
        _capturedPhotoName = null;
      });
      return;
    }

    if (_cameraController != null && _cameraController!.value.isInitialized) {
      setState(() => _isTakingPhoto = true);
      HapticFeedback.heavyImpact();
      try {
        final XFile file = await _cameraController!.takePicture();
        final bytes = await file.readAsBytes();
        final rawName = file.name.trim();
        final hasExt = RegExp(
          r'\.(jpe?g|png|webp)$',
          caseSensitive: false,
        ).hasMatch(rawName);
        final safeName = hasExt
            ? rawName
            : 'story_${DateTime.now().millisecondsSinceEpoch}.jpg';
        if (mounted) {
          setState(() {
            _capturedPhotoPath = file.path;
            _selectedImagePath = file.path;
            _capturedPhotoBytes = bytes;
            _capturedPhotoName = safeName;
            _isTakingPhoto = false;
          });
          return;
        }
      } catch (_) {}
      if (mounted) {
        setState(() => _isTakingPhoto = false);
      }
    } else {
      final photo = await FeedMediaPickerHelper.pickFromCamera(
        context: context,
      );
      if (photo != null && photo.isNotEmpty && mounted) {
        setState(() {
          _capturedPhotoPath = photo;
          _selectedImagePath = photo;
          _capturedPhotoBytes = null;
          _capturedPhotoName = null;
        });
      }
    }
  }

  void _showEmojiPicker() {
    const emojis = ['🌊', '✨', '🏔️', '🎒', '📸', '🌅', '🌴', '🔥', '📍', '⭐'];
    showModalBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (emojiContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sisipkan Emoji Petualangan',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: emojis.map((emoji) {
                    return InkWell(
                      onTap: () {
                        final currentText = _captionController.text;
                        if (currentText.length + emoji.length <= 150) {
                          _captionController.text = '$currentText $emoji';
                        }
                        Navigator.of(emojiContext).pop();
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAudiencePicker() {
    final audienceOptions = [
      {
        'title': 'Semua orang',
        'subtitle': 'Publik • Tayang 24 jam',
        'icon': Icons.language_rounded,
      },
      {
        'title': 'Pengikut saja',
        'subtitle': 'Hanya penjelajah yang mengikutimu',
        'icon': Icons.people_outline_rounded,
      },
      {
        'title': 'Teman dekat',
        'subtitle': 'Lingkaran petualang pilihanmu',
        'icon': Icons.star_outline_rounded,
      },
    ];

    showModalBottomSheet<void>(
      context: context,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.eventSurfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (pickerContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateTextLight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Siapa yang bisa melihat cerita ini?',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 14),
              ...audienceOptions.map((opt) {
                final isSelected = opt['title'] == _selectedAudience;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandBlue.withValues(alpha: 0.2)
                          : AppColors.eventCardDark,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      opt['icon'] as IconData,
                      color: isSelected
                          ? AppColors.brandBlueLight
                          : AppColors.slateTextLight,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    opt['title'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  subtitle: Text(
                    opt['subtitle'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.slateTextLight,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.brandBlue,
                          size: 22,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedAudience = opt['title'] as String;
                    });
                    Navigator.of(pickerContext).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onShareStory() async {
    final activePath = _capturedPhotoPath ?? _selectedImagePath;
    if (activePath == null || activePath.isEmpty || _isPublishing) return;

    setState(() => _isPublishing = true);
    final resolvedLocation = ref.read(feedResolvedLocationProvider).location;
    final caption = _captionController.text.trim();
    final result = await ref
        .read(feedsViewModelProvider.notifier)
        .publishStory(
          imagePath: activePath,
          imageBytes: _capturedPhotoBytes,
          imageFileName: _capturedPhotoName,
          caption: caption,
          location: resolvedLocation,
          isVideo: false,
        );

    if (!mounted) return;
    setState(() => _isPublishing = false);
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Story gagal dibagikan.')),
      );
      return;
    }
    await FeedDialogs.showSuccess(
      context: context,
      title: 'Sukses',
      message:
          'Story berhasil dibagikan! '
          '${result.xpMessage(limitNote: 'XP story hari ini sudah diterima.')}',
      buttonText: 'Selesai',
      onContinue: () {
        Navigator.of(context).pop();
      },
    );
  }

  Widget _buildStoryBackground() {
    final previewPath = _capturedPhotoPath ?? _selectedImagePath;
    if (previewPath != null && previewPath.isNotEmpty) {
      return previewPath.startsWith('assets/')
          ? Image.asset(
              previewPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.eventCardDark,
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_rounded,
                    color: AppColors.slateTextLight,
                    size: 48,
                  ),
                ),
              ),
            )
          : AppImagePath.image(
              previewPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.eventCardDark,
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_rounded,
                    color: AppColors.slateTextLight,
                    size: 48,
                  ),
                ),
              ),
            );
    }

    if (_isCameraInitialized &&
        _cameraController != null &&
        _cameraController!.value.isInitialized) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _cameraController!.value.previewSize?.height ?? 1,
            height: _cameraController!.value.previewSize?.width ?? 1,
            child: CameraPreview(_cameraController!),
          ),
        ),
      );
    }

    if (_isCameraUnavailable) {
      return Container(
        color: AppColors.eventSurfaceDark,
        padding: const EdgeInsets.fromLTRB(32, 110, 32, 320),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.no_photography_rounded,
                  color: AppColors.cardWhite,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _cameraErrorMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.cardWhite,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (!kIsWeb)
                    ElevatedButton.icon(
                      onPressed: Geolocator.openAppSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(Icons.settings_rounded, size: 16),
                      label: Text(
                        'Buka Pengaturan',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: _openCamera,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.cardWhite,
                      side: BorderSide(
                        color: AppColors.cardWhite.withValues(alpha: 0.4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(
                      'Coba Lagi',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: AppColors.eventSurfaceDark,
      padding: const EdgeInsets.only(bottom: 240),
      child: Center(
        child: _isCameraLoading
            ? const CircularProgressIndicator(color: AppColors.cardWhite)
            : const SizedBox.shrink(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;
    final isWide = ResponsiveLayout.isTabletOrDesktop(context);

    final composerContent = Stack(
        children: [
          Positioned.fill(child: _buildStoryBackground()),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.black.withValues(alpha: 0.5),
                    AppColors.transparent,
                    AppColors.transparent,
                    AppColors.black.withValues(alpha: 0.6),
                  ],
                  stops: const [0.0, 0.18, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: mediaQuery.padding.top + 8,
            left: 12,
            right: 12,
            child: Row(
              children: [
                Material(
                  color: AppColors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _onClose,
                    borderRadius: BorderRadius.circular(24),
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColors.cardWhite,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Tambah Story',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Positioned(
            top: mediaQuery.padding.top + 64,
            left: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.cardWhite.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.image_outlined,
                    size: 14,
                    color: AppColors.cardWhite,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Foto · 1/1',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_capturedPhotoPath == null)
            Positioned(
              top: mediaQuery.padding.top + 64,
              right: 24,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: _isFlashOn
                        ? AppColors.rewardAmber.withValues(alpha: 0.85)
                        : AppColors.black.withValues(alpha: 0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _toggleFlash,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isFlashOn
                                ? AppColors.rewardAmber
                                : AppColors.cardWhite.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Icon(
                          _isFlashOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          color: AppColors.cardWhite,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.black.withValues(alpha: 0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _flipCamera,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardWhite.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.flip_camera_ios_rounded,
                          color: AppColors.cardWhite,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        _buildMediaButton(
                          icon: Icons.photo_library_outlined,
                          label: 'Galeri',
                          onTap: _openGalleryPicker,
                        ),
                        const SizedBox(width: 8),
                        _buildMediaButton(
                          icon: _capturedPhotoPath != null
                              ? Icons.refresh_rounded
                              : Icons.camera_alt_outlined,
                          label: _capturedPhotoPath != null
                              ? 'Foto Ulang'
                              : 'Kamera',
                          onTap: _snapPhoto,
                        ),
                      ],
                    ),
                  ),
                  ClippedSheetSurface(
                    color: AppColors.eventSurfaceDark,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      24,
                      20,
                      24,
                      mediaQuery.padding.bottom + 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Caption',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cardWhite,
                              ),
                            ),
                            Text(
                              'Maks. 150 karakter',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.eventCardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.eventCardBorder,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _captionController,
                                  maxLength: 150,
                                  maxLines: 2,
                                  buildCounter: (
                                    context, {
                                    required currentLength,
                                    required isFocused,
                                    maxLength,
                                  }) => null,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.cardWhite,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Tuliskan momen petualanganmu...',
                                    hintStyle: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColors.slateTextLight,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.fromLTRB(
                                      12,
                                      10,
                                      12,
                                      10,
                                    ),
                                  ),
                                ),
                              ),
                              Material(
                                color: AppColors.transparent,
                                child: InkWell(
                                  onTap: _showEmojiPicker,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Icon(
                                      Icons.sentiment_satisfied_rounded,
                                      color: AppColors.cardWhite.withValues(
                                        alpha: 0.8,
                                      ),
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: _showAudiencePicker,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.language_rounded,
                                  size: 18,
                                  color: AppColors.cardWhite,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedAudience,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.cardWhite,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'Tayang 24 jam',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.slateTextLight,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.slateTextLight,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Builder(
                          builder: (context) {
                            final activePath =
                                _capturedPhotoPath ?? _selectedImagePath;
                            final canShare =
                                activePath != null &&
                                activePath.isNotEmpty &&
                                !_isPublishing;
                            return SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: canShare ? _onShareStory : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandBlue,
                                  disabledBackgroundColor: AppColors.brandBlue
                                      .withValues(alpha: 0.35),
                                  foregroundColor: AppColors.cardWhite,
                                  disabledForegroundColor: AppColors.cardWhite
                                      .withValues(alpha: 0.65),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  'Bagikan Story',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: AppColors.brandBlue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Bagikan momen, lengkapi jejak petualanganmu.',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.slateTextLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

    return Scaffold(
      backgroundColor: isWide ? AppColors.black : AppColors.eventSurfaceDark,
      resizeToAvoidBottomInset: false,
      body: isWide
          ? Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 540,
                  maxHeight: mediaQuery.size.height * 0.94,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.eventSurfaceDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.cardWhite.withValues(alpha: 0.14),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: composerContent,
                ),
              ),
            )
          : composerContent,
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cardWhite.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.cardWhite),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
