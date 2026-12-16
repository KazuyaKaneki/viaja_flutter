import 'dart:math' as math;

import 'package:viaja_app/core/widgets/category_chip.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/core/utils/travel_formatters.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_formatters.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_share_text.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ExplorationDetailSheet extends ConsumerStatefulWidget {
  static const double compactHeightWithMissionDp = 604.0;
  static const double compactHeightAtLocationDp = 576.0;
  static const double compactHeightWithoutMissionDp = 500.0;
  static const double minSnapRatio = 0.25;
  static const double maxCompactSnapRatio = 0.80;

  final ExplorationDestination destination;
  final bool isAtLocation;
  final DraggableScrollableController sheetController;
  final double headerHeight;
  final bool initialExpanded;
  final VoidCallback onClose;
  final VoidCallback? onRouteTap;
  final VoidCallback? onStartMissionTap;
  final VoidCallback? onExpandTap;
  final void Function(
    ExplorationDestination destination,
    String checkInTime,
    int xpAwarded,
  )?
  onCheckInSuccess;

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
    this.onCheckInSuccess,
  });

  static double computeCompactSnap({
    required double screenHeight,
    required bool hasMission,
    bool isAtLocation = false,
    double bottomSafeInset = 0.0,
  }) {
    if (screenHeight <= 0) return 0.50;
    final baseHeightDp = hasMission
        ? compactHeightWithMissionDp
        : (isAtLocation
              ? compactHeightAtLocationDp
              : compactHeightWithoutMissionDp);
    return ((baseHeightDp + bottomSafeInset) / screenHeight).clamp(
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
  ScrollController? _sheetScrollController;
  double? _cachedScreenHeight;
  double? _cachedHeaderHeight;
  bool? _cachedHasMission;
  bool? _cachedIsAtLocation;
  double? _cachedBottomInset;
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
  bool _hasTrustedPosition() => ref.watch(userLocationProvider).hasAccurateFix;

  bool _isWithinCheckInRadius(ExplorationDestination destination) =>
      ref.watch(destinationStageProvider(destination)).isAtLocation;

  /// Why the mission is still locked, in the order a visitor can act on:
  /// not checked in yet, GPS not good enough at the spot, place closed
  /// (only at the spot; the status row already shows it from afar),
  /// otherwise how far there is still to go.
  String _missionLockedText(
    ExplorationDestination destination,
    String distanceText, {
    required bool isAtThisDestination,
  }) {
    if (isAtThisDestination) return 'Check-in dulu untuk membuka misi';
    final nearby =
        _checkInDistance(destination) <= destination.checkInRadiusMeters;
    if (nearby && !_hasTrustedPosition()) {
      final issue = ref
          .watch(userLocationProvider)
          .checkInIssue(DateTime.now());
      return issue?.message ?? 'Sedang mencari sinyal GPS. Coba lagi sebentar.';
    }
    final closedNote = destination.hasKnownHours && !destination.isOpen
        ? destination.schedule?.nextChangeText(ref.read(currentTimeProvider)())
        : null;
    if (nearby) {
      return closedNote == null
          ? 'Check-in dulu untuk membuka misi'
          : 'Tempat sedang tutup · $closedNote';
    }
    return 'Misi terbuka saat kamu tiba di lokasi ($distanceText lagi)';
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
    if (widget.onCheckInSuccess != null) {
      widget.onCheckInSuccess!(
        destination,
        result.wibTimeLabel,
        result.xpAwarded,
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
    // Load the Hub quests so the level lock is known when the user taps.
    Future.microtask(() {
      if (mounted) ref.read(hubMisiViewModelProvider);
    });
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

  void _updateSnapConfig(
    double screenHeight, {
    required bool hasMission,
    required bool isAtLocation,
    required double bottomSafeInset,
  }) {
    if (screenHeight <= 0) return;
    if (_cachedScreenHeight == screenHeight &&
        _cachedHeaderHeight == widget.headerHeight &&
        _cachedHasMission == hasMission &&
        _cachedIsAtLocation == isAtLocation &&
        _cachedBottomInset == bottomSafeInset) {
      return;
    }
    final previousCompactSnap = _compactSnap;
    final hadCached = _cachedScreenHeight != null;
    _cachedScreenHeight = screenHeight;
    _cachedHeaderHeight = widget.headerHeight;
    _cachedHasMission = hasMission;
    _cachedIsAtLocation = isAtLocation;
    _cachedBottomInset = bottomSafeInset;
    final availableHeight = screenHeight - widget.headerHeight;
    final computedExpanded = (availableHeight / screenHeight).clamp(0.60, 0.95);
    // The banner makes the compact sheet taller; on short screens it must
    // still stay clearly below the expanded snap.
    final computedCompact = math.min(
      ExplorationDetailSheet.computeCompactSnap(
        screenHeight: screenHeight,
        hasMission: hasMission,
        isAtLocation: isAtLocation,
        bottomSafeInset: bottomSafeInset,
      ),
      computedExpanded - 0.10,
    );

    final compactOnly = widget.onExpandTap != null && !widget.initialExpanded;
    if (widget.initialExpanded) {
      _compactSnap = computedCompact;
      _expandedSnap = computedExpanded;
      _snapSizes = List<double>.unmodifiable([0.0, _expandedSnap]);
    } else if (compactOnly) {
      if ((computedCompact - _compactSnap).abs() > 0.001 ||
          (computedExpanded - _expandedSnap).abs() > 0.001 ||
          _snapSizes.length != 2) {
        _compactSnap = computedCompact;
        _expandedSnap = computedExpanded;
        _snapSizes = List<double>.unmodifiable([0.0, _compactSnap]);
        if (hadCached && _compactSnap > previousCompactSnap + 0.01) {
          final targetSnap = _compactSnap;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                !widget.sheetController.isAttached ||
                widget.initialExpanded) {
              return;
            }
            final size = widget.sheetController.size;
            if (size < targetSnap - 0.02 && size > 0.10) {
              widget.sheetController.animateTo(
                targetSnap,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
              );
            }
          });
        }
      }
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
      if (hadCached && _compactSnap > previousCompactSnap + 0.01) {
        final targetSnap = _compactSnap;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !widget.sheetController.isAttached ||
              widget.initialExpanded) {
            return;
          }
          final size = widget.sheetController.size;
          if (size < targetSnap - 0.02 && size > 0.10) {
            widget.sheetController.animateTo(
              targetSnap,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            );
          }
        });
      }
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
    final maxSnap = (widget.onExpandTap != null && !widget.initialExpanded)
        ? _compactSnap
        : _expandedSnap;
    final delta = (details.primaryDelta ?? 0) / height;
    final next = (controller.size - delta).clamp(0.0, maxSnap);
    controller.jumpTo(next);
  }

  void _handleTopBarDragStart(DragStartDetails details) {
    final controller = widget.sheetController;
    _topBarDragStartSize = controller.isAttached ? controller.size : null;
  }

  void _handleTopBarDragEnd(DragEndDetails details) {
    final controller = widget.sheetController;
    if (!controller.isAttached) return;
    final maxSnap = (widget.onExpandTap != null && !widget.initialExpanded)
        ? _compactSnap
        : _expandedSnap;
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
        orElse: () => maxSnap,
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
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(top: 10, bottom: bottomGap),
          child: Container(
            key: const ValueKey('detail-sheet-drag-handle'),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: context.borderColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  void _shareDestination(BuildContext context) {
    ExplorationShareText.shareDestination(context, widget.destination);
  }

  void _openGallery(BuildContext context) {
    AppNav.pushPage(
      context,
      AppRoutes.explorationPhotoGallery,
      extra: widget.destination,
      builder: (_) =>
          ExplorationPhotoGalleryView(destination: widget.destination),
    );
  }

  void _expandToFullSnap() {
    if (widget.onExpandTap != null) {
      widget.onExpandTap!();
      return;
    }
    // The compact content may be scrolled to reach this link; the expanded
    // content starts at its top.
    final scroll = _sheetScrollController;
    if (scroll != null && scroll.hasClients && scroll.offset > 0) {
      scroll.jumpTo(0);
    }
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

  /// Opens a finished mission as a local practice replay, or resumes a run.
  Future<void> _openFinishedOrRunning(
    BuildContext context,
    ExplorationDestination destination,
    DestinationStageInfo info, {
    required bool activeHere,
  }) async {
    if (!info.isAtLocation) {
      _showMissionLockedToast(
        context,
        message: info.stage == DestinationStage.missionDone
            ? 'Ulangi misi hanya bisa di lokasi (tanpa XP).'
            : 'Tiba di lokasi destinasi untuk memulai atau melanjutkan misi.',
      );
      return;
    }
    final activeState = ref.read(explorationActiveMissionViewModelProvider);
    final isPausedPracticeHere =
        activeState.isPracticeReplay &&
        activeState.isPaused &&
        !activeState.isMissionCompleted &&
        activeState.destination?.id == destination.id;
    if (isPausedPracticeHere) {
      ref
          .read(explorationActiveMissionViewModelProvider.notifier)
          .resumeMission();
      AppNav.pushPage(
        context,
        AppRoutes.explorationActiveMission,
        builder: (_) => const ExplorationActiveMissionView(),
      );
      return;
    }
    if (info.stage == DestinationStage.missionDone) {
      if (!ExplorationActiveMissionViewModel.canPracticeReplay) {
        _showMissionLockedToast(context, message: 'Misi ini sudah selesai.');
        return;
      }
      if (!info.isAtLocation) {
        _showMissionLockedToast(
          context,
          message: 'Ulangi misi hanya bisa di lokasi (tanpa XP).',
        );
        return;
      }
      final started = await ref
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startPracticeReplay(destination);
      if (!context.mounted) return;
      if (!started) {
        final error = ref
            .read(explorationActiveMissionViewModelProvider.notifier)
            .lastStartError;
        _showMissionLockedToast(
          context,
          message: error ?? 'Rute latihan misi tidak tersedia.',
        );
        return;
      }
      AppNav.pushPage(
        context,
        AppRoutes.explorationActiveMission,
        builder: (_) => const ExplorationActiveMissionView(),
      );
      return;
    }
    if (activeHere) {
      AppNav.pushPage(
        context,
        AppRoutes.explorationActiveMission,
        builder: (_) => const ExplorationActiveMissionView(),
      );
    } else {
      _handleStartMissionTap(context);
    }
  }

  void _handleStartMissionTap(BuildContext context) {
    final stageInfo = ref.read(destinationStageProvider(widget.destination));
    if (widget.onStartMissionTap == null && !stageInfo.isAtLocation) {
      _showMissionLockedToast(context);
      return;
    }
    // The shown mission: the catalog one, or the server mission of a
    // destination that only exists on the server.
    final mission = ref.read(destinationMissionProvider(widget.destination));
    if (mission == null) {
      final serverId = widget.destination.serverId;
      final isLoadingServer =
          serverId != null &&
          ref.read(serverMissionRunProvider(serverId)).isLoading;
      _showMissionLockedToast(
        context,
        message: isLoadingServer
            ? 'Memuat data misi dari server, coba lagi sebentar...'
            : 'Destinasi ini belum memiliki misi aktif.',
      );
      return;
    }
    final lockedLevel = ref.read(missionLevelLockProvider(widget.destination));
    if (lockedLevel != null) {
      _showMissionLockedToast(
        context,
        message:
            'Misi ini terbuka di Level $lockedLevel. Selesaikan misi lain untuk naik level.',
      );
      return;
    }
    final destination = widget.destination.mission == null
        ? widget.destination.copyWith(mission: mission)
        : widget.destination;
    if (widget.onStartMissionTap != null) {
      widget.onStartMissionTap!();
    } else {
      ref
          .read(explorationMissionLauncherProvider)
          .startMission(context, destination, mission);
    }
  }

  void _showMissionLockedToast(BuildContext context, {String? message}) {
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
                message ??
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
    showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      constraints: ResponsiveLayout.sheetConstraints(context),
      builder: (modalContext) {
        return ExplorationCheckInSuccessSheet(
          destination: destination,
          checkInTime: checkInTime,
          xpAwarded: xpAwarded,
          onStartMission: () {
            AppNav.pop(modalContext);
            _handleStartMissionTap(context);
          },
          onLater: () {
            AppNav.pop(modalContext);
          },
        );
      },
    );
  }

  void _shareCompletedMissionPost(
    BuildContext context,
    ExplorationDestination destination,
    ExplorationMission mission,
  ) {
    final location = destination.address.trim().isNotEmpty
        ? '${destination.name}, ${destination.address.trim()}'
        : destination.name;
    AppNav.pushPage(
      context,
      AppRoutes.feedCreate,
      extra: FeedCreatePostArgs(
        initialDestinationName: destination.name,
        initialLocation: location,
        initialMissionName: mission.title,
        initialXp: mission.xpReward,
        missionServerId: int.tryParse(mission.id),
      ),
      builder: (_) => FeedCreatePostView(
        initialDestinationName: destination.name,
        initialLocation: location,
        initialMissionName: mission.title,
        initialXp: mission.xpReward,
        missionServerId: int.tryParse(mission.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final (openTime, closeTime) = _parseOpeningHours(destination.openingHours);
    final hasMission =
        ref.watch(destinationMissionProvider(destination)) != null ||
        destination.mission != null;
    final isAtLocation = ref.watch(destinationStageProvider(destination)).isAtLocation;
    final bottomSafeInset = MediaQuery.viewPaddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;
        _updateSnapConfig(
          availableHeight,
          hasMission: hasMission,
          isAtLocation: isAtLocation,
          bottomSafeInset: bottomSafeInset,
        );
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
    final maxSnap = (widget.onExpandTap != null && !widget.initialExpanded)
        ? _compactSnap
        : _expandedSnap;

    return DraggableScrollableSheet(
      controller: widget.sheetController,
      initialChildSize: initialSnap,
      minChildSize: 0.0,
      maxChildSize: maxSnap,
      snap: true,
      snapSizes: _snapSizes,
      builder: (context, scrollController) {
        _sheetScrollController = scrollController;
        return ClippedSheetSurface(
          color: context.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
          child: AnimatedBuilder(
            animation: widget.sheetController,
            builder: (context, _) {
              final currentSize = widget.sheetController.isAttached
                  ? widget.sheetController.size
                  : initialSnap;
              final isExpanded =
                  currentSize >
                  (_compactSnap + (_expandedSnap - _compactSnap) * 0.4);

              return LayoutBuilder(
                builder: (context, sheetConstraints) {
                  if (sheetConstraints.maxHeight < 40) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      _buildSheetTopBar(bottomGap: 8),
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
    final bottomSafeInset = MediaQuery.viewPaddingOf(context).bottom;
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );
    final ratingText =
        '★ ${destination.ratingSummary}';
    final mission = ref.watch(destinationMissionProvider(destination));
    final isCheckedIn = ref.watch(
      isDestinationCheckedInProvider(destination.id),
    );
    final checkInTime =
        ref.watch(checkedInDestinationsProvider)[destination.id] ?? '';

    final expandLink = Material(
                         color: Colors.transparent,
                         child: InkWell(
                           borderRadius: BorderRadius.circular(8),
                           key: const ValueKey('detail-sheet-expand-link'),
      onTap: _expandToFullSnap,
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
                color: context.brandColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: context.brandColor,
            ),
          ],
        ),
      ),
                         ),
                       );

    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final stageInfo = ref.watch(destinationStageProvider(destination));
    final activeHere = activeMissionState.destination?.id == destination.id;
    final isMissionCompleted = stageInfo.stage == DestinationStage.missionDone;
    final isResuming = stageInfo.stage == DestinationStage.missionActive;
    final resumeLabel = activeHere
        ? 'Lanjutkan Misi (${activeMissionState.completedCount}/${activeMissionState.totalWaypoints} Waypoint)'
        : 'Lanjutkan Misi';
    final bool isAtThisDestination = stageInfo.isAtLocation;
    if (isAtThisDestination) {
      if (!isCheckedIn) {
        return SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + bottomSafeInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCompactBanner(context, destination),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.successGreen.withValues(alpha: 0.14)
                      : AppColors.successGreenPastel,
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
                              color: context.isDarkMode
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successGreenDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Jarak ${(stageInfo.distanceMeters ?? 0).round()} m · dalam radius check-in (${destination.checkInRadiusMeters} m)',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: context.isDarkMode
                                  ? const Color(0xFF34D399)
                                  : AppColors.statMintText,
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
              if (destination.hasKnownHours && !destination.isOpen) ...[
                const SizedBox(height: 8),
                Container(
                  key: const ValueKey('detail-sheet-closed-warning-banner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.14)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.35)
                          : AppColors.rewardAmberBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Destinasi sedang tutup',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.isDarkMode
                                ? AppColors.rewardAmber
                                : AppColors.rewardAmberText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (mission != null) ...[
                const SizedBox(height: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    key: const ValueKey('detail-sheet-start-mission-button'),
                  onTap: () => _showMissionLockedToast(context),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: context.borderColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Mulai Misi (check-in dulu)',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textMuted,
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
              const SizedBox(height: 8),
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.textMuted,
                    ),
                    children: [
                      const TextSpan(text: 'Check-in memberi '),
                      TextSpan(
                        text: '+${destination.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberDark,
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
        final debugEnabled =
            ExplorationDebugConfig.isAvailable &&
            ref.watch(explorationDebugProvider.select((s) => s.isEnabled));
        return SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + bottomSafeInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCompactBanner(context, destination),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.successGreen.withValues(alpha: 0.14)
                      : AppColors.successGreenPastel,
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
                        checkInTime.isEmpty
                            ? 'Check-in tercatat'
                            : 'Check-in tercatat $checkInTime',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? const Color(0xFF4ADE80)
                              : AppColors.successGreenDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.isDarkMode
                              ? AppColors.rewardAmber.withValues(alpha: 0.35)
                              : AppColors.rewardAmberBorder,
                        ),
                      ),
                      child: Text(
                        '+${ref.watch(checkInXpAwardedProvider)[destination.id] ?? destination.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildDestinationHeaderRow(destination, ratingText, closeTime),
              const SizedBox(height: 14),
              if (mission != null) ...[
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    key: const ValueKey('detail-sheet-start-mission-button'),
                    onPressed: () {
                      if (isMissionCompleted) {
                        _openFinishedOrRunning(
                          context,
                          destination,
                          stageInfo,
                          activeHere: activeHere,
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
                              ? (ExplorationActiveMissionViewModel.canPracticeReplay
                                    ? 'Ulangi Misi'
                                    : 'Misi Tuntas')
                              : (isResuming ? resumeLabel : 'Mulai Misi'),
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
                            color: context.isDarkMode
                                ? AppColors.successGreen.withValues(alpha: 0.16)
                                : AppColors.successGreenPastel,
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
                              Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: context.isDarkMode
                                    ? const Color(0xFF4ADE80)
                                    : AppColors.successGreenDark,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Misi Tuntas',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.isDarkMode
                                      ? const Color(0xFF4ADE80)
                                      : AppColors.successGreenDark,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          '${mission.waypointCount} waypoint · ${ExplorationMissionCard.formatDuration(mission.durationMinutes)} · hingga +${ExplorationMissionCard.formatXp(mission.xpReward)} XP',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.textMuted,
                          ),
                        ),
                ),
              ] else ...[
                Container(
                  key: const ValueKey('detail-sheet-no-mission-banner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.pageBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: context.textMuted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Belum ada misi aktif di destinasi ini',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (debugEnabled) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      key: const ValueKey(
                        'detail-sheet-debug-sandbox-mission-button',
                      ),
                      onPressed: () {
                        final started = ref
                            .read(
                              explorationActiveMissionViewModelProvider
                                  .notifier,
                            )
                            .startDebugSandboxMission(destination);
                        if (!started || !context.mounted) return;
                        AppNav.pushPage(
                          context,
                          AppRoutes.explorationActiveMission,
                          builder: (_) =>
                              const ExplorationActiveMissionView(),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.rewardAmberPastel,
                        foregroundColor: AppColors.navyDarkText,
                        side: const BorderSide(color: AppColors.rewardAmberDark),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.bug_report_rounded,
                        size: 18,
                        color: AppColors.rewardAmberDark,
                      ),
                      label: Text(
                        'Mulai Misi Uji Coba (Debug)',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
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
      padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + bottomSafeInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCompactBanner(context, destination),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                              color: context.textPrimary,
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
                        color: context.textMuted,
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
                            label: distanceText,
                            backgroundColor: context.isDarkMode
                                ? context.brandColor.withValues(alpha: 0.16)
                                : AppColors.brandBluePastel,
                            textColor: context.isDarkMode
                                ? context.brandColor
                                : AppColors.brandBlueDark,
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
              Flexible(child: _buildOpenStatusRow(destination, fontSize: 11)),
              const SizedBox(width: 8),
              ViajaChip(
                icon: _isDriving(destination)
                    ? Icons.directions_car_rounded
                    : Icons.directions_walk_rounded,
                label: _travelLabel(destination),
                backgroundColor: context.pageBg,
                textColor: context.textMuted,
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
                child: Material(
                         color: Colors.transparent,
                         child: InkWell(
                           borderRadius: BorderRadius.circular(12),
                           key: const ValueKey('detail-sheet-route-button'),
                  onTap: () => _handleRouteTap(context),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.brandColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.near_me_rounded,
                          size: 15,
                          color: context.brandColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Mulai Rute',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.brandColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                         ),
                       ),
              ),
              if (mission != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      key: const ValueKey('detail-sheet-start-mission-button'),
                      onTap: () => _showMissionLockedToast(
                        context,
                        message: isResuming
                            ? 'Tiba di lokasi destinasi untuk melanjutkan misi.'
                            : null,
                      ),
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: context.borderColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_rounded,
                              size: 15,
                              color: context.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isMissionCompleted
                                    ? 'Misi Tuntas'
                                    : (isResuming
                                          ? 'Lanjutkan Misi'
                                          : 'Mulai Misi'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: context.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                _missionLockedText(
                  destination,
                  distanceText,
                  isAtThisDestination: false,
                ),
                key: const ValueKey('detail-sheet-mission-locked-helper'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: context.textMuted,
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
                        color: context.textPrimary,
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
                  color: context.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color:
                                destination.hasKnownHours && destination.isOpen
                                ? AppColors.successGreen
                                : context.textMuted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _openStatusText(destination),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  ViajaChip(
                    key: const ValueKey('detail-sheet-checkins'),
                    label: destination.checkInCountLabel,
                    backgroundColor: context.isDarkMode
                        ? AppColors.statMintText.withValues(alpha: 0.16)
                        : AppColors.statMintPastel,
                    textColor: context.isDarkMode
                        ? const Color(0xFF34D399)
                        : AppColors.statMintText,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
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
    final categoryLabel = destination.displayCategory;
    final mission = ref.watch(destinationMissionProvider(destination));
    final isMissionCompleted =
        ref.watch(destinationStageProvider(destination)).stage ==
        DestinationStage.missionDone;

    return SingleChildScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        6,
        16,
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        if (destination.isVerified) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified_rounded,
                            key: const ValueKey('detail-sheet-g5-verified-badge'),
                            size: 20,
                            color: context.brandColor,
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
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _buildOpenStatusRow(destination, fontSize: 12),
                        ViajaChip(
                          key: const ValueKey('detail-sheet-g5-checkins'),
                          label: destination.checkInCountLabel,
                          backgroundColor: context.isDarkMode
                              ? AppColors.statMintText.withValues(alpha: 0.16)
                              : AppColors.statMintPastel,
                          textColor: context.isDarkMode
                              ? const Color(0xFF34D399)
                              : AppColors.statMintText,
                          fontSize: 10.5,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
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
                      color: context.brandColor,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'JARAK',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.textMuted,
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
              onSharePost: isMissionCompleted
                  ? () => _shareCompletedMissionPost(
                        context,
                        destination,
                        mission,
                      )
                  : null,
            ),
          ],
          for (final card in [
            _buildHoursCard(destination),
            _buildPricesCard(destination),
            _buildAccessCard(destination),
          ].whereType<Widget>()) ...[const SizedBox(height: 14), card],
          const SizedBox(height: 14),
          _buildSafetyRulesCard(destination),
          if (_buildBestTimeCard(destination) case final bestTimeCard?) ...[
            const SizedBox(height: 14),
            bestTimeCard,
          ],
          const SizedBox(height: 14),
          _buildAboutCard(destination),
          if (mission != null) ...[
            const SizedBox(height: 14),
            _buildGpsBanner(),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('detail-sheet-report-issue-button'),
              onPressed: () {
                AppNav.pushPage(
                  context,
                  AppRoutes.laporanMasalah,
                  extra: destination,
                  builder: (_) =>
                      LaporanMasalahView(initialDestination: destination),
                );
              },
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: Text(
                'Laporkan masalah',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.textPrimary,
                side: BorderSide(color: context.borderColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildHeroTopOverlays(
    BuildContext context,
    ExplorationDestination destination, {
    required String categoryLabel,
    required bool isFavorite,
    double inset = 12,
  }) {
    final ratingText =
        '★ ${destination.ratingSummary}';

    return [
      Positioned(
        top: inset,
        left: inset,
        right: inset + 88,
        child: IgnorePointer(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ViajaChip(
                label: ratingText,
                backgroundColor: context.isDarkMode
                    ? AppColors.rewardAmber.withValues(alpha: 0.16)
                    : AppColors.rewardAmberPastel,
                textColor: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberText,
                fontSize: 11,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              CategoryChip(
                label: categoryLabel,
                icon: destination.categoryIcon,
                hexColor: destination.categoryHexColor,
                compact: true,
              ),
            ],
          ),
        ),
      ),
      Positioned(
        top: inset,
        right: inset,
        child: Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                key: const ValueKey('detail-sheet-share-button'),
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
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                key: const ValueKey('detail-sheet-favorite-button'),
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
                    color: isFavorite ? AppColors.badgeRed : AppColors.cardWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  /// Banner at the top of the compact sheet; tap opens the photo gallery.
  Widget _buildCompactBanner(
    BuildContext context,
    ExplorationDestination destination,
  ) {
    final path = destination.assetPath?.trim() ?? '';
    final isFavorite = ref.watch(
      explorationFavoritesProvider.select((s) => s.contains(destination.id)),
    );
    final categoryLabel = destination.displayCategory;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = MediaQuery.sizeOf(context).height;
          final minBannerHeight = screenHeight < 700 ? 96.0 : 160.0;
          final maxBannerHeight = screenHeight < 700 ? 120.0 : 200.0;
          final height = (constraints.maxWidth * 9 / 16).clamp(
            minBannerHeight,
            maxBannerHeight,
          );
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    key: const ValueKey('detail-sheet-compact-banner'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openGallery(context),
                    child: path.isEmpty
                        ? _buildHeroPlaceholder()
                        : Image(
                            image: destinationImageProvider(path),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildHeroPlaceholder(),
                          ),
                  ),
                  ..._buildHeroTopOverlays(
                    context,
                    destination,
                    categoryLabel: categoryLabel,
                    isFavorite: isFavorite,
                    inset: 10,
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: IgnorePointer(
                      child: Container(
                        key: const ValueKey('detail-sheet-compact-coords-badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mapPhotoOverlay,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: AppColors.cardWhite,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              destination.coordinatesLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.cardWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (destination.photosCount > 0)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Container(
                          key: const ValueKey(
                            'detail-sheet-compact-photo-count',
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mapPhotoOverlay,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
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
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroPhoto(
    BuildContext context,
    ExplorationDestination destination,
    String categoryLabel,
    bool isFavorite,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          GestureDetector(
            key: const ValueKey('detail-sheet-hero-banner'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _openGallery(context),
            child: Container(
              height: 200,
              width: double.infinity,
              color: context.pageBg,
              child: destination.assetPath != null
                  ? Image(
                      image: destinationImageProvider(destination.assetPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildHeroPlaceholder(),
                    )
                  : _buildHeroPlaceholder(),
            ),
          ),
          ..._buildHeroTopOverlays(
            context,
            destination,
            categoryLabel: categoryLabel,
            isFavorite: isFavorite,
          ),
          Positioned(
            bottom: 12,
            left: 12,
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('detail-sheet-coords-badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mapPhotoOverlay,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      destination.coordinatesLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: Material(
                     color: Colors.transparent,
                     child: InkWell(
                       borderRadius: BorderRadius.circular(12),
                       key: const ValueKey('detail-sheet-photos-badge'),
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
          ),
        ],
      ),
    );
  }

  /// Beyond walking distance the time is shown by car, as on Home.
  static bool _isDriving(ExplorationDestination destination) =>
      (destination.distanceMeters ?? 0) > TravelFormatters.maxWalkingMeters;

  static String _travelLabel(ExplorationDestination destination) =>
      _isDriving(destination)
      ? TravelFormatters.travelLabelFor(destination.distanceMeters!)
      : 'Jalan kaki ±${destination.walkingMinutes} mnt';

  String _openStatusText(ExplorationDestination destination) {
    if (!destination.hasKnownHours) return 'Jam buka belum diketahui';
    final detail = destination.schedule?.nextChangeText(
      ref.read(currentTimeProvider)(),
    );
    final status = destination.isOpen ? 'Buka' : 'Tutup';
    return detail == null ? status : '$status · $detail';
  }

  Widget _buildOpenStatusRow(
    ExplorationDestination destination, {
    required double fontSize,
  }) {
    final known = destination.hasKnownHours;
    final isOpen = known && destination.isOpen;
    final detail = known
        ? destination.schedule?.nextChangeText(ref.read(currentTimeProvider)())
        : null;
    return Row(
      key: const ValueKey('detail-open-status'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isOpen ? AppColors.successGreen : context.textMuted,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            known
                ? (destination.isOpen ? 'Buka' : 'Tutup')
                : 'Jam buka belum diketahui',
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: known ? FontWeight.w700 : FontWeight.w500,
              color: isOpen
                  ? (context.isDarkMode
                        ? const Color(0xFF4ADE80)
                        : AppColors.successGreenDark)
                  : context.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (detail != null)
          Flexible(
            child: Text(
              ' · $detail',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: context.textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoCard({
    required Key key,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    required String title,
    String? trailing,
    required List<Widget> children,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: context.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNote(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: context.textMuted,
        ),
      ),
    );
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _verifiedText(DestinationInfo info) {
    final verifiedAt = info.infoVerifiedAt?.toLocal();
    if (verifiedAt == null) return 'Belum dicek di lokasi';
    return 'Dicek ${verifiedAt.day} ${_monthNames[verifiedAt.month - 1]} '
        '${verifiedAt.year}';
  }

  /// Weekly hours from the server, with the note and local timezone.
  Widget? _buildHoursCard(ExplorationDestination destination) {
    final info = destination.info;
    final schedule = info?.schedule;
    if (info == null || schedule == null) return null;
    return _buildInfoCard(
      key: const ValueKey('detail-hours-card'),
      icon: Icons.schedule_rounded,
      iconBackground: context.isDarkMode
          ? context.brandColor.withValues(alpha: 0.16)
          : AppColors.durationPastel,
      iconColor: context.isDarkMode
          ? context.brandColor
          : AppColors.durationText,
      title: 'Jam Buka',
      trailing: 'Waktu ${timezoneAbbreviation(info.timezone)}',
      children: [
        for (final (day, hours) in schedule.weekRows())
          _buildInfoRow(day, hours),
        if (info.hoursNote != null) _buildNote(info.hoursNote!),
      ],
    );
  }

  /// Entry, parking, permit and guide fees, so a visitor can add up a trip.
  Widget? _buildPricesCard(ExplorationDestination destination) {
    final info = destination.info;
    final prices = info?.prices;
    if (info == null || prices == null || prices.isEmpty) return null;
    return _buildInfoCard(
      key: const ValueKey('detail-prices-card'),
      icon: Icons.payments_outlined,
      iconBackground: context.isDarkMode
          ? AppColors.successGreen.withValues(alpha: 0.16)
          : AppColors.successGreenPastel,
      iconColor: context.isDarkMode
          ? const Color(0xFF4ADE80)
          : AppColors.successGreenDark,
      title: 'Biaya',
      trailing: _verifiedText(info),
      children: [
        for (final price in prices) ...[
          _buildInfoRow(
            [price.label, ?price.daysText].join(' · '),
            price.amountText,
            emphasize: price.isEntry,
          ),
          if (price.note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _buildNote(price.note!),
            ),
        ],
      ],
    );
  }

  /// How to get there: allowed vehicles and nearby public transport.
  Widget? _buildAccessCard(ExplorationDestination destination) {
    final access = destination.info?.access;
    if (access == null) return null;
    return _buildInfoCard(
      key: const ValueKey('detail-access-card'),
      icon: Icons.directions_bus_rounded,
      iconBackground: context.isDarkMode
          ? context.brandColor.withValues(alpha: 0.16)
          : AppColors.brandBluePastel,
      iconColor: context.brandColor,
      title: 'Cara ke Sana',
      children: [
        if (access.vehicles.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final vehicle in access.vehicles)
                  ViajaChip(
                    label: AccessInfo.vehicleLabel(vehicle),
                    backgroundColor: context.pageBg,
                    textColor: context.textPrimary,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
              ],
            ),
          ),
        for (final option in access.publicTransport)
          _buildInfoRow(
            [option.modeLabel, ?option.route].join(' · '),
            [
              if (option.stop != null) option.stop!,
              if (option.walkMinutes != null) '${option.walkMinutes} mnt jalan',
            ].join(' · '),
          ),
        if (access.note != null) _buildNote(access.note!),
      ],
    );
  }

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
            value: destination.openingHours.trim().isEmpty
                ? 'Belum ada info'
                : destination.openingHours,
            caption: 'Jam Buka',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.confirmation_number_outlined,
            value: destination.ticketPrice.trim().isEmpty
                ? 'Belum ada info'
                : destination.ticketPrice,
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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: context.brandColor),
          const SizedBox(height: 6),
          Text(
            value,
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
            caption,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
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
    final checkInLabel = destination.info?.checkInLabel;
    final routeTitle = checkInLabel != null
        ? 'Rute ke $checkInLabel'
        : 'Rute ke lokasi';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 52,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.durationPastel,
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
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  // Straight-line distance; the route itself (shown in
                  // navigation) is usually longer.
                  _isDriving(destination)
                      ? '$distanceText garis lurus · ${_travelLabel(destination).toLowerCase()}'
                      : '$distanceText garis lurus · ±${destination.walkingMinutes} mnt jalan kaki',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    key: const ValueKey('detail-sheet-route-card-link'),
                  onTap: () => _handleRouteTap(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.brandColor.withValues(alpha: 0.35),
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
                            color: context.brandColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: context.brandColor,
                        ),
                      ],
                    ),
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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.rewardAmber.withValues(alpha: 0.16)
                      : AppColors.rewardAmberPastel,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: context.isDarkMode
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Info Keselamatan & Aturan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (destination.safetyRules.isEmpty)
            Text(
              'Pengelola belum mengisi aturan keselamatan. Tanyakan di loket '
              'atau pos jaga sebelum masuk.',
              key: const ValueKey('detail-safety-empty'),
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: context.textMuted,
              ),
            ),
          if (destination.info?.emergencyContact != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _buildInfoRow(
                'Kontak darurat',
                destination.info!.emergencyContact!,
                emphasize: true,
              ),
            ),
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
                        color: context.textSecondary,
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

  /// Best time to visit. There is no live weather source, so no weather or
  /// UV text is shown; the card is left out when the time is unknown.
  Widget? _buildBestTimeCard(ExplorationDestination destination) {
    final bestTime = destination.bestTimeText.trim();
    final info = destination.info;
    final duration = info?.visitDurationMinutes;
    final routeTime = info?.routeTime;
    final elevation = info?.elevationMeters;
    final difficulty = info?.difficulty;
    if (bestTime.isEmpty &&
        duration == null &&
        routeTime == null &&
        elevation == null &&
        difficulty == null) {
      return null;
    }
    return _buildInfoCard(
      key: const ValueKey('detail-best-time-card'),
      icon: Icons.wb_twilight_rounded,
      iconBackground: context.isDarkMode
          ? context.brandColor.withValues(alpha: 0.16)
          : AppColors.durationPastel,
      iconColor: context.isDarkMode
          ? context.brandColor
          : AppColors.durationText,
      title: 'Rencana Kunjungan',
      children: [
        if (bestTime.isNotEmpty) _buildInfoRow('Waktu terbaik', bestTime),
        if (duration != null)
          _buildInfoRow('Lama di lokasi', _durationText(duration)),
        if (routeTime != null) _buildInfoRow('Waktu tempuh rute', routeTime),
        if (difficulty != null) _buildInfoRow('Tingkat kesulitan', difficulty),
        if (elevation != null) _buildInfoRow('Elevasi', '$elevation mdpl'),
      ],
    );
  }

  String _durationText(int minutes) {
    if (minutes < 60) return '±$minutes mnt';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '±$hours jam' : '±$hours jam $rest mnt';
  }

  Widget _buildAboutCard(ExplorationDestination destination) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Destinasi',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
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
              color: context.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              key: const ValueKey('detail-sheet-read-more-link'),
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
                    color: context.brandColor,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isAboutExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: context.brandColor,
                ),
              ],
            ),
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
                    backgroundColor: context.pageBg,
                    textColor: context.textMuted,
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
        color: context.isDarkMode
            ? context.brandColor.withValues(alpha: 0.14)
            : AppColors.durationPastel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: context.brandColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aktifkan GPS presisi tinggi untuk check-in dan verifikasi misi saat tiba di lokasi.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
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

  Widget _buildStickyBottomBar(
    BuildContext context,
    ExplorationDestination destination,
  ) {
    final mission = ref.watch(destinationMissionProvider(destination));
    final stageInfo = ref.watch(destinationStageProvider(destination));
    final bool isAtLocation = stageInfo.isAtLocation;
    final bool isAtThisDestination = mission != null && isAtLocation;
    final isCheckedIn = ref.watch(
      isDestinationCheckedInProvider(destination.id),
    );
    final bool canCheckInNow = isAtLocation && !isCheckedIn;
    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final activeHere = activeMissionState.destination?.id == destination.id;
    final isMissionCompleted = stageInfo.stage == DestinationStage.missionDone;
    final isResuming = stageInfo.stage == DestinationStage.missionActive;
    final resumeLabel = activeHere
        ? 'Lanjutkan Misi (${activeMissionState.completedCount}/${activeMissionState.totalWaypoints} Waypoint)'
        : 'Lanjutkan Misi';
    final isMissionUnlocked =
        isAtThisDestination &&
        (isCheckedIn || isResuming || isMissionCompleted);
    final distanceText = HaversineDistanceCalculator.formatDistance(
      destination.distanceMeters ?? 0.0,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: context.cardBg,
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
                child: Material(
                         color: Colors.transparent,
                         child: InkWell(
                           borderRadius: BorderRadius.circular(12),
                           key: const ValueKey('detail-sheet-g5-route-button'),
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
              ),
              if (canCheckInNow) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      key: const ValueKey(
                        'detail-sheet-expanded-checkin-button',
                      ),
                      onTap: _isSubmittingCheckIn
                          ? null
                          : () => _submitCheckIn(context, destination),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.successGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSubmittingCheckIn)
                              const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cardWhite,
                                ),
                              )
                            else
                              const Icon(
                                Icons.where_to_vote_rounded,
                                size: 16,
                                color: AppColors.cardWhite,
                              ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _isSubmittingCheckIn
                                    ? 'Check-in...'
                                    : 'Check-in',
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
                ),
              ],
              if (mission != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                           color: Colors.transparent,
                           child: InkWell(
                             borderRadius: BorderRadius.circular(12),
                             key: const ValueKey('detail-sheet-g5-start-mission-button'),
                    onTap: isMissionUnlocked
                        ? () {
                            if (isMissionCompleted) {
                              _openFinishedOrRunning(
                                context,
                                destination,
                                stageInfo,
                                activeHere: activeHere,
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
                            : context.borderColor,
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
                                : context.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isMissionCompleted
                                  ? (ExplorationActiveMissionViewModel.canPracticeReplay
                                        ? 'Ulangi Misi'
                                        : 'Misi Tuntas')
                                  : (isResuming ? resumeLabel : 'Mulai Misi'),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isMissionUnlocked
                                    ? AppColors.cardWhite
                                    : context.textMuted,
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
                ),
              ],
            ],
          ),
          if (mission != null && !isMissionUnlocked) ...[
            const SizedBox(height: 6),
            Text(
              _missionLockedText(
                destination,
                distanceText,
                isAtThisDestination: isAtThisDestination,
              ),
              key: const ValueKey('detail-sheet-g5-mission-locked-helper'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: context.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroPlaceholder() {
    return Container(
      color: context.pageBg,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: context.textMuted,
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
