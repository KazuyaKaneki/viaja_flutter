import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_debug_overlay.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_dialogs.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_style_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_waypoint_list_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_proximity_provider.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ExplorationActiveMissionView extends ConsumerStatefulWidget {
  const ExplorationActiveMissionView({super.key});

  @override
  ConsumerState<ExplorationActiveMissionView> createState() =>
      _ExplorationActiveMissionViewState();
}

class _ExplorationActiveMissionViewState
    extends ConsumerState<ExplorationActiveMissionView> {
  static const double _minimizedSnap = 0.16;
  static const double _minSheetBodyHeight = 240;
  static const ScrollPhysics _sheetScrollPhysics =
      AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics());
  double _lastMapStackHeight = 640.0;
  double _lastBottomInset = 0.0;
  Timer? _countdownTimer;
  String? _timerText;
  bool _isTimeUpShown = false;
  bool _isMissionSheetOpen = true;
  late final DraggableScrollableController _sheetController;

  double _contentSnapFor(
    ExplorationActiveMissionState state,
    double availableHeight,
    double bottomInset,
  ) {
    if (availableHeight <= 0) return 0.54;
    final double contentHeightDp = switch (state.stage) {
      ExplorationActiveMissionStage.waypointVerified => 332.0,
      ExplorationActiveMissionStage.preparingRoute ||
      ExplorationActiveMissionStage.navigating ||
      ExplorationActiveMissionStage.nearWaypoint => 352.0,
    };
    return ((contentHeightDp + bottomInset) / availableHeight).clamp(
      0.42,
      0.80,
    );
  }

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
    _sheetController.addListener(_handleSheetChanged);
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _tickTimer(),
    );
  }

  void _handleSheetChanged() {
    if (!mounted) return;
    if (_sheetController.isAttached &&
        _sheetController.size <= 0.08 &&
        _isMissionSheetOpen) {
      setState(() {
        _isMissionSheetOpen = false;
      });
    }
  }

  @override
  void dispose() {
    _sheetController.removeListener(_handleSheetChanged);
    _sheetController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  /// Transitions sheet proximity visuals between navigating and nearWaypoint;
  /// verification always requires pressing Konfirmasi Tiba di Waypoint.
  void _syncArrivalWithGps(WaypointProximity proximity) {
    if (!mounted) return;
    final notifier = ref.read(
      explorationActiveMissionViewModelProvider.notifier,
    );
    final mission = ref.read(explorationActiveMissionViewModelProvider);
    final debugEnabled =
        ExplorationDebugConfig.isAvailable &&
        ref.read(explorationDebugProvider).isEnabled;
    if (mission.waypoints.isEmpty || mission.isVerifying) return;
    if (mission.stage == ExplorationActiveMissionStage.navigating &&
        proximity.inRange) {
      notifier.arriveAtCurrentWaypoint();
    } else if (mission.stage == ExplorationActiveMissionStage.nearWaypoint &&
        proximity.hasWalkedAway &&
        (debugEnabled || !DemoConfig.isDemoMenuVisible)) {
      notifier.setStage(ExplorationActiveMissionStage.navigating);
    }
  }

  /// Map tap on the waypoint: arrive only when the GPS says so.
  void _handleArriveTap() {
    final proximity = ref.read(waypointProximityProvider);
    if (proximity.inRange || DemoConfig.isDemoMenuVisible) {
      ref
          .read(explorationActiveMissionViewModelProvider.notifier)
          .arriveAtCurrentWaypoint();
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(proximity.reason ?? 'Belum dalam jangkauan waypoint.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<WaypointProximity>(waypointProximityProvider, (_, next) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _syncArrivalWithGps(next),
      );
    });
    ref.listen(explorationActiveMissionViewModelProvider, (previous, next) {
      if (previous?.stage != next.stage ||
          previous?.currentWaypointIndex != next.currentWaypointIndex) {
        if (!_isMissionSheetOpen) {
          setState(() {
            _isMissionSheetOpen = true;
          });
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_sheetController.isAttached) return;
          final targetSnap = _contentSnapFor(
            next,
            _lastMapStackHeight,
            _lastBottomInset,
          );
          _sheetController.jumpTo(targetSnap);
        });
      }
    });

    final state = ref.watch(explorationActiveMissionViewModelProvider);
    if (state.waypoints.isEmpty) {
      return Scaffold(
        backgroundColor: context.pageBg,
        appBar: AppBar(
          backgroundColor: AppColors.brandBlue,
          foregroundColor: AppColors.cardWhite,
          title: const Text('Misi Eksplorasi'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Belum ada waypoint aktif pada misi ini.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => AppNav.maybePop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final destinationName = state.destination?.name ?? 'Destinasi';
    final missionTitle = state.missionTitle ?? 'Misi $destinationName';
    final modeLabel = state.isPracticeReplay
        ? 'Mode Latihan · tanpa XP'
        : state.playMode == ExplorationMissionPlayMode.challenge
        ? 'Mode Tantangan'
        : 'Mode Santai';

    final userInitials = _resolveInitials(
      ref.watch(sessionProvider).value?.userName,
    );

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: IconButton(
          key: const ValueKey('active-mission-pause-button'),
          icon: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.pause_rounded,
              color: AppColors.cardWhite,
              size: 20,
            ),
          ),
          onPressed: _handlePause,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              missionTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              state.destination?.name.isNotEmpty == true
                  ? '$modeLabel · ${state.destination!.name}'
                  : modeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.brandBluePastel,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.cardWhite.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    userInitials,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildLiveProgressCard(state),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight =
                    constraints.maxHeight.isFinite && constraints.maxHeight > 0
                    ? constraints.maxHeight
                    : MediaQuery.sizeOf(context).height;
                final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
                _lastMapStackHeight = availableHeight;
                _lastBottomInset = bottomInset;
                final contentSnap = _contentSnapFor(
                  state,
                  availableHeight,
                  bottomInset,
                );
                final isWide = ResponsiveLayout.isTwoPaneWidth(
                  constraints.maxWidth,
                );
                final sidePanelWidth = ResponsiveLayout.sidePanelWidth(
                  constraints.maxWidth,
                );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: ExplorationMissionMap(
                        waypoints: state.waypoints,
                        currentWaypointIndex: state.currentWaypointIndex,
                        completedWaypointIds: state.completedWaypointIds,
                        onArriveWaypoint: _handleArriveTap,
                        onOpenWaypointList: _openWaypointListSheet,
                        onLayersTap: () =>
                            ExplorationMapStyleSheet.show(context),
                        onMapTap: (pos, point) {
                          if (_isMissionSheetOpen) {
                            setState(() {
                              _isMissionSheetOpen = false;
                            });
                          }
                        },
                      ),
                    ),
                    if (_isMissionSheetOpen)
                      if (isWide)
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: 16,
                          width: sidePanelWidth,
                          child: _buildDraggableMissionSheet(
                            state,
                            contentSnap: contentSnap,
                          ),
                        )
                      else
                        Positioned.fill(
                          child: _buildDraggableMissionSheet(
                            state,
                            contentSnap: contentSnap,
                          ),
                        )
                    else
                      _buildReopenSheetPill(state),
                    if (ExplorationDebugConfig.isAvailable)
                      Positioned(
                        top: 12,
                        left: (isWide && _isMissionSheetOpen)
                            ? sidePanelWidth + 28
                            : 12,
                        child: ExplorationDebugOverlay(
                          mode: ExplorationDebugModeContext.activeMission,
                          onOpenMissionCompleted: () {
                            AppNav.pushPage(
                              context,
                              AppRoutes.explorationMissionCompleted,
                              replace: true,
                              builder: (_) =>
                                  const ExplorationMissionCompletedView(),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getDisplayTimerText(ExplorationActiveMissionState state) =>
      ExplorationActiveMissionState.formatClock(
        state.remainingAt(ref.read(missionClockProvider)()),
      );

  /// Redraws the countdown each second and shows the time-up dialog once
  /// the challenge time runs out.
  void _tickTimer() {
    if (!mounted) return;
    final state = ref.read(explorationActiveMissionViewModelProvider);
    if (!state.hasTimer || state.isPaused) return;
    final text = _getDisplayTimerText(state);
    if (text != _timerText) setState(() => _timerText = text);
    final isTimeUp =
        state.finishedAt == null &&
        state.remainingAt(ref.read(missionClockProvider)()) == Duration.zero;
    if (isTimeUp && !_isTimeUpShown) {
      _isTimeUpShown = true;
      _handleTimeUp();
    }
  }

  Widget _buildLiveProgressCard(ExplorationActiveMissionState state) {
    final completedCount = state.completedCount;
    final totalWaypoints = state.totalWaypoints;
    final completionPercentage = state.completionPercentage;
    final hasTimer = state.hasTimer;
    final remainingTimer = _getDisplayTimerText(state);
    final isChallenge = state.playMode == ExplorationMissionPlayMode.challenge;

    return ResponsiveCenter(
      maxWidth: 1120,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.borderColor),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isChallenge
                        ? (context.isDarkMode
                              ? AppColors.badgeRed.withValues(alpha: 0.16)
                              : AppColors.errorRedPastel)
                        : (context.isDarkMode
                              ? context.brandColor.withValues(alpha: 0.16)
                              : AppColors.brandBluePastel),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isChallenge ? '● LIVE' : '● Santai',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isChallenge
                          ? AppColors.badgeRed
                          : (context.isDarkMode
                                ? context.brandColor
                                : AppColors.brandBlueDark),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (hasTimer)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const ValueKey('active-mission-timer-trigger'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: DemoConfig.isDemoMenuVisible
                          ? _handleTimeUp
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.subtleBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: context.borderLight),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 12,
                              color: context.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              remainingTimer,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                if (state.isPracticeReplay)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'LATIHAN · TANPA XP',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '⚡ +${state.currentWaypoint.xpReward} XP',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$completedCount/$totalWaypoints Waypoint',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  '$completionPercentage%',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.brandColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(totalWaypoints, (index) {
                final isDone = index < completedCount;
                final isCurrent = index == completedCount;
                final segColor = isDone
                    ? context.brandColor
                    : isCurrent
                    ? context.brandColor.withValues(alpha: 0.45)
                    : context.dividerColor;

                return Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: segColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraggableMissionSheet(
    ExplorationActiveMissionState state, {
    required double contentSnap,
  }) {
    final snapSizes = <double>[0.0, _minimizedSnap, contentSnap];

    return ViajaSheetEntrance(
      child: DraggableScrollableSheet(
        key: const ValueKey('active-mission-draggable-sheet'),
      controller: _sheetController,
      initialChildSize: contentSnap,
      minChildSize: 0.0,
      maxChildSize: contentSnap,
      snap: true,
      snapSizes: snapSizes,
      builder: (context, scrollController) {
        return ClippedSheetSurface(
          color: context.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowMedium,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
          child: SafeArea(
            top: false,
            child: AnimatedBuilder(
              animation: _sheetController,
              builder: (context, _) {
                final isMinimized =
                    _sheetController.isAttached &&
                    _sheetController.size <= 0.22 &&
                    _sheetController.size > 0.05;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRect(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final bodyHeight =
                                constraints.maxHeight < _minSheetBodyHeight
                                ? _minSheetBodyHeight
                                : constraints.maxHeight;
                            return OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: bodyHeight,
                              maxHeight: bodyHeight,
                              child: isMinimized
                                  ? _buildMinimizedSheetBody(
                                      state,
                                      scrollController,
                                      contentSnap: contentSnap,
                                    )
                                  : _buildStageSheetBody(
                                      state,
                                      scrollController,
                                    ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: isMinimized ? 62 : 28,
                      child: ExplorationSheetDragRegion(
                        key: const ValueKey('active-mission-sheet-drag-region'),
                        controller: _sheetController,
                        snapSizes: snapSizes,
                        maxSize: contentSnap,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ),
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        key: const ValueKey('active-mission-drag-handle'),
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: context.dividerColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Key _sheetScrollKey(ExplorationActiveMissionState state) {
    return ValueKey(
      'active-mission-sheet-scroll-${state.stage.name}-${state.currentWaypointIndex}',
    );
  }

  Widget _buildSheetScrollFrame(
    ExplorationActiveMissionState state, {
    required ScrollController? scrollController,
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: _sheetScrollKey(state),
            controller: scrollController,
            physics: _sheetScrollPhysics,
            padding: padding,
            child: child,
          ),
        ),
      ],
    );
  }

  Widget _buildMinimizedSheetBody(
    ExplorationActiveMissionState state,
    ScrollController scrollController, {
    required double contentSnap,
  }) {
    final currentWp = state.currentWaypoint;
    final isVerified =
        state.stage == ExplorationActiveMissionStage.waypointVerified;
    final isNear = state.stage == ExplorationActiveMissionStage.nearWaypoint;

    return _buildSheetScrollFrame(
      state,
      scrollController: scrollController,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                if (_sheetController.isAttached) {
                  _sheetController.animateTo(
                    contentSnap,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isVerified
                            ? (context.isDarkMode
                                  ? AppColors.successGreen.withValues(alpha: 0.16)
                                  : AppColors.successGreenPastel)
                            : (context.isDarkMode
                                  ? context.brandColor.withValues(alpha: 0.16)
                                  : AppColors.brandBluePastel),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isVerified
                            ? Icons.check_rounded
                            : isNear
                            ? Icons.my_location_rounded
                            : Icons.turn_left_rounded,
                        color: isVerified
                            ? AppColors.successGreen
                            : context.brandColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'WP #${currentWp.number} · ${currentWp.title}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            isNear
                                ? 'Dalam area konfirmasi (${currentWp.scanRadiusMeters} m)'
                                : isVerified
                                ? state.isPracticeReplay
                                      ? 'Selesai di mode latihan · tanpa XP'
                                      : 'Terkonfirmasi (+${currentWp.xpReward} XP)'
                                : '${currentWp.distanceText} · ${currentWp.durationText}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isVerified || isNear
                                  ? (context.isDarkMode
                                        ? const Color(0xFF4ADE80)
                                        : AppColors.successGreenDark)
                                  : context.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: context.textMuted,
                      size: 20,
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

  Widget _buildStageSheetBody(
    ExplorationActiveMissionState state,
    ScrollController scrollController,
  ) {
    switch (state.stage) {
      case ExplorationActiveMissionStage.preparingRoute:
      case ExplorationActiveMissionStage.navigating:
      case ExplorationActiveMissionStage.nearWaypoint:
        return _buildActiveWaypointSheet(
          state,
          scrollController: scrollController,
        );
      case ExplorationActiveMissionStage.waypointVerified:
        return _buildWaypointVerifiedSheet(
          state,
          scrollController: scrollController,
        );
    }
  }

  String _resolveInitials(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VJ';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _confirmWaypointArrival() async {
    final notifier = ref.read(
      explorationActiveMissionViewModelProvider.notifier,
    );
    final error = await notifier.confirmCurrentWaypointArrival();
    if (!mounted || error == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          error,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        backgroundColor: AppColors.badgeRed,
      ),
    );
  }

  void _showWaypointHintDialog(ExplorationWaypointTask waypoint) {
    showViajaDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Petunjuk Waypoint #${waypoint.number}',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: dialogContext.textPrimary,
            ),
          ),
          content: ConstrainedBox(
            constraints: ResponsiveLayout.dialogConstraints(
              dialogContext,
              maxWidth: 460,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  waypoint.targetSubtitle.isNotEmpty
                      ? waypoint.targetSubtitle
                      : waypoint.listDescription,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: dialogContext.textSecondary,
                    height: 1.45,
                  ),
                ),
                if (waypoint.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: dialogContext.pageBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: dialogContext.borderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: dialogContext.brandColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Patokan: ${waypoint.subtitle}',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: dialogContext.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => AppNav.pop(dialogContext),
              child: Text(
                'Tutup',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReopenSheetPill(ExplorationActiveMissionState state) {
    final currentWp = state.currentWaypoint;
    final isWide = ResponsiveLayout.isTwoPane(context);
    final panelWidth = ResponsiveLayout.sidePanelWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Positioned(
      left: isWide ? 16 : 24,
      right: isWide ? null : 24,
      bottom: 24,
      width: isWide ? panelWidth : null,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          key: const ValueKey('reopen-mission-sheet-pill'),
          onTap: () {
            setState(() {
              _isMissionSheetOpen = true;
            });
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.brandBlue,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'Lihat Waypoint #${currentWp.number}: ${currentWp.title} ^',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: AppColors.cardWhite,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveWaypointSheet(
    ExplorationActiveMissionState state, {
    ScrollController? scrollController,
  }) {
    final currentWp = state.currentWaypoint;
    final proximity = ref.watch(waypointProximityProvider);
    final locationState = ref.watch(userLocationProvider);
    final canConfirm = !state.isVerifying && proximity.inRange;
    final inArea = proximity.inRange;
    final distanceMeters = proximity.distanceMeters;
    final distanceLabel = distanceMeters != null
        ? HaversineDistanceCalculator.formatDistance(distanceMeters)
        : (currentWp.distanceText.isNotEmpty ? currentWp.distanceText : '-- m');
    final gpsAcc = locationState.effectiveFix.accuracyMeters?.round() ?? 5;
    final wpCode = currentWp.number.toString().padLeft(2, '0');
    final radius = currentWp.scanRadiusMeters <= 0
        ? 50
        : currentWp.scanRadiusMeters;
    final double barFactor = inArea
        ? 0.85
        : distanceMeters == null
        ? 0.12
        : (radius / distanceMeters.clamp(radius, radius * 6)).clamp(0.12, 0.72);

    return _buildSheetScrollFrame(
      state,
      scrollController: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDragHandle(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'WP',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBluePastel,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      wpCode,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.cardWhite,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'TITIK ${currentWp.number} DARI ${state.totalWaypoints}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: context.brandColor,
                            letterSpacing: 0.4,
                          ),
                        ),
                        if (currentWp.isLastWaypoint)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber.withValues(alpha: 0.16)
                                  : AppColors.rewardAmberPastel,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'TERAKHIR',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber
                                    : AppColors.rewardAmberText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentWp.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: inArea
                      ? (context.isDarkMode
                            ? AppColors.successGreen.withValues(alpha: 0.16)
                            : AppColors.successGreenPastel)
                      : (context.isDarkMode
                            ? context.brandColor.withValues(alpha: 0.16)
                            : AppColors.brandBluePastel),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: inArea
                        ? AppColors.successGreen.withValues(alpha: 0.45)
                        : context.brandColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      distanceLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: inArea
                            ? (context.isDarkMode
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successGreenDark)
                            : (context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.brandBlueDark),
                      ),
                    ),
                    Text(
                      'GPS ±${gpsAcc}m',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: inArea
                            ? (context.isDarkMode
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successGreenText)
                            : context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.pageBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: inArea
                            ? AppColors.successGreen
                            : context.brandColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        inArea
                            ? 'Dalam area konfirmasi'
                            : 'Dekati titik waypoint',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: inArea
                              ? (context.isDarkMode
                                    ? const Color(0xFF4ADE80)
                                    : AppColors.successGreenDark)
                              : context.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'Radius $radius m',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 8,
                    width: double.infinity,
                    color: context.dividerColor,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: barFactor,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: inArea
                              ? AppColors.successGreen
                              : context.brandColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Patokan: ${currentWp.subtitle}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              key: const ValueKey('confirm-waypoint-arrival-button'),
              onPressed: canConfirm ? _confirmWaypointArrival : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successGreen,
                disabledBackgroundColor: context.dividerColor,
                foregroundColor: AppColors.cardWhite,
                disabledForegroundColor: context.textMuted,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (state.isVerifying) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Mengonfirmasi lokasi...',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ] else ...[
                    Icon(
                      inArea ? Icons.verified_outlined : Icons.near_me_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        inArea
                            ? 'Konfirmasi Tiba di Waypoint'
                            : 'Masuk Radius $radius m ($distanceLabel lagi)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: _openWaypointListSheet,
                    icon: Icon(
                      Icons.format_list_bulleted_rounded,
                      size: 16,
                      color: context.textPrimary,
                    ),
                    label: Text(
                      'Daftar (${state.completedCount}/${state.totalWaypoints})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.pageBg,
                      side: BorderSide(color: context.borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _showWaypointHintDialog(currentWp),
                    icon: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberDark,
                    ),
                    label: Text(
                      'Petunjuk',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.pageBg,
                      side: BorderSide(color: context.borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaypointVerifiedSheet(
    ExplorationActiveMissionState state, {
    ScrollController? scrollController,
  }) {
    final currentWp = state.currentWaypoint;
    final isLastWaypoint = currentWp.isLastWaypoint;
    final nextWpNumber = currentWp.number + 1;
    final trailBadge = MissionBadgeCatalog.forMission(
      missionId: state.serverMissionId != null
          ? 'srv-mission-${state.serverMissionId}'
          : (state.destination?.mission?.id ?? ''),
      title: state.missionTitle ?? state.destination?.name ?? 'Misi',
      xpReward: currentWp.xpReward,
    );

    return _buildSheetScrollFrame(
      state,
      scrollController: scrollController,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? AppColors.successGreen.withValues(alpha: 0.16)
                  : AppColors.successGreenPastel,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Center(
                  child: Container(
                    key: const ValueKey('active-mission-drag-handle'),
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(top: 8, bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.successGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 26,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Waypoint #${currentWp.number} Tuntas!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            'GPS · ${currentWp.verifiedLocationSubtitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: context.isDarkMode
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successGreenDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: context.isDarkMode
                              ? AppColors.rewardAmber.withValues(alpha: 0.35)
                              : AppColors.rewardAmberBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 13,
                            color: context.isDarkMode
                                ? AppColors.rewardAmber
                                : AppColors.rewardAmberDark,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            state.isPracticeReplay
                                ? 'Latihan'
                                : '+${currentWp.xpReward} XP',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber
                                  : AppColors.rewardAmberDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.pageBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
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
                          Expanded(
                            child: Container(
                              height: 4,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successGreen,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          if (isLastWaypoint)
                            MissionBadgeMedallion(
                              badge: trailBadge,
                              size: 36,
                              ringColor: context.cardBg,
                            )
                          else
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: context.isDarkMode
                                    ? context.brandColor.withValues(alpha: 0.16)
                                    : AppColors.brandBluePastel,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: context.brandColor,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '#$nextWpNumber',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: context.isDarkMode
                                      ? context.brandColor
                                      : AppColors.brandBlueDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isLastWaypoint
                                  ? 'Semua titik selesai (${state.completedCount}/${state.totalWaypoints})'
                                  : 'Menuju Waypoint #$nextWpNumber',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          if (isLastWaypoint && !state.isPracticeReplay)
                            Text(
                              state.completionBonusXp > 0
                                  ? 'Bonus +${state.completionBonusXp} XP siap diklaim'
                                  : 'Cap paspor siap dicetak',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? context.brandColor
                                    : AppColors.brandBlueDark,
                              ),
                            )
                          else if (!isLastWaypoint)
                            Text(
                              currentWp.nextPreviewText,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: context.isDarkMode
                                    ? context.brandColor
                                    : AppColors.brandBlueDark,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (!isLastWaypoint) ...[
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const ValueKey('next-waypoint-button'),
                      onPressed: () {
                        ref
                            .read(
                              explorationActiveMissionViewModelProvider
                                  .notifier,
                            )
                            .advanceToNextWaypoint();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Lanjut ke Waypoint #$nextWpNumber →',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        key: const ValueKey('sheet-daftar-waypoint-button'),
                        onPressed: _openWaypointListSheet,
                        child: Text(
                          'Daftar Waypoint',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                          ),
                        ),
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.borderLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('sheet-jeda-misi-button'),
                        onPressed: _handlePause,
                        child: Text(
                          'Jeda Misi',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('finish-mission-button'),
                      onPressed: () {
                        AppNav.pushPage(
                          context,
                          AppRoutes.explorationMissionCompleted,
                          replace: true,
                          builder: (_) =>
                              const ExplorationMissionCompletedView(),
                        );
                      },
                      icon: const Icon(Icons.flag_rounded, size: 18),
                      label: Text(
                        state.isPracticeReplay
                            ? 'Selesaikan Latihan'
                            : 'Selesaikan Misi & Cetak Cap',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandBlue,
                        foregroundColor: AppColors.cardWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handlePause() {
    ref.read(explorationActiveMissionViewModelProvider.notifier).pauseMission();

    showExplorationPauseMissionDialog(
      context,
      onResume: () {
        ref
            .read(explorationActiveMissionViewModelProvider.notifier)
            .resumeMission();
      },
      onSaveAndExit: () {
        ref
            .read(explorationActiveMissionViewModelProvider.notifier)
            .pauseAndSaveMission();
        AppNav.pop(context);
      },
      onCancelMission: _handleCancelMission,
    );
  }

  void _handleCancelMission() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    showExplorationCancelMissionDialog(
      context,
      completedCount: state.completedCount,
      totalCount: state.totalWaypoints,
      earnedXp: state.earnedWaypointXp,
      onConfirmCancel: () {
        ref
            .read(explorationActiveMissionViewModelProvider.notifier)
            .cancelMission();
        AppNav.pop(context);
      },
    );
  }

  void _handleTimeUp() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    showExplorationTimeUpDialog(
      context,
      waypointNumber: state.currentWaypoint.number,
      onContinueWithoutTimer: () {
        ref
            .read(explorationActiveMissionViewModelProvider.notifier)
            .continueWithoutTimer();
      },
      onExitMission: () {
        AppNav.pop(context);
      },
    );
  }

  void _openWaypointListSheet() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      constraints: ResponsiveLayout.sheetConstraints(context),
      builder: (sheetContext) {
        return ExplorationWaypointListSheet(
          waypoints: state.waypoints,
          currentWaypointIndex: state.currentWaypointIndex,
          completedWaypointIds: state.completedWaypointIds,
          placeName: state.destination?.name,
          onNavigateToActive: () {
            if (!mounted) return;
            setState(() => _isMissionSheetOpen = true);
            if (_sheetController.isAttached) {
              _sheetController.animateTo(
                0.45,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
              );
            }
          },
        );
      },
    );
  }
}
