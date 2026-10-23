import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

enum VerificationViewState { analyzing, matched, mismatched }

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
  VerificationViewState _state = VerificationViewState.analyzing;
  Timer? _autoTransitionTimer;

  @override
  void initState() {
    super.initState();
    _autoTransitionTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted && _state == VerificationViewState.analyzing) {
        setState(() {
          _state = VerificationViewState.matched;
        });
      }
    });
  }

  @override
  void dispose() {
    _autoTransitionTimer?.cancel();
    super.dispose();
  }

  void _accelerateToMatched() {
    _autoTransitionTimer?.cancel();
    if (_state != VerificationViewState.matched) {
      setState(() {
        _state = VerificationViewState.matched;
      });
    }
  }

  void _toggleVisionMode() {
    _autoTransitionTimer?.cancel();
    setState(() {
      if (_state == VerificationViewState.matched) {
        _state = VerificationViewState.mismatched;
      } else {
        _state = VerificationViewState.matched;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  _buildPhotoFrame(),
                  const SizedBox(height: 16),
                  _buildStatusCard(),
                ],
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('verification-back-button'),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.cardWhite,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Verifikasi Foto',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      'WP #${widget.waypoint.number} · ${widget.waypoint.title}',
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
    );
  }

  Widget _buildPhotoFrame() {
    final bracketColor = _state == VerificationViewState.mismatched
        ? AppColors.badgeRed
        : AppColors.infoCyan;

    return GestureDetector(
      onTap: _accelerateToMatched,
      child: SizedBox(
        width: double.infinity,
        height: 220,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/destination_borobudur.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.eventSurfaceDark,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_rounded,
                        size: 48,
                        color: AppColors.slateTextLight,
                      ),
                    );
                  },
                ),
                _buildCornerBracket(
                  top: 16,
                  left: 16,
                  isTop: true,
                  isLeft: true,
                  color: bracketColor,
                ),
                _buildCornerBracket(
                  top: 16,
                  right: 16,
                  isTop: true,
                  isLeft: false,
                  color: bracketColor,
                ),
                _buildCornerBracket(
                  bottom: 16,
                  left: 16,
                  isTop: false,
                  isLeft: true,
                  color: bracketColor,
                ),
                _buildCornerBracket(
                  bottom: 16,
                  right: 16,
                  isTop: false,
                  isLeft: false,
                  color: bracketColor,
                ),
                Positioned(top: 14, left: 14, child: _buildTopStatusPill()),
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: GestureDetector(
                    key: const ValueKey('ai-vision-badge-trigger'),
                    onTap: _toggleVisionMode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.photoOverlayDark,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.infoCyan, width: 1),
                      ),
                      child: Text(
                        '✦ AI Vision · Borobudur',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCornerBracket({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
    required Color color,
  }) {
    const length = 24.0;
    const thickness = 3.0;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: SizedBox(
        width: length,
        height: length,
        child: Stack(
          children: [
            Positioned(
              top: isTop ? 0 : null,
              bottom: isTop ? null : 0,
              left: 0,
              right: 0,
              height: thickness,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(thickness),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: isLeft ? 0 : null,
              right: isLeft ? null : 0,
              width: thickness,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(thickness),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopStatusPill() {
    switch (_state) {
      case VerificationViewState.analyzing:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.photoOverlayDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.cardWhite,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Menganalisis',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ],
          ),
        );
      case VerificationViewState.matched:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.successGreenPastel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.successGreen, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: AppColors.successGreen,
              ),
              const SizedBox(width: 5),
              Text(
                '✓ Akurasi 98,4%',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.successGreenText,
                ),
              ),
            ],
          ),
        );
      case VerificationViewState.mismatched:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.errorRedPastel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.badgeRed, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cancel_rounded,
                size: 14,
                color: AppColors.badgeRed,
              ),
              const SizedBox(width: 5),
              Text(
                '✕ Tidak cocok',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.badgeRed,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: _buildStatusCardContent(),
    );
  }

  Widget _buildStatusCardContent() {
    switch (_state) {
      case VerificationViewState.analyzing:
        return _buildAnalyzingContent();
      case VerificationViewState.matched:
        return _buildMatchedContent();
      case VerificationViewState.mismatched:
        return _buildMismatchedContent();
    }
  }

  Widget _buildAnalyzingContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: AppColors.successGreen,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Lokasi GPS sesuai radius target (${widget.waypoint.nearDistanceMeters} m)',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.waypoint.aiAnalyzingText,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlueDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(
              Icons.radio_button_unchecked_rounded,
              size: 20,
              color: AppColors.slateTextLight,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Menyelesaikan ekspedisi...',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          key: const ValueKey('verification-wait-button'),
          onPressed: _accelerateToMatched,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandBlue,
            foregroundColor: AppColors.cardWhite,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Mohon tunggu...',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Batalkan',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.successGreenPastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 34,
              color: AppColors.successGreen,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Foto Cocok!',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            widget.waypoint.aiMatchedSubtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.slateTextMuted,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.successGreenPastel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.successGreen, width: 0.8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.bookmark_added_rounded,
                size: 18,
                color: AppColors.successGreenText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Foto otomatis tersimpan ke Jurnal Perjalanan.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.successGreenText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          key: const ValueKey('verification-see-result-button'),
          onPressed: () {
            // A server mission is verified with the plaque code.
            if (ref
                .read(explorationActiveMissionViewModelProvider)
                .isServerBacked) {
              _showManualCodeDialog();
              return;
            }
            ref
                .read(explorationActiveMissionViewModelProvider.notifier)
                .markCurrentWaypointVerified();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandBlue,
            foregroundColor: AppColors.cardWhite,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Lihat Hasil →',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMismatchedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.errorRedPastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.priority_high_rounded,
              size: 34,
              color: AppColors.badgeRed,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Foto Belum Cocok',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.errorRedPastel,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: AppColors.badgeRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pastikan sudut pengambilan sejajar dengan objek',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: AppColors.badgeRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Hindari pantulan cahaya berlebih atau bayangan tebal',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          key: const ValueKey('verification-retake-button'),
          onPressed: () {
            setState(() {
              _state = VerificationViewState.matched;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandBlue,
            foregroundColor: AppColors.cardWhite,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            '↻ Ambil Ulang',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const ValueKey('verification-manual-code-button'),
          onPressed: _showManualCodeDialog,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.brandBlue,
            side: const BorderSide(color: AppColors.brandBlue, width: 1.2),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Masukkan Kode Plakat',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  void _showManualCodeDialog() {
    final codeController = TextEditingController();
    String? errorMessage;

    showDialog<void>(
      context: context,
      barrierColor: AppColors.black.withValues(alpha: 0.6),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slateBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.brandBluePastel,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.pin_outlined,
                            size: 20,
                            color: AppColors.brandBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Masukkan Kode Plakat',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slateTextDark,
                                ),
                              ),
                              Text(
                                'Waypoint #${widget.waypoint.number}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.slateTextMuted,
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Masukkan kode unik yang tertera pada plakat fisik waypoint ini.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const ValueKey('plaque-code-input-field'),
                      controller: codeController,
                      textCapitalization: TextCapitalization.characters,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: AppColors.slateTextDark,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            ref
                                .read(explorationActiveMissionViewModelProvider)
                                .isServerBacked
                            ? 'Kode pada plakat'
                            : 'BORO-0${widget.waypoint.number}',
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.slateTextMuted,
                        ),
                        errorText: errorMessage,
                        errorStyle: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.badgeRed,
                        ),
                        filled: true,
                        fillColor: AppColors.pageBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.slateBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.slateBorder,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.brandBlue,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      key: const ValueKey('plaque-code-verify-button'),
                      onPressed: () async {
                        final text = codeController.text.trim();
                        if (text.isEmpty) {
                          setDialogState(() {
                            errorMessage = 'Kode plakat tidak boleh kosong';
                          });
                          return;
                        }
                        if (text.length < 4) {
                          setDialogState(() {
                            errorMessage = 'Format kode minimal 4 karakter (misal BORO-01)';
                          });
                          return;
                        }
                        final error = await ref
                            .read(
                              explorationActiveMissionViewModelProvider
                                  .notifier,
                            )
                            .verifyCurrentWaypointOnServer(text);
                        if (error != null) {
                          setDialogState(() => errorMessage = error);
                          return;
                        }
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        if (mounted) Navigator.of(this.context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Verifikasi',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
