import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

/// Preset rasio pemotongan gambar untuk [AppImageCropScreen].
enum CropAspectPreset {
  original,
  square,
  portrait,
  classic,
  wide;

  String get label => switch (this) {
    CropAspectPreset.original => 'Asli',
    CropAspectPreset.square => '1:1',
    CropAspectPreset.portrait => '4:5',
    CropAspectPreset.classic => '4:3',
    CropAspectPreset.wide => '16:9',
  };

  double aspectRatioFor(double rotatedImageWidth, double rotatedImageHeight) {
    return switch (this) {
      CropAspectPreset.original =>
        rotatedImageHeight > 0 ? rotatedImageWidth / rotatedImageHeight : 1.0,
      CropAspectPreset.square => 1.0,
      CropAspectPreset.portrait => 4 / 5,
      CropAspectPreset.classic => 4 / 3,
      CropAspectPreset.wide => 16 / 9,
    };
  }
}

/// Fungsi geometri murni untuk kalkulasi area crop, batas geser, dan ukuran ekspor.
class CropViewportMath {
  const CropViewportMath._();

  static Size rotatedSize(Size sourceSize, int quarterTurns) {
    return quarterTurns.isOdd
        ? Size(sourceSize.height, sourceSize.width)
        : sourceSize;
  }

  static Rect computeCropRect(
    Size viewportSize,
    double aspectRatio, {
    double padding = 24,
  }) {
    final safeRatio = aspectRatio <= 0 ? 1.0 : aspectRatio;
    final availW = math.max(1.0, viewportSize.width - padding * 2);
    final availH = math.max(1.0, viewportSize.height - padding * 2);

    late double width;
    late double height;
    if (availW / availH > safeRatio) {
      height = availH;
      width = height * safeRatio;
    } else {
      width = availW;
      height = width / safeRatio;
    }

    final left = (viewportSize.width - width) / 2;
    final top = (viewportSize.height - height) / 2;
    return Rect.fromLTWH(left, top, width, height);
  }

  static double computeBaseScale(Size rotatedImageSize, Rect cropRect) {
    if (rotatedImageSize.width <= 0 || rotatedImageSize.height <= 0) {
      return 1.0;
    }
    return math.max(
      cropRect.width / rotatedImageSize.width,
      cropRect.height / rotatedImageSize.height,
    );
  }

  static Offset clampOffset({
    required Offset offset,
    required Size rotatedImageSize,
    required Rect cropRect,
    required double totalScale,
  }) {
    final scaledW = rotatedImageSize.width * totalScale;
    final scaledH = rotatedImageSize.height * totalScale;
    final maxDx = math.max(0.0, (scaledW - cropRect.width) / 2);
    final maxDy = math.max(0.0, (scaledH - cropRect.height) / 2);
    return Offset(
      offset.dx.clamp(-maxDx, maxDx),
      offset.dy.clamp(-maxDy, maxDy),
    );
  }

  static ({int width, int height, double exportRatio}) computeExportSize({
    required Rect cropRect,
    required double totalScale,
    required int maxOutputDimension,
  }) {
    final safeScale = totalScale <= 0 ? 1.0 : totalScale;
    final srcWidth = cropRect.width / safeScale;
    final srcHeight = cropRect.height / safeScale;
    final longest = math.max(srcWidth, srcHeight);
    final exportRatio =
        maxOutputDimension > 0 && longest > maxOutputDimension
            ? maxOutputDimension / longest
            : 1.0;
    return (
      width: math.max(1, (srcWidth * exportRatio).round()),
      height: math.max(1, (srcHeight * exportRatio).round()),
      exportRatio: exportRatio,
    );
  }
}

/// Layar pemotongan dan penyesuaian gambar pure-Flutter dengan pinch zoom,
/// pan, putar 90°, reset, preset rasio, dan panduan lingkaran untuk avatar.
class AppImageCropScreen extends StatefulWidget {
  final String sourcePath;
  final Uint8List? initialBytes;
  final CropAspectPreset initialPreset;
  final List<CropAspectPreset> availablePresets;
  final bool isCircular;
  final String title;
  final int maxOutputDimension;
  final Future<String> Function(Uint8List pngBytes)? onSaveBytes;

  const AppImageCropScreen({
    super.key,
    required this.sourcePath,
    this.initialBytes,
    this.initialPreset = CropAspectPreset.original,
    this.availablePresets = CropAspectPreset.values,
    this.isCircular = false,
    this.title = 'Potong Foto',
    this.maxOutputDimension = 1280,
    this.onSaveBytes,
  });

  /// Membuka [AppImageCropScreen] fullscreen dan mengembalikan path hasil crop,
  /// atau `null` jika pengguna membatalkan.
  static Future<String?> crop(
    BuildContext context, {
    required String sourcePath,
    CropAspectPreset initialPreset = CropAspectPreset.original,
    List<CropAspectPreset> availablePresets = CropAspectPreset.values,
    bool isCircular = false,
    String title = 'Potong Foto',
    int maxOutputDimension = 1280,
  }) {
    return Navigator.of(context, rootNavigator: true).push<String>(
      MaterialPageRoute<String>(
        fullscreenDialog: true,
        builder: (_) => AppImageCropScreen(
          sourcePath: sourcePath,
          initialPreset: initialPreset,
          availablePresets: availablePresets,
          isCircular: isCircular,
          title: title,
          maxOutputDimension: maxOutputDimension,
        ),
      ),
    );
  }

  @override
  State<AppImageCropScreen> createState() => _AppImageCropScreenState();
}

class _AppImageCropScreenState extends State<AppImageCropScreen> {
  static const Color _editorBg = Color(0xFF0B1120);
  static const Color _panelBg = Color(0xFF111827);
  static const double _minUserScale = 1.0;
  static const double _maxUserScale = 5.0;
  static const int _maxPngBytes = 4 * 1024 * 1024;

  ui.Image? _image;
  bool _isLoading = true;
  bool _isExporting = false;
  String? _loadError;

  late CropAspectPreset _preset;
  int _quarterTurns = 0;
  double _userScale = 1.0;
  Offset _offset = Offset.zero;

  double _startScale = 1.0;
  Offset _startOffset = Offset.zero;
  Offset _startFocalPoint = Offset.zero;
  Size? _lastViewportSize;

  @override
  void initState() {
    super.initState();
    _preset = widget.isCircular ? CropAspectPreset.square : widget.initialPreset;
    _loadImage();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<Uint8List> _readSourceBytes() async {
    if (widget.initialBytes != null) {
      return widget.initialBytes!;
    }
    final path = widget.sourcePath;
    if (!kIsWeb &&
        !path.startsWith('blob:') &&
        !path.startsWith('data:')) {
      return File(path).readAsBytes();
    }
    return XFile(path).readAsBytes();
  }

  Future<void> _loadImage() async {
    ui.Codec? codec;
    try {
      final bytes = await _readSourceBytes();
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _image = frame.image;
        _isLoading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Gagal memuat gambar.';
      });
    } finally {
      codec?.dispose();
    }
  }

  Size _currentRotatedSize(ui.Image image) {
    return CropViewportMath.rotatedSize(
      Size(image.width.toDouble(), image.height.toDouble()),
      _quarterTurns,
    );
  }

  Rect _currentCropRect(Size viewportSize, Size rotatedImageSize) {
    final ratio = widget.isCircular
        ? 1.0
        : _preset.aspectRatioFor(
            rotatedImageSize.width,
            rotatedImageSize.height,
          );
    return CropViewportMath.computeCropRect(viewportSize, ratio);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startScale = _userScale;
    _startOffset = _offset;
    _startFocalPoint = details.localFocalPoint;
  }

  void _onScaleUpdate(
    ScaleUpdateDetails details,
    Size rotatedImageSize,
    Rect cropRect,
  ) {
    final baseScale = CropViewportMath.computeBaseScale(
      rotatedImageSize,
      cropRect,
    );
    final newScale = (_startScale * details.scale).clamp(
      _minUserScale,
      _maxUserScale,
    );
    final scaleDelta = newScale / _startScale;
    final focalFromCenter = _startFocalPoint - cropRect.center;
    final panDelta = details.localFocalPoint - _startFocalPoint;
    final rawOffset =
        focalFromCenter + (_startOffset - focalFromCenter) * scaleDelta + panDelta;

    final clamped = CropViewportMath.clampOffset(
      offset: rawOffset,
      rotatedImageSize: rotatedImageSize,
      cropRect: cropRect,
      totalScale: baseScale * newScale,
    );
    setState(() {
      _userScale = newScale;
      _offset = clamped;
    });
  }

  void _onDoubleTap(Size rotatedImageSize, Rect cropRect) {
    final nextScale = _userScale > 1.2 ? 1.0 : 2.0;
    final baseScale = CropViewportMath.computeBaseScale(
      rotatedImageSize,
      cropRect,
    );
    final nextOffset = nextScale == 1.0
        ? Offset.zero
        : CropViewportMath.clampOffset(
            offset: _offset,
            rotatedImageSize: rotatedImageSize,
            cropRect: cropRect,
            totalScale: baseScale * nextScale,
          );
    setState(() {
      _userScale = nextScale;
      _offset = nextOffset;
    });
  }

  void _rotate90() {
    final image = _image;
    if (image == null || _isExporting) return;
    final nextTurns = (_quarterTurns + 1) % 4;
    var nextOffset = Offset(-_offset.dy, _offset.dx);
    if (_lastViewportSize != null) {
      final rotSize = CropViewportMath.rotatedSize(
        Size(image.width.toDouble(), image.height.toDouble()),
        nextTurns,
      );
      final ratio = widget.isCircular
          ? 1.0
          : _preset.aspectRatioFor(rotSize.width, rotSize.height);
      final cropRect = CropViewportMath.computeCropRect(_lastViewportSize!, ratio);
      final baseScale = CropViewportMath.computeBaseScale(rotSize, cropRect);
      nextOffset = CropViewportMath.clampOffset(
        offset: nextOffset,
        rotatedImageSize: rotSize,
        cropRect: cropRect,
        totalScale: baseScale * _userScale,
      );
    }
    setState(() {
      _quarterTurns = nextTurns;
      _offset = nextOffset;
    });
  }

  void _resetAdjustments() {
    if (_isExporting) return;
    setState(() {
      _quarterTurns = 0;
      _userScale = 1.0;
      _offset = Offset.zero;
      _preset = widget.isCircular ? CropAspectPreset.square : widget.initialPreset;
    });
  }

  void _selectPreset(CropAspectPreset preset) {
    if (widget.isCircular || _isExporting) return;
    final image = _image;
    var nextOffset = _offset;
    if (image != null && _lastViewportSize != null) {
      final rotSize = _currentRotatedSize(image);
      final ratio = preset.aspectRatioFor(rotSize.width, rotSize.height);
      final cropRect = CropViewportMath.computeCropRect(_lastViewportSize!, ratio);
      final baseScale = CropViewportMath.computeBaseScale(rotSize, cropRect);
      nextOffset = CropViewportMath.clampOffset(
        offset: _offset,
        rotatedImageSize: rotSize,
        cropRect: cropRect,
        totalScale: baseScale * _userScale,
      );
    }
    setState(() {
      _preset = preset;
      _offset = nextOffset;
    });
  }

  Future<Uint8List?> _renderPng(
    ui.Image image,
    int outW,
    int outH,
    Rect cropRect,
    double totalScale,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
    );
    final screenToOut = outW / cropRect.width;

    canvas.translate(
      outW / 2 + _offset.dx * screenToOut,
      outH / 2 + _offset.dy * screenToOut,
    );
    canvas.scale(totalScale * screenToOut);
    canvas.rotate(_quarterTurns * math.pi / 2);
    canvas.drawImage(
      image,
      Offset(-image.width / 2, -image.height / 2),
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();
    ui.Image? rendered;
    try {
      rendered = await picture.toImage(outW, outH);
      final byteData = await rendered.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      rendered?.dispose();
      picture.dispose();
    }
  }

  Future<String> _persistPng(Uint8List pngBytes) async {
    if (widget.onSaveBytes != null) {
      return widget.onSaveBytes!(pngBytes);
    }
    if (kIsWeb) {
      return 'data:image/png;base64,${base64Encode(pngBytes)}';
    }
    final filename =
        'viaja_crop_${DateTime.now().microsecondsSinceEpoch}.png';
    final file = File('${Directory.systemTemp.path}/$filename');
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  }

  Future<void> _exportCroppedImage() async {
    final image = _image;
    final viewportSize = _lastViewportSize;
    if (image == null || viewportSize == null || _isExporting) return;

    setState(() => _isExporting = true);
    try {
      final rotatedImageSize = _currentRotatedSize(image);
      final cropRect = _currentCropRect(viewportSize, rotatedImageSize);
      final baseScale = CropViewportMath.computeBaseScale(
        rotatedImageSize,
        cropRect,
      );
      final totalScale = baseScale * _userScale;

      final initialSize = CropViewportMath.computeExportSize(
        cropRect: cropRect,
        totalScale: totalScale,
        maxOutputDimension: widget.maxOutputDimension,
      );

      var outW = initialSize.width;
      var outH = initialSize.height;
      Uint8List? pngBytes = await _renderPng(
        image,
        outW,
        outH,
        cropRect,
        totalScale,
      );

      // Pastikan ukuran file tetap di bawah batas 5 MB server.
      for (var attempt = 0;
          attempt < 4 && pngBytes != null && pngBytes.lengthInBytes > _maxPngBytes;
          attempt++) {
        outW = math.max(1, (outW * 0.75).round());
        outH = math.max(1, (outH * 0.75).round());
        pngBytes = await _renderPng(
          image,
          outW,
          outH,
          cropRect,
          totalScale,
        );
      }

      if (pngBytes == null) {
        if (mounted) {
          setState(() => _isExporting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal memproses hasil potongan foto.')),
          );
        }
        return;
      }

      final savedPath = await _persistPng(pngBytes);
      if (mounted) {
        Navigator.of(context).pop(savedPath);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isExporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan foto yang dipotong.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final showPresets =
        !widget.isCircular && widget.availablePresets.length > 1;

    return Scaffold(
      backgroundColor: _editorBg,
      appBar: AppBar(
        backgroundColor: _editorBg,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          key: const ValueKey('crop-cancel-button'),
          tooltip: 'Batal',
          onPressed: _isExporting ? null : () => Navigator.of(context).pop(null),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: FilledButton(
                key: const ValueKey('crop-confirm-button'),
                onPressed: _image == null || _isLoading || _isExporting
                    ? null
                    : _exportCroppedImage,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor:
                      AppColors.brandBlue.withValues(alpha: 0.4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: _isExporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text(
                        'Gunakan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildCanvasArea(),
          ),
          if (_image != null && _loadError == null)
            _buildControlsPanel(showPresets: showPresets),
        ],
      ),
    );
  }

  Widget _buildCanvasArea() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandBlueLight),
      );
    }

    final image = _image;
    if (_loadError != null || image == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 48,
                color: AppColors.slateTextLight,
              ),
              const SizedBox(height: 12),
              Text(
                _loadError ?? 'Gagal memuat gambar.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(null),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.slateTextMuted),
                ),
                child: const Text(
                  'Kembali',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportSize = constraints.biggest;
        _lastViewportSize = viewportSize;
        final rotatedImageSize = _currentRotatedSize(image);
        final cropRect = _currentCropRect(viewportSize, rotatedImageSize);
        final baseScale = CropViewportMath.computeBaseScale(
          rotatedImageSize,
          cropRect,
        );
        final totalScale = baseScale * _userScale;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onScaleStart,
          onScaleUpdate: (details) =>
              _onScaleUpdate(details, rotatedImageSize, cropRect),
          onDoubleTap: () => _onDoubleTap(rotatedImageSize, cropRect),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
                child: CustomPaint(
                  painter: _CropImagePainter(
                    image: image,
                    cropRect: cropRect,
                    offset: _offset,
                    totalScale: totalScale,
                    quarterTurns: _quarterTurns,
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: _CropOverlayPainter(
                    cropRect: cropRect,
                    isCircular: widget.isCircular,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Geser & cubit untuk mengatur',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                      Container(
                        key: const ValueKey('crop-zoom-badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_userScale.toStringAsFixed(1)}x',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlueLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlsPanel({required bool showPresets}) {
    return Container(
      width: double.infinity,
      color: _panelBg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showPresets) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final preset in widget.availablePresets) ...[
                        _PresetChip(
                          key: ValueKey('crop-preset-${preset.name}'),
                          label: preset.label,
                          selected: _preset == preset,
                          onTap: () => _selectPreset(preset),
                        ),
                        if (preset != widget.availablePresets.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ToolButton(
                    key: const ValueKey('crop-rotate-button'),
                    icon: Icons.rotate_right_rounded,
                    label: 'Putar 90°',
                    onTap: _isExporting ? null : _rotate90,
                  ),
                  const SizedBox(width: 12),
                  _ToolButton(
                    key: const ValueKey('crop-reset-button'),
                    icon: Icons.refresh_rounded,
                    label: 'Reset',
                    onTap: _isExporting ? null : _resetAdjustments,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.brandBlue
          : AppColors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.brandBlueLight
                  : AppColors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropImagePainter extends CustomPainter {
  final ui.Image image;
  final Rect cropRect;
  final Offset offset;
  final double totalScale;
  final int quarterTurns;

  _CropImagePainter({
    required this.image,
    required this.cropRect,
    required this.offset,
    required this.totalScale,
    required this.quarterTurns,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(cropRect.center.dx + offset.dx, cropRect.center.dy + offset.dy);
    canvas.scale(totalScale);
    canvas.rotate(quarterTurns * math.pi / 2);
    canvas.drawImage(
      image,
      Offset(-image.width / 2, -image.height / 2),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CropImagePainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.cropRect != cropRect ||
        oldDelegate.offset != offset ||
        oldDelegate.totalScale != totalScale ||
        oldDelegate.quarterTurns != quarterTurns;
  }
}

class _CropOverlayPainter extends CustomPainter {
  final Rect cropRect;
  final bool isCircular;

  _CropOverlayPainter({
    required this.cropRect,
    required this.isCircular,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scrimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (isCircular) {
      scrimPath.addOval(cropRect);
    } else {
      scrimPath.addRect(cropRect);
    }
    canvas.drawPath(
      scrimPath,
      Paint()..color = const Color(0xA3000000),
    );

    if (isCircular) {
      canvas.drawOval(
        cropRect,
        Paint()
          ..color = AppColors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      // Lingkaran panduan tipis di bagian dalam untuk bantu centering wajah.
      canvas.drawOval(
        cropRect.deflate(10),
        Paint()
          ..color = AppColors.white.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      return;
    }

    canvas.drawRect(
      cropRect,
      Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final gridPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.32)
      ..strokeWidth = 1.0;

    for (var i = 1; i <= 2; i++) {
      final dx = cropRect.left + cropRect.width * i / 3;
      canvas.drawLine(
        Offset(dx, cropRect.top),
        Offset(dx, cropRect.bottom),
        gridPaint,
      );
      final dy = cropRect.top + cropRect.height * i / 3;
      canvas.drawLine(
        Offset(cropRect.left, dy),
        Offset(cropRect.right, dy),
        gridPaint,
      );
    }

    final cornerPaint = Paint()
      ..color = AppColors.white
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    const len = 20.0;
    // Top-left
    canvas.drawLine(
      cropRect.topLeft,
      cropRect.topLeft + const Offset(len, 0),
      cornerPaint,
    );
    canvas.drawLine(
      cropRect.topLeft,
      cropRect.topLeft + const Offset(0, len),
      cornerPaint,
    );
    // Top-right
    canvas.drawLine(
      cropRect.topRight,
      cropRect.topRight + const Offset(-len, 0),
      cornerPaint,
    );
    canvas.drawLine(
      cropRect.topRight,
      cropRect.topRight + const Offset(0, len),
      cornerPaint,
    );
    // Bottom-left
    canvas.drawLine(
      cropRect.bottomLeft,
      cropRect.bottomLeft + const Offset(len, 0),
      cornerPaint,
    );
    canvas.drawLine(
      cropRect.bottomLeft,
      cropRect.bottomLeft + const Offset(0, -len),
      cornerPaint,
    );
    // Bottom-right
    canvas.drawLine(
      cropRect.bottomRight,
      cropRect.bottomRight + const Offset(-len, 0),
      cornerPaint,
    );
    canvas.drawLine(
      cropRect.bottomRight,
      cropRect.bottomRight + const Offset(0, -len),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect ||
        oldDelegate.isCircular != isCircular;
  }
}
