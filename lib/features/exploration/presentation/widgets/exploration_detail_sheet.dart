import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExplorationDetailSheet extends ConsumerStatefulWidget {
  static const double compactHeightWithMissionDp = 440.0;
  static const double compactHeightWithoutMissionDp = 232.0;
  static const double minSnapRatio = 0.25;
  static const double maxCompactSnapRatio = 0.58;

  final ExplorationDestination destination;
  final bool isAtLocation;
  final DraggableScrollableController sheetController;
  final double headerHeight;
  final bool initialExpanded;
  final VoidCallback onClose;
  final VoidCallback? onRouteTap;
  final VoidCallback? onStartMissionTap;
  final VoidCallback? onExpandTap;

  const ExplorationDetailSheet({
    super.key,
    required this.destination,
    required this.isAtLocation,
    required this.sheetController,
    this.headerHeight = 210.0,
    this.initialExpanded = false,
    required this.onClose,
    this.onRouteTap,
    this.onStartMissionTap,
    this.onExpandTap,
  });

  static double computeCompactSnap({
    required double screenHeight,
    required bool hasMission,
  }) {
    if (screenHeight <= 0) return 0.50;
    final targetHeightDp = hasMission
        ? compactHeightWithMissionDp
        : compactHeightWithoutMissionDp;
    return (targetHeightDp / screenHeight).clamp(
      minSnapRatio,
      maxCompactSnapRatio,
    );
  }

  @override
  ConsumerState<ExplorationDetailSheet> createState() =>
      _ExplorationDetailSheetState();
}

class _ExplorationDetailSheetState
    extends ConsumerState<ExplorationDetailSheet> {
  double? _cachedScreenHeight;
  double? _cachedHeaderHeight;
  bool? _cachedHasMission;
  double _compactSnap = 0.50;
  double _expandedSnap = 0.85;
  List<double> _snapSizes = const [0.0, 0.50, 0.85];
  bool _hasTriggeredClose = false;
  bool _isAboutExpanded = false;
  double? _topBarDragStartSize;
  bool _isSubmittingCheckIn = false;

  double _checkInDistance(ExplorationDestination destination) {
    return CheckInTarget.of(
      destination,
      ref.watch(destinationDirectoryProvider),
    ).distanceFrom(ref.watch(explorationUserLocationProvider));
  }

  /// Only a live GPS fix or a debug demo position may unlock check-in; the
  /// estimated (last known / simulated) position never does.
  bool _hasTrustedPosition() {
    final location = ref.watch(userLocationProvider);
    return location.isDemo ||
        location.effectiveFix.isLive ||
        widget.isAtLocation;
  }

  bool _isWithinCheckInRadius(ExplorationDestination destination) {
    return _hasTrustedPosition() &&
        _checkInDistance(destination) <= destination.checkInRadiusMeters;
  }

  Future<void> _submitCheckIn(
    BuildContext context,
    ExplorationDestination destination,
  ) async {
    if (_isSubmittingCheckIn) return;
    setState(() => _isSubmittingCheckIn = true);
    final outcome = await ref
        .read(checkedInDestinationsProvider.notifier)
        .submit(destination);
    if (!mounted || !context.mounted) return;
    setState(() => _isSubmittingCheckIn = false);
    final result = outcome.result;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const ValueKey('checkin-error-snackbar'),
          content: Text(outcome.error ?? 'Check-in gagal.'),
        ),
      );
      return;
    }
    _showCheckInSuccessModal(
      context,
      destination,
      result.wibTimeLabel,
      xpAwarded: result.xpAwarded,
    );
  }

  @override
  void initState() {
    super.initState();
    widget.sheetController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ExplorationDetailSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheetController != widget.sheetController) {
      oldWidget.sheetController.removeListener(_handleControllerChanged);
      widget.sheetController.addListener(_handleControllerChanged);
      _hasTriggeredClose = false;
    }
  }

  @override
  void dispose() {
    widget.sheetController.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _updateSnapConfig(double screenHeight) {
    final hasMission = widget.destination.mission != null;
    if (screenHeight <= 0) return;
    if (_cachedScreenHeight == screenHeight &&
        _cachedHeaderHeight == widget.headerHeight &&
        _cachedHasMission == hasMission) {
      return;
    }
    _cachedScreenHeight = screenHeight;
    _cachedHeaderHeight = widget.headerHeight;
    _cachedHasMission = hasMission;
    final computedCompact = ExplorationDetailSheet.computeCompactSnap(
      screenHeight: screenHeight,
      hasMission: hasMission,
    );
    final availableHeight = screenHeight - widget.headerHeight;
    final computedExpanded = (availableHeight / screenHeight).clamp(0.60, 0.95);

    if (widget.initialExpanded) {
      _compactSnap = computedCompact;
      _expandedSnap = computedExpanded;
      _snapSizes = List<double>.unmodifiable([0.0, _expandedSnap]);
    } else if ((computedCompact - _compactSnap).abs() > 0.001 ||
        (computedExpanded - _expandedSnap).abs() > 0.001 ||
        _snapSizes.length != 3) {
      _compactSnap = computedCompact;
      _expandedSnap = computedExpanded;
      _snapSizes = List<double>.unmodifiable([
        0.0,
        _compactSnap,
        _expandedSnap,
      ]);
    }
  }

  void _handleControllerChanged() {
    if (_hasTriggeredClose || !mounted) return;
    if (!widget.sheetController.isAttached) return;
    if (widget.sheetController.size <= 0.05) {
      _close();
    }
  }

  void _close() {
    if (_hasTriggeredClose) return;
    _hasTriggeredClose = true;
    widget.onClose();
  }

  void _handleTopBarDragUpdate(DragUpdateDetails details) {
    final controller = widget.sheetController;
    final height = _cachedScreenHeight;
    if (!controller.isAttached || height == null || height <= 0) return;
    final delta = (details.primaryDelta ?? 0) / height;
    final next = (controller.size - delta).clamp(0.0, _expandedSnap);
    controller.jumpTo(next);
  }

  void _handleTopBarDragStart(DragStartDetails details) {
    final controller = widget.sheetController;
    _topBarDragStartSize = controller.isAttached ? controller.size : null;
  }

  void _handleTopBarDragEnd(DragEndDetails details) {
    final controller = widget.sheetController;
    if (!controller.isAttached) return;
    final current = controller.size;
    final start = _topBarDragStartSize ?? current;
    _topBarDragStartSize = null;
    final sizes = _snapSizes;
    double target;
    if (current < start - 0.02) {
      target = sizes.lastWhere((s) => s < start - 0.01, orElse: () => 0.0);
      if (current < target - 0.05) {
        target = sizes.lastWhere((s) => s <= current, orElse: () => 0.0);
      }
    } else if (current > start + 0.02) {
      target = sizes.firstWhere(
        (s) => s > start + 0.01,
        orElse: () => _expandedSnap,
      );
    } else {
      target = sizes.reduce(
        (a, b) => (a - current).abs() <= (b - current).abs() ? a : b,
      );
    }
    if (target <= 0.05) {
      _close();
      return;
    }
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildSheetTopBar({required double bottomGap}) {
    return GestureDetector(
      key: const ValueKey('detail-sheet-top-bar'),
      behavior: HitTestBehavior.translucent,
      supportedDevices: const {PointerDeviceKind.mouse},
      onVerticalDragStart: _handleTopBarDragStart,
      onVerticalDragUpdate: _handleTopBarDragUpdate,
      onVerticalDragEnd: _handleTopBarDragEnd,
      child: _buildSheetTopBarContent(bottomGap: bottomGap),
    );
  }

  Widget _buildSheetTopBarContent({required double bottomGap}) {
    return SizedBox(
      height: 14 + bottomGap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                key: const ValueKey('detail-sheet-drag-handle'),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slateBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: -4,
            child: Semantics(
              button: true,
              label: 'Tutup detail destinasi',
              child: GestureDetector(
                key: const ValueKey('detail-sheet-close-button'),
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.pageBackground,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _shareDestination(BuildContext context) {
    final destination = widget.destination;
    final shareText = ExplorationShareText.build(destination);
    Clipboard.setData(ClipboardData(text: shareText));
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Info destinasi disalin. Tempel untuk membagikan.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openGallery(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ExplorationPhotoGalleryView(destination: widget.destination),
      ),
    );
  }

  void _expandToFullSnap() {
    widget.onExpandTap?.call();
    if (widget.sheetController.isAttached) {
      widget.sheetController.animateTo(
        _expandedSnap,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  (String openTime, String closeTime) _parseOpeningHours(String raw) {
    final parts = raw.split(RegExp(r'[–-]'));
    final openTime = parts.isNotEmpty && parts.first.trim().isNotEmpty
        ? parts.first.trim()
        : '06:30';
    final closeTime = parts.length > 1 && parts[1].trim().isNotEmpty
        ? parts[1].trim()
        : '17:00';
    return (openTime, closeTime);
  }

  void _handleRouteTap(BuildContext context) {
    if (widget.onRouteTap != null) {
      widget.onRouteTap!();
    } else {
      ref
          .read(explorationRouteLauncherProvider)
          .openRoute(context, widget.destination);
    }
  }

  void _handleStartMissionTap(BuildContext context) {
    final mission = widget.destination.mission;
    if (mission == null) return;
    if (widget.onStartMissionTap != null) {
      widget.onStartMissionTap!();
    } else {
      ref
          .read(explorationMissionLauncherProvider)
          .startMission(context, widget.destination, mission);
    }
  }

  void _showMissionLockedToast(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.slateTextDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        content: Row(
          children: [
            const Icon(
              Icons.lock_rounded,
              size: 20,
              color: AppColors.rewardAmber,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tiba di lokasi dan check-in dulu untuk membuka misi',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showCheckInSuccessModal(
    BuildContext context,
    ExplorationDestination destination,
    String checkInTime, {
    required int xpAwarded,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (modalContext) {
        return ExplorationCheckInSuccessSheet(
          destination: destination,
          checkInTime: checkInTime,
          xpAwarded: xpAwarded,
          onStartMission: () {
            Navigator.of(modalContext).pop();
            _handleStartMissionTap(context);
          },
          onLater: () {
            Navigator.of(modalContext).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final (openTime, closeTime) = _parseOpeningHours(destination.openingHours);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;
        _updateSnapConfig(availableHeight);
        return _buildSheet(context, destination, openTime, closeTime);
      },
    );
  }

  Widget _buildSheet(
    BuildContext context,
    ExplorationDestination destination,
    String openTime,
    String closeTime,
  ) {
    final initialSnap = widget.initialExpanded ? _expandedSnap : _compactSnap;

    return DraggableScrollableSheet(
      controller: widget.sheetController,
      initialChildSize: initialSnap,
      minChildSize: 0.0,
      maxChildSize: _expandedSnap,
      snap: true,
      snapSizes: _snapSizes,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: widget.sheetController,
            builder: (context, _) {
              final currentSize = widget.sheetController.isAttached
                  ? widget.sheetController.size
                  : initialSnap;
              final isExpanded =
                  currentSize >
                  (_compactSnap + (_expandedSnap - _compactSnap) * 0.4);

              return Column(
                children: [
                  Expanded(
                    child: isExpanded
                        ? _buildExpandedContent(
                            context,
                            scrollController,
                            destination,
                            openTime,
                            closeTime,
                          )
                        : _buildCompactContent(
                            context,
                            scrollController,
                            destination,
                            openTime,
                            closeTime,
                          ),
                  ),
                  if (isExpanded) _buildStickyBottomBar(context, destination),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCompactContent(
    BuildContext context,
    ScrollController scrollController,
    ExplorationDestination destination,
    String openTime,
    String closeTime,
  ) {
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );
    final ratingText =
        '★ ${destination.rating.toStringAsFixed(1).replaceAll('.', ',')} (${destination.reviewCountFormatted})';
    final mission = ref.watch(destinationMissionProvider(destination));
    final isCheckedIn = ref.watch(
      isDestinationCheckedInProvider(destination.id),
    );
    final checkInTime =
        ref.watch(checkedInDestinationsProvider)[destination.id] ?? '09:12';

    final expandLink = GestureDetector(
      key: const ValueKey('detail-sheet-expand-link'),
      onTap: _expandToFullSnap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Lihat detail selengkapnya',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.brandBlue,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: AppColors.brandBlue,
            ),
          ],
        ),
      ),
    );

    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final isMissionCompleted =
        activeMissionState.isMissionCompleted &&
        (activeMissionState.destination?.id == destination.id ||
            destination.id == 'candi-borobudur');
    final isResuming =
        activeMissionState.isPaused &&
        activeMissionState.completedWaypointIds.isNotEmpty &&
        !isMissionCompleted &&
        activeMissionState.destination?.id == destination.id;

    final explorationState = ref.watch(explorationViewModelProvider);
    final activeArrivedId = explorationState.activeArrivedDestinationId;
    final bool isUserArrivedAtDifferentDestination =
        activeArrivedId != null && activeArrivedId != destination.id;

    final checkInDistance = _checkInDistance(destination);
    final bool isAtThisDestination =
        !isUserArrivedAtDifferentDestination &&
        _hasTrustedPosition() &&
        checkInDistance <= destination.checkInRadiusMeters;
    if (isAtThisDestination) {
      if (!isCheckedIn) {
        return SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSheetTopBar(bottomGap: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successGreenPastel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.successGreen, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Kamu sudah tiba di ${destination.name}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.successGreenDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Jarak ${checkInDistance.round()} m · dalam radius check-in (${destination.checkInRadiusMeters} m)',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.statMintText,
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
              const SizedBox(height: 12),
              _buildDestinationHeaderRow(destination, ratingText, closeTime),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  key: const ValueKey('detail-sheet-checkin-now-button'),
                  onPressed: _isSubmittingCheckIn
                      ? null
                      : () => _submitCheckIn(context, destination),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isSubmittingCheckIn)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.cardWhite,
                          ),
                        )
                      else
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppColors.cardWhite,
                        ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _isSubmittingCheckIn
                              ? 'Memverifikasi lokasi...'
                              : 'Check-in Sekarang',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (mission != null) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  key: const ValueKey('detail-sheet-start-mission-button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showMissionLockedToast(context),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.slateBorder,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: AppColors.slateTextMuted,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Mulai Misi (check-in dulu)',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                    children: [
                      const TextSpan(text: 'Check-in memberi '),
                      TextSpan(
                        text: '+${destination.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmberDark,
                        ),
                      ),
                      const TextSpan(text: ' dan Stempel Paspor'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              expandLink,
            ],
          ),
        );
      } else {
        return SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSheetTopBar(bottomGap: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successGreenPastel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.successGreen, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Check-in tercatat $checkInTime',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.successGreenDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.rewardAmberBorder),
                      ),
                      child: Text(
                        '+${ref.watch(checkInXpAwardedProvider)[destination.id] ?? destination.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmberDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildDestinationHeaderRow(destination, ratingText, closeTime),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  key: const ValueKey('detail-sheet-start-mission-button'),
                  onPressed: () {
                    if (isMissionCompleted) {
                      ref
                          .read(
                            explorationActiveMissionViewModelProvider.notifier,
                          )
                          .restartMissionForReplay(destination);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ExplorationActiveMissionView(),
                        ),
                      );
                    } else {
                      _handleStartMissionTap(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isMissionCompleted
                            ? Icons.refresh_rounded
                            : Icons.flag_rounded,
                        size: 18,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isMissionCompleted
                            ? 'Ulangi Misi'
                            : (isResuming
                                  ? 'Lanjutkan Misi (${activeMissionState.completedCount}/${activeMissionState.totalWaypoints} Waypoint)'
                                  : 'Mulai Misi'),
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
              Center(
                child: isMissionCompleted
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successGreenPastel,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.successGreen.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: AppColors.successGreenDark,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '✓ Misi Tuntas (+${ExplorationMissionCard.formatXp(mission?.xpReward ?? 0)} XP)',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.successGreenDark,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Text(
                        '${mission?.waypointCount ?? 0} waypoint · ${ExplorationMissionCard.formatDuration(mission?.durationMinutes ?? 0)} · hingga +${ExplorationMissionCard.formatXp(mission?.xpReward ?? 0)} XP',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              expandLink,
            ],
          ),
        );
      }
    }

    return SingleChildScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSheetTopBar(bottomGap: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: destination.assetPath != null
                    ? Image.asset(
                        destination.assetPath!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildThumbnailPlaceholder(),
                      )
                    : _buildThumbnailPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            destination.name,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (destination.isVerified) ...[
                          const SizedBox(width: 6),
                          Container(
                            key: const ValueKey('detail-sheet-verified-badge'),
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(
                              color: AppColors.brandBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 12,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination.address,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ViajaChip(
                            label: ratingText,
                            backgroundColor: AppColors.rewardAmberPastel,
                            textColor: AppColors.rewardAmberText,
                            fontSize: 10,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                          ),
                          const SizedBox(width: 6),
                          ViajaChip(
                            label: distanceText,
                            backgroundColor: AppColors.brandBluePastel,
                            textColor: AppColors.brandBlueDark,
                            fontSize: 10,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: destination.isOpen
                            ? AppColors.successGreen
                            : AppColors.slateTextMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      destination.isOpen ? 'Buka' : 'Tutup',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: destination.isOpen
                            ? AppColors.successGreenDark
                            : AppColors.slateTextDark,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        destination.isOpen
                            ? ' · Tutup $closeTime'
                            : ' · Buka $openTime',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slateTextMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ViajaChip(
                icon: _isDriving(destination)
                    ? Icons.directions_car_rounded
                    : Icons.directions_walk_rounded,
                label: _travelLabel(destination),
                backgroundColor: AppColors.pageBackground,
                textColor: AppColors.slateTextMuted,
                fontSize: 10,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (mission != null) ...[
            ExplorationMissionCard(
              mission: mission,
              isAtLocation: false,
              isCompleted: isMissionCompleted,
              compact: true,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  key: const ValueKey('detail-sheet-route-button'),
                  onTap: () => _handleRouteTap(context),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.brandBlue.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.near_me_rounded,
                          size: 15,
                          color: AppColors.brandBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          destination.id == 'candi-borobudur'
                              ? 'Mulai Rute'
                              : 'Rute',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (mission != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    key: const ValueKey('detail-sheet-start-mission-button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: (isMissionCompleted || isResuming)
                        ? () {
                            if (isMissionCompleted) {
                              ref
                                  .read(
                                    explorationActiveMissionViewModelProvider
                                        .notifier,
                                  )
                                  .restartMissionForReplay(destination);
                            }
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ExplorationActiveMissionView(),
                              ),
                            );
                          }
                        : () => _showMissionLockedToast(context),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: (isMissionCompleted || isResuming)
                            ? AppColors.brandBlue
                            : AppColors.slateBorder,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isMissionCompleted
                                ? Icons.refresh_rounded
                                : (isResuming
                                      ? Icons.play_arrow_rounded
                                      : Icons.lock_rounded),
                            size: 15,
                            color: (isMissionCompleted || isResuming)
                                ? AppColors.cardWhite
                                : AppColors.slateTextMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isMissionCompleted
                                ? 'Ulangi Misi'
                                : (isResuming
                                      ? 'Buka Misi Aktif'
                                      : 'Mulai Misi'),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: (isMissionCompleted || isResuming)
                                  ? AppColors.cardWhite
                                  : AppColors.slateTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (mission != null && !isMissionCompleted) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Misi terbuka saat kamu tiba di lokasi ($distanceText lagi)',
                key: const ValueKey('detail-sheet-mission-locked-helper'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          expandLink,
        ],
      ),
    );
  }

  Widget _buildDestinationHeaderRow(
    ExplorationDestination destination,
    String ratingText,
    String closeTime,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: destination.assetPath != null
              ? Image.asset(
                  destination.assetPath!,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildThumbnailPlaceholder(),
                )
              : _buildThumbnailPlaceholder(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      destination.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (destination.isVerified) ...[
                    const SizedBox(width: 6),
                    Container(
                      key: const ValueKey('detail-sheet-verified-badge'),
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: AppColors.brandBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                destination.address,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ViajaChip(
                    label: ratingText,
                    backgroundColor: AppColors.rewardAmberPastel,
                    textColor: AppColors.rewardAmberText,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slateBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.successGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Buka · Tutup $closeTime',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slateTextDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent(
    BuildContext context,
    ScrollController scrollController,
    ExplorationDestination destination,
    String openTime,
    String closeTime,
  ) {
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );
    final isFavorite = ref.watch(
      explorationFavoritesProvider.select((s) => s.contains(destination.id)),
    );
    final categoryLabel = destination.id == 'candi-borobudur'
        ? 'Cagar Budaya'
        : destination.category.label;
    final mission = ref.watch(destinationMissionProvider(destination));
    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final isMissionCompleted = activeMissionState.isMissionCompleted;

    return SingleChildScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSheetTopBar(bottomGap: 14),
          _buildHeroPhoto(context, destination, categoryLabel, isFavorite),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            destination.name,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ),
                        if (destination.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            key: ValueKey('detail-sheet-g5-verified-badge'),
                            size: 20,
                            color: AppColors.brandBlue,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination.address,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: destination.isOpen
                                ? AppColors.successGreen
                                : AppColors.slateTextMuted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          destination.isOpen ? 'Buka' : 'Tutup',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: destination.isOpen
                                ? AppColors.successGreenDark
                                : AppColors.slateTextDark,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            destination.isOpen
                                ? ' · Tutup $closeTime'
                                : ' · Buka $openTime',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slateTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    distanceText,
                    key: const ValueKey('detail-sheet-large-distance-value'),
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlue,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'JARAK',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildThreeMetricCards(destination),
          const SizedBox(height: 14),
          _buildRouteCard(context, destination, distanceText),
          if (mission != null) ...[
            const SizedBox(height: 14),
            ExplorationMissionCard(
              mission: mission,
              isAtLocation:
                  _isWithinCheckInRadius(destination) &&
                  ref.watch(isDestinationCheckedInProvider(destination.id)),
              isCompleted: isMissionCompleted,
            ),
          ],
          const SizedBox(height: 14),
          _buildSafetyRulesCard(destination),
          const SizedBox(height: 14),
          _buildWeatherCard(destination),
          const SizedBox(height: 14),
          _buildAboutCard(destination),
          if (mission != null) ...[
            const SizedBox(height: 14),
            _buildGpsBanner(),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeroPhoto(
    BuildContext context,
    ExplorationDestination destination,
    String categoryLabel,
    bool isFavorite,
  ) {
    final ratingText =
        '★ ${destination.rating.toStringAsFixed(1).replaceAll('.', ',')} (${destination.reviewCountFormatted})';

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: AppColors.pageBackground,
            child: destination.assetPath != null
                ? Image.asset(
                    destination.assetPath!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildHeroPlaceholder(),
                  )
                : _buildHeroPlaceholder(),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Row(
              children: [
                ViajaChip(
                  label: ratingText,
                  backgroundColor: AppColors.rewardAmberPastel,
                  textColor: AppColors.rewardAmberText,
                  fontSize: 11,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                const SizedBox(width: 8),
                ViajaChip(
                  label: categoryLabel,
                  backgroundColor: AppColors.mapPhotoOverlay,
                  textColor: AppColors.cardWhite,
                  fontSize: 11,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Row(
              children: [
                GestureDetector(
                  key: const ValueKey('detail-sheet-share-button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _shareDestination(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.mapPhotoOverlay,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.share_outlined,
                      size: 18,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  key: const ValueKey('detail-sheet-favorite-button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ref
                        .read(explorationFavoritesProvider.notifier)
                        .toggle(destination.id);
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.mapPhotoOverlay,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                      color: isFavorite
                          ? AppColors.badgeRed
                          : AppColors.cardWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            child: GestureDetector(
              key: const ValueKey('detail-sheet-photos-badge'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _openGallery(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mapPhotoOverlay,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 14,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${destination.photosCount} Foto',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Beyond walking distance the time is shown by car, as on Home.
  static bool _isDriving(ExplorationDestination destination) =>
      (destination.distanceMeters ?? 0) >
      MockHomeArrivalRepository.maxWalkingMeters;

  static String _travelLabel(ExplorationDestination destination) =>
      _isDriving(destination)
      ? MockHomeArrivalRepository.travelLabelFor(destination.distanceMeters!)
      : 'Jalan kaki ±${destination.walkingMinutes} mnt';

  Widget _buildThreeMetricCards(ExplorationDestination destination) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            icon: Icons.directions_walk_rounded,
            value: '${destination.walkingMinutes} mnt',
            caption: 'Jalan Kaki',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.access_time_rounded,
            value: destination.openingHours,
            caption: 'Jam Buka',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.confirmation_number_outlined,
            value: destination.ticketPrice,
            caption: 'Tiket Masuk',
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required String value,
    required String caption,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.brandBlue),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.slateTextMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(
    BuildContext context,
    ExplorationDestination destination,
    String distanceText,
  ) {
    final routeTitle = destination.id == 'candi-borobudur'
        ? 'Rute ke Gerbang Utama'
        : 'Rute ke lokasi';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.durationPastel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomPaint(painter: _MiniRoutePainter()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  routeTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isDriving(destination)
                      ? '$distanceText · ${_travelLabel(destination).toLowerCase()}'
                      : '$distanceText · ±${destination.walkingMinutes} mnt jalan kaki',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  key: const ValueKey('detail-sheet-route-card-link'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleRouteTap(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.brandBlue.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lihat Rute',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: AppColors.brandBlue,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyRulesCard(ExplorationDestination destination) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: AppColors.rewardAmberText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Info Keselamatan & Aturan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final rule in destination.safetyRules) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6, right: 8),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.rewardAmber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rule,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeatherCard(ExplorationDestination destination) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.durationPastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.wb_cloudy_outlined,
              size: 20,
              color: AppColors.durationText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination.weatherText,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                Text(
                  'Waktu terbaik: ${destination.bestTimeText}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
          if (destination.uvIndexText.isNotEmpty)
            ViajaChip(
              label: destination.uvIndexText,
              backgroundColor: AppColors.streakOrangePastel,
              textColor: AppColors.streakOrangeText,
              fontSize: 10,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(ExplorationDestination destination) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Destinasi',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            destination.description,
            maxLines: _isAboutExpanded ? null : 3,
            overflow: _isAboutExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.slateTextMedium,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            key: const ValueKey('detail-sheet-read-more-link'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _isAboutExpanded = !_isAboutExpanded;
              });
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isAboutExpanded ? 'Sembunyikan' : 'Baca Selengkapnya',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isAboutExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppColors.brandBlue,
                ),
              ],
            ),
          ),
          if (destination.hashtags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in destination.hashtags)
                  ViajaChip(
                    label: tag,
                    backgroundColor: AppColors.pageBackground,
                    textColor: AppColors.slateTextMuted,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGpsBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.durationPastel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.brandBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aktifkan GPS presisi tinggi untuk check-in dan verifikasi misi saat tiba di lokasi.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.brandBlueDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar(
    BuildContext context,
    ExplorationDestination destination,
  ) {
    final mission = ref.watch(destinationMissionProvider(destination));
    final explorationState = ref.watch(explorationViewModelProvider);
    final activeArrivedId = explorationState.activeArrivedDestinationId;
    final bool isUserArrivedAtDifferentDestination =
        activeArrivedId != null && activeArrivedId != destination.id;

    final bool isAtThisDestination =
        !isUserArrivedAtDifferentDestination &&
        mission != null &&
        _isWithinCheckInRadius(destination);
    final isCheckedIn = ref.watch(
      isDestinationCheckedInProvider(destination.id),
    );
    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final isMissionCompleted =
        activeMissionState.isMissionCompleted &&
        (activeMissionState.destination?.id == destination.id ||
            destination.id == 'candi-borobudur');
    final isResuming =
        activeMissionState.isPaused &&
        activeMissionState.completedWaypointIds.isNotEmpty &&
        !isMissionCompleted &&
        activeMissionState.destination?.id == destination.id;
    final isMissionUnlocked =
        (isAtThisDestination && isCheckedIn) || isMissionCompleted;
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  key: const ValueKey('detail-sheet-g5-route-button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleRouteTap(context),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.brandBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.near_me_rounded,
                          size: 16,
                          color: AppColors.cardWhite,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Rute',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (mission != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    key: const ValueKey('detail-sheet-g5-start-mission-button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: isMissionUnlocked
                        ? () {
                            if (isMissionCompleted) {
                              ref
                                  .read(
                                    explorationActiveMissionViewModelProvider
                                        .notifier,
                                  )
                                  .restartMissionForReplay(destination);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ExplorationActiveMissionView(),
                                ),
                              );
                            } else {
                              _handleStartMissionTap(context);
                            }
                          }
                        : () => _showMissionLockedToast(context),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: isMissionUnlocked
                            ? AppColors.brandBlue
                            : AppColors.slateBorder,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isMissionCompleted
                                ? Icons.refresh_rounded
                                : (isMissionUnlocked
                                      ? Icons.play_arrow_rounded
                                      : Icons.lock_rounded),
                            size: 16,
                            color: isMissionUnlocked
                                ? AppColors.cardWhite
                                : AppColors.slateTextMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isMissionCompleted
                                  ? 'Ulangi Misi'
                                  : (isResuming
                                        ? 'Lanjutkan Misi (${activeMissionState.completedCount}/${activeMissionState.totalWaypoints} Waypoint)'
                                        : 'Mulai Misi'),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isMissionUnlocked
                                    ? AppColors.cardWhite
                                    : AppColors.slateTextMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (mission != null && !isMissionUnlocked) ...[
            const SizedBox(height: 6),
            Text(
              isAtThisDestination
                  ? 'Check-in dulu untuk membuka misi'
                  : 'Misi terbuka saat kamu tiba di lokasi ($distanceText lagi)',
              key: const ValueKey('detail-sheet-g5-mission-locked-helper'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.slateTextMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThumbnailPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: AppColors.pageBackground,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 26,
          color: AppColors.slateTextMuted,
        ),
      ),
    );
  }

  Widget _buildHeroPlaceholder() {
    return Container(
      color: AppColors.pageBackground,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: AppColors.slateTextMuted,
        ),
      ),
    );
  }
}

class _MiniRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pathPaint = Paint()
      ..color = AppColors.brandBlue.withValues(alpha: 0.40)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.25,
        size.width * 0.82,
        size.height * 0.35,
      );
    canvas.drawPath(path, pathPaint);

    final startDot = Paint()..color = AppColors.brandBlue;
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.75),
      4,
      startDot,
    );

    final endDot = Paint()..color = AppColors.badgeRed;
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.35), 4, endDot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
