import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class FeedCameraCaptureResult {
  final String mediaPath;
  final bool isVideo;
  final int durationSeconds;

  const FeedCameraCaptureResult({
    required this.mediaPath,
    required this.isVideo,
    this.durationSeconds = 15,
  });
}

class FeedCameraViewfinderSheet extends StatefulWidget {
  const FeedCameraViewfinderSheet({super.key});

  static Future<FeedCameraCaptureResult?> show(BuildContext context) {
    return Navigator.push<FeedCameraCaptureResult>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const FeedCameraViewfinderSheet(),
      ),
    );
  }

  @override
  State<FeedCameraViewfinderSheet> createState() =>
      _FeedCameraViewfinderSheetState();
}

class _FeedCameraViewfinderSheetState extends State<FeedCameraViewfinderSheet>
    with SingleTickerProviderStateMixin {
  bool _isVideoMode = false;
  bool _isRecording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  bool _showGrid = false;
  int _flashMode = 0;
  bool _isFrontCamera = false;
  bool _showShutterFlash = false;
  late AnimationController _pulseController;

  static const List<String> _cameraScenes = [
    'assets/images/feeds/story_background.png',
    'assets/images/feeds/feed_danau_toba.png',
    'assets/images/destination_borobudur.png',
    'assets/images/destination_kawah_ijen.png',
    'assets/images/feeds/destination_pantai_pink.png',
  ];
  int _currentSceneIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleFlash() {
    HapticFeedback.selectionClick();
    setState(() {
      _flashMode = (_flashMode + 1) % 3;
    });
  }

  void _toggleGrid() {
    HapticFeedback.selectionClick();
    setState(() => _showGrid = !_showGrid);
  }

  void _flipCamera() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isFrontCamera = !_isFrontCamera;
      _currentSceneIndex = (_currentSceneIndex + 1) % _cameraScenes.length;
    });
  }

  void _takePhoto() {
    HapticFeedback.heavyImpact();
    setState(() => _showShutterFlash = true);
    Future.delayed(const Duration(milliseconds: 140), () {
      if (!mounted) return;
      setState(() => _showShutterFlash = false);
      Navigator.of(context).pop(
        FeedCameraCaptureResult(
          mediaPath: _cameraScenes[_currentSceneIndex],
          isVideo: false,
        ),
      );
    });
  }

  void _startRecording() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isRecording = true;
      _recordSeconds = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _recordSeconds++;
      });
      if (_recordSeconds >= 15) {
        _stopRecording();
      }
    });
  }

  void _stopRecording() {
    _recordTimer?.cancel();
    _recordTimer = null;
    HapticFeedback.mediumImpact();
    final duration = _recordSeconds == 0 ? 5 : _recordSeconds;
    Navigator.of(context).pop(
      FeedCameraCaptureResult(
        mediaPath: _cameraScenes[_currentSceneIndex],
        isVideo: true,
        durationSeconds: duration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentScene = _cameraScenes[_currentSceneIndex];

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Transform.flip(
            flipX: _isFrontCamera,
            child: Image.asset(
              currentScene,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
          if (_showGrid) _buildGridOverlay(),
          if (_showShutterFlash)
            const ColoredBox(
              color: AppColors.cardWhite,
            ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                if (_isRecording) _buildRecordingIndicator(),
                const Spacer(),
                _buildModeSelector(),
                const SizedBox(height: 16),
                _buildBottomControls(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (_isRecording) {
                _recordTimer?.cancel();
              }
              Navigator.of(context).maybePop();
            },
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.cardWhite,
              size: 28,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: _toggleFlash,
                icon: Icon(
                  _flashMode == 0
                      ? Icons.flash_off_rounded
                      : _flashMode == 1
                          ? Icons.flash_on_rounded
                          : Icons.flash_auto_rounded,
                  color: _flashMode == 0
                      ? AppColors.cardWhite.withValues(alpha: 0.7)
                      : AppColors.rewardAmber,
                  size: 24,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: _toggleGrid,
                icon: Icon(
                  _showGrid ? Icons.grid_on_rounded : Icons.grid_off_rounded,
                  color: _showGrid
                      ? AppColors.brandBlue
                      : AppColors.cardWhite.withValues(alpha: 0.7),
                  size: 24,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: _flipCamera,
                icon: const Icon(
                  Icons.flip_camera_ios_rounded,
                  color: AppColors.cardWhite,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingIndicator() {
    final minutes = (_recordSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_recordSeconds % 60).toString().padLeft(2, '0');

    return FadeTransition(
      opacity: _pulseController,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.badgeRed,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'REC $minutes:$seconds / 00:15',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridOverlay() {
    return IgnorePointer(
      child: CustomPaint(
        painter: _CameraGridPainter(),
      ),
    );
  }

  Widget _buildModeSelector() {
    if (_isRecording) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeTab(
            label: 'FOTO',
            isSelected: !_isVideoMode,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isVideoMode = false);
            },
          ),
          const SizedBox(width: 4),
          _buildModeTab(
            label: 'VIDEO',
            isSelected: _isVideoMode,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isVideoMode = true);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandBlue : AppColors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.cardWhite
                : AppColors.cardWhite.withValues(alpha: 0.7),
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _isRecording
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _currentSceneIndex =
                          (_currentSceneIndex + 1) % _cameraScenes.length;
                    });
                  },
            icon: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardWhite, width: 2),
                image: DecorationImage(
                  image: AssetImage(
                    _cameraScenes[
                        (_currentSceneIndex + 1) % _cameraScenes.length],
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (_isVideoMode) {
                if (_isRecording) {
                  _stopRecording();
                } else {
                  _startRecording();
                }
              } else {
                _takePhoto();
              }
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isVideoMode ? AppColors.badgeRed : AppColors.cardWhite,
                  width: 4,
                ),
              ),
              padding: const EdgeInsets.all(5),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: _isVideoMode ? AppColors.badgeRed : AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(
                    _isRecording ? 12 : 40,
                  ),
                ),
                child: _isRecording
                    ? const Center(
                        child: Icon(
                          Icons.stop_rounded,
                          color: AppColors.cardWhite,
                          size: 32,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          IconButton(
            onPressed: _isRecording ? null : _flipCamera,
            icon: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.black.withValues(alpha: 0.4),
              ),
              child: const Icon(
                Icons.cameraswitch_rounded,
                color: AppColors.cardWhite,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cardWhite.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;

    final thirdW = size.width / 3.0;
    final thirdH = size.height / 3.0;

    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), paint);
    canvas.drawLine(Offset(thirdW * 2, 0), Offset(thirdW * 2, size.height), paint);

    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), paint);
    canvas.drawLine(Offset(0, thirdH * 2), Offset(size.width, thirdH * 2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
