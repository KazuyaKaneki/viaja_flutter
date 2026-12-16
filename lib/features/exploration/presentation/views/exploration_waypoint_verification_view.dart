import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/models/waypoint_photo_result.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_photo_picker_provider.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

/// Verifies the current waypoint. Photo waypoints: the explorer takes a
/// photo of the object and the server's AI checks it; only an approved
/// photo opens the next waypoint. Other waypoints: the plaque code, or a
/// plain check-in when the waypoint has no code.
class ExplorationWaypointVerificationView extends ConsumerStatefulWidget {
  final ExplorationWaypointTask waypoint;

  const ExplorationWaypointVerificationView({
    super.key,
    required this.waypoint,
  });

  @override
  ConsumerState<ExplorationWaypointVerificationView> createState() =>
      _ExplorationWaypointVerificationViewState();
}

class _ExplorationWaypointVerificationViewState
    extends ConsumerState<ExplorationWaypointVerificationView> {
  PickedWaypointPhoto? _photo;
  bool _isChecking = false;
  WaypointPhotoResult? _result;
  bool _codeUnlocked = false;
  String? _checkInError;
  String? _cameraPermissionError;

  ExplorationWaypointTask get _waypoint => widget.waypoint;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !ExplorationDebugConfig.isAvailable) return;
      final debugState = ref.read(explorationDebugProvider);
      if (debugState.isEnabled && debugState.autoSkipVerification) {
        if (_waypoint.isPhotoCheck) {
          _debugSkipPhoto();
        } else {
          _debugSkipCode();
        }
      }
    });
  }

  void _debugSkipPhoto() {
    if (!ExplorationDebugConfig.isAvailable || _isChecking) return;
    final result = ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .debugSkipCurrentPhotoWaypoint();
    setState(() {
      _result = result;
    });
  }

  void _debugSkipCode() {
    if (!ExplorationDebugConfig.isAvailable) return;
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .debugSkipCurrentWaypoint();
    if (mounted) AppNav.pop(context);
  }

  Future<void> _takePhoto() async {
    if (_cameraPermissionError != null) {
      setState(() => _cameraPermissionError = null);
    }
    try {
      final picked = await ref.read(waypointPhotoPickerProvider)();
      if (!mounted || picked == null) return;
      setState(() {
        _photo = picked;
        _result = null;
        _cameraPermissionError = null;
      });
    } on CameraPermissionDeniedException catch (e) {
      if (!mounted) return;
      setState(() => _cameraPermissionError = e.message);
    } on PlatformException catch (e) {
      if (!mounted) return;
      final code = e.code.toLowerCase();
      final msg = (e.message ?? '').toLowerCase();
      final denied =
          code.contains('denied') ||
          code.contains('permission') ||
          msg.contains('denied') ||
          msg.contains('permission');
      setState(
        () => _cameraPermissionError = denied
            ? const CameraPermissionDeniedException().message
            : 'Kamera tidak dapat dibuka. Pastikan izin kamera aktif di Pengaturan.',
      );
    }
  }

  Future<void> _sendPhoto() async {
    final photo = _photo;
    if (photo == null || _isChecking) return;
    setState(() => _isChecking = true);
    final result = await ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .verifyCurrentWaypointPhoto(
          photoBytes: photo.bytes,
          fileName: photo.fileName,
        );
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _result = result;
      if (result.canUseCode) _codeUnlocked = true;
    });
  }

  Future<void> _checkInHere() async {
    setState(() => _checkInError = null);
    final error = await ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .verifyCurrentWaypointOnServer('CHECKIN');
    if (!mounted) return;
    if (error != null) {
      setState(() => _checkInError = error);
      return;
    }
    AppNav.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pageBg,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: ResponsiveCenter(
                maxWidth: 640,
                child: _waypoint.isPhotoCheck
                    ? _buildPhotoFlow()
                    : _buildCodeFlow(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.brandBlue,
      child: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('verification-back-button'),
                  tooltip: 'Kembali',
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.cardWhite,
                    size: 20,
                  ),
                  onPressed: () => AppNav.pop(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _waypoint.isPhotoCheck
                            ? 'Verifikasi Foto'
                            : 'Verifikasi Waypoint',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      Text(
                        'WP #${_waypoint.number} · ${_waypoint.title}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.brandBluePastel,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Photo waypoints
  // ---------------------------------------------------------------------------

  Widget _buildPhotoFlow() {
    final result = _result;
    final debugEnabled =
        ExplorationDebugConfig.isAvailable &&
        ref.watch(explorationDebugProvider.select((s) => s.isEnabled));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSubjectCard(),
        const SizedBox(height: 16),
        _buildPhotoFrame(),
        const SizedBox(height: 16),
        if (_cameraPermissionError != null) ...[
          _buildCameraPermissionBanner(_cameraPermissionError!),
          const SizedBox(height: 12),
        ],
        if (_isChecking)
          _buildCheckingCard()
        else if (result != null)
          _buildResultCard(result)
        else
          _buildPhotoActions(),
        if (_codeUnlocked && result?.isApproved != true) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('photo-code-fallback-button'),
            onPressed: _showManualCodeDialog,
            icon: const Icon(Icons.pin_outlined, size: 18),
            label: const Text('Pakai Kode Plakat'),
          ),
        ],
        if (debugEnabled && result?.isApproved != true && !_isChecking) ...[
          const SizedBox(height: 12),
          _buildDebugSkipCard(
            buttonKey: const ValueKey('debug-skip-photo-button'),
            label: 'Skip Scan Foto AI (Debug)',
            subtitle: 'Lewati verifikasi AI/kamera dan langsung loloskan waypoint ini.',
            onPressed: _debugSkipPhoto,
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Foto dikirim ke layanan AI Google (Gemini) untuk diperiksa dan '
          'disimpan di server Viaja.',
          key: const ValueKey('photo-privacy-note'),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: context.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectCard() {
    final references = _waypoint.photoReferenceUrls;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 20,
                color: context.brandColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Foto objek ini',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _waypoint.photoSubject.isEmpty
                ? _waypoint.title
                : _waypoint.photoSubject,
            key: const ValueKey('photo-subject-text'),
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.isDarkMode
                  ? context.brandColor
                  : AppColors.brandBlueDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pastikan objek terlihat utuh, tidak gelap, dan menjadi fokus foto.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          if (references.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Contoh dari kontributor',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: references.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AppPathImage(
                    path: resolveServerUrl(
                      references[index],
                      ApiConstants.baseUrl,
                    ),
                    width: 96,
                    height: 72,
                    fallback: Container(
                      width: 96,
                      height: 72,
                      color: context.subtleBg,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: context.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoFrame() {
    final photo = _photo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photo == null)
              Container(
                color: context.subtleBg,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 40,
                      color: context.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada foto',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              Image.memory(
                Uint8List.fromList(photo.bytes),
                key: const ValueKey('photo-preview'),
                fit: BoxFit.cover,
              ),
            if (_isChecking)
              Container(
                color: AppColors.black.withValues(alpha: 0.35),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.cardWhite),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoActions() {
    final hasPhoto = _photo != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPhoto)
          _PrimaryButton(
            key: const ValueKey('photo-send-button'),
            icon: Icons.auto_awesome_rounded,
            label: 'Kirim untuk Diperiksa',
            onPressed: _sendPhoto,
          ),
        if (hasPhoto) const SizedBox(height: 8),
        hasPhoto
            ? OutlinedButton.icon(
                key: const ValueKey('photo-take-button'),
                onPressed: _takePhoto,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Foto Ulang'),
              )
            : _PrimaryButton(
                key: const ValueKey('photo-take-button'),
                icon: Icons.photo_camera_rounded,
                label: 'Ambil Foto',
                onPressed: _takePhoto,
              ),
      ],
    );
  }

  Widget _buildCameraPermissionBanner(String message) {
    return _Card(
      key: const ValueKey('camera-permission-error'),
      color: context.isDarkMode
          ? AppColors.rewardAmber.withValues(alpha: 0.14)
          : AppColors.rewardAmberPastel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.no_photography_outlined,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('camera-open-settings-button'),
            onPressed: () => ref.read(waypointAppSettingsOpenerProvider)(),
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckingCard() {
    return _Card(
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'AI sedang memeriksa foto...',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.isDarkMode
                    ? context.brandColor
                    : AppColors.brandBlueDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(WaypointPhotoResult result) {
    if (result.isApproved) {
      final confidence = result.confidence;
      return _Card(
        key: const ValueKey('photo-result-approved'),
        color: context.isDarkMode
            ? AppColors.successGreen.withValues(alpha: 0.14)
            : AppColors.successGreenPastel,
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 44,
              color: AppColors.successGreen,
            ),
            const SizedBox(height: 8),
            Text(
              'Foto Cocok!',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              result.message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: context.isDarkMode
                    ? const Color(0xFF4ADE80)
                    : AppColors.successGreenText,
              ),
            ),
            if (confidence != null) ...[
              const SizedBox(height: 4),
              Text(
                'Keyakinan AI ${(confidence * 100).round()}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.isDarkMode
                      ? const Color(0xFF4ADE80)
                      : AppColors.successGreenDark,
                ),
              ),
            ],
            const SizedBox(height: 14),
            _PrimaryButton(
              key: const ValueKey('photo-continue-button'),
              icon: Icons.arrow_forward_rounded,
              label: _waypoint.isLastWaypoint
                  ? 'Selesaikan Misi'
                  : 'Lanjut ke Waypoint Berikutnya',
              onPressed: () => AppNav.pop(context),
            ),
          ],
        ),
      );
    }

    final isRejected = result.status == WaypointPhotoStatus.rejected;
    final attemptsLeft = result.attemptsLeft;
    return _Card(
      key: ValueKey('photo-result-${result.status.name}'),
      color: context.isDarkMode
          ? AppColors.rewardAmber.withValues(alpha: 0.14)
          : AppColors.rewardAmberPastel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                isRejected
                    ? Icons.image_search_rounded
                    : Icons.cloud_off_rounded,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isRejected
                      ? 'Foto belum cocok'
                      : result.status == WaypointPhotoStatus.unavailable
                      ? 'Pemeriksaan AI tidak tersedia'
                      : 'Foto belum bisa diperiksa',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.message,
            key: const ValueKey('photo-result-reason'),
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.isDarkMode
                  ? AppColors.rewardAmber
                  : AppColors.rewardAmberText,
            ),
          ),
          if (attemptsLeft != null) ...[
            const SizedBox(height: 4),
            Text(
              'Sisa percobaan jam ini: $attemptsLeft',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
          ],
          if (attemptsLeft != 0) ...[
            const SizedBox(height: 12),
            _PrimaryButton(
              key: const ValueKey('photo-retake-button'),
              icon: Icons.photo_camera_rounded,
              label: 'Foto Ulang',
              onPressed: _takePhoto,
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Code and GPS waypoints
  // ---------------------------------------------------------------------------

  Widget _buildCodeFlow() {
    final isVerifying = ref.watch(
      explorationActiveMissionViewModelProvider.select((s) => s.isVerifying),
    );
    final debugEnabled =
        ExplorationDebugConfig.isAvailable &&
        ref.watch(explorationDebugProvider.select((s) => s.isEnabled));
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                _waypoint.isGpsOnly
                    ? Icons.my_location_rounded
                    : Icons.pin_outlined,
                color: context.brandColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _waypoint.isGpsOnly
                      ? 'Check-in di lokasi'
                      : _waypoint.targetTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _waypoint.isGpsOnly
                ? 'Waypoint ini cukup dengan berada di dalam radius '
                      '${_waypoint.scanRadiusMeters} m.'
                : _waypoint.targetSubtitle,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: context.textMuted,
            ),
          ),
          if (_checkInError != null) ...[
            const SizedBox(height: 8),
            Text(
              _checkInError!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.badgeRed,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _waypoint.isGpsOnly
              ? _PrimaryButton(
                  key: const ValueKey('gps-checkin-button'),
                  icon: Icons.check_rounded,
                  label: isVerifying
                      ? 'Memeriksa lokasi...'
                      : 'Check-in di Sini',
                  onPressed: isVerifying ? null : _checkInHere,
                )
              : _PrimaryButton(
                  key: const ValueKey('plaque-code-open-button'),
                  icon: Icons.pin_outlined,
                  label: 'Masukkan Kode Plakat',
                  onPressed: _showManualCodeDialog,
                ),
          if (debugEnabled) ...[
            const SizedBox(height: 12),
            _buildDebugSkipCard(
              buttonKey: const ValueKey('debug-skip-code-button'),
              label: 'Skip Verifikasi Waypoint (Debug)',
              subtitle:
                  'Lewati input kode/GPS dan langsung selesaikan waypoint ini.',
              onPressed: _debugSkipCode,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDebugSkipCard({
    required Key buttonKey,
    required String label,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.rewardAmber.withValues(alpha: 0.14)
            : AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.isDarkMode
              ? AppColors.rewardAmber.withValues(alpha: 0.35)
              : AppColors.rewardAmberBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.bug_report_rounded,
                size: 16,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Mode Debug Aktif',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: context.isDarkMode
                  ? AppColors.rewardAmber
                  : AppColors.rewardAmberText,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: buttonKey,
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: context.textPrimary,
              backgroundColor: context.cardBg,
              side: BorderSide(
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
            ),
            icon: const Icon(Icons.fast_forward_rounded, size: 18),
            label: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showManualCodeDialog() async {
    final isServerBacked = ref
        .read(explorationActiveMissionViewModelProvider)
        .isServerBacked;

    final verified = await showViajaDialog<bool>(
      context: context,
      barrierColor: AppColors.black.withValues(alpha: 0.6),
      builder: (dialogContext) {
        return _ManualCodeDialog(
          waypointNumber: _waypoint.number,
          isServerBacked: isServerBacked,
          onVerify: (code) => ref
              .read(explorationActiveMissionViewModelProvider.notifier)
              .verifyCurrentWaypointOnServer(code),
        );
      },
    );

    if (verified == true && mounted) {
      AppNav.pop(context);
    }
  }
}

/// Plaque-code entry dialog. It owns its text controller so the controller is
/// disposed together with the dialog, even if the user dismisses it while a
/// verification request is still running.
class _ManualCodeDialog extends StatefulWidget {
  const _ManualCodeDialog({
    required this.waypointNumber,
    required this.isServerBacked,
    required this.onVerify,
  });

  final int waypointNumber;
  final bool isServerBacked;
  final Future<String?> Function(String code) onVerify;

  @override
  State<_ManualCodeDialog> createState() => _ManualCodeDialogState();
}

class _ManualCodeDialogState extends State<_ManualCodeDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorMessage;
  bool _isVerifying = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_isVerifying) return;
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = 'Kode plakat tidak boleh kosong');
      return;
    }
    if (text.length < 4) {
      setState(() => _errorMessage = 'Format kode minimal 4 karakter');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    final error = await widget.onVerify(text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isVerifying = false;
        _errorMessage = error;
      });
      return;
    }
    AppNav.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Masukkan Kode Plakat',
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: context.textPrimary,
        ),
      ),
      content: ConstrainedBox(
        constraints: ResponsiveLayout.dialogConstraints(context, maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Masukkan kode unik yang tertera pada plakat fisik '
                'Waypoint #${widget.waypointNumber}.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('plaque-code-input-field'),
                controller: _controller,
                enabled: !_isVerifying,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: widget.isServerBacked
                      ? 'Kode pada plakat'
                      : 'WP-0${widget.waypointNumber}',
                  errorText: _errorMessage,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isVerifying ? null : () => AppNav.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          key: const ValueKey('plaque-code-verify-button'),
          onPressed: _isVerifying ? null : _verify,
          child: const Text('Verifikasi'),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final Color? color;

  const _Card({
    super.key,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _PrimaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandBlue,
        foregroundColor: AppColors.cardWhite,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
