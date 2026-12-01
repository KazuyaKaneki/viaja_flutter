import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_borobudur_schematic_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_debug_overlay.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_dialogs.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_waypoint_list_sheet.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_proximity_provider.dart';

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
  Timer? _preparingRouteTimer;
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
    if (availableHeight <= 0) return 0.68;
    final double contentHeightDp = switch (state.stage) {
      ExplorationActiveMissionStage.preparingRoute => 326.0,
      ExplorationActiveMissionStage.navigating => 326.0,
      ExplorationActiveMissionStage.nearWaypoint => 516.0,
      ExplorationActiveMissionStage.waypointVerified =>
        state.currentWaypoint.isLastWaypoint ? 420.0 : 508.0,
    };
    return ((contentHeightDp + bottomInset) / availableHeight).clamp(0.44, 0.84);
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startPreparingRouteTimerIfNeeded();
    });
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

  void _startPreparingRouteTimerIfNeeded() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    if (state.stage == ExplorationActiveMissionStage.preparingRoute) {
      _preparingRouteTimer?.cancel();
      _preparingRouteTimer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        final currentState = ref.read(
          explorationActiveMissionViewModelProvider,
        );
        if (currentState.stage ==
            ExplorationActiveMissionStage.preparingRoute) {
          ref
              .read(explorationActiveMissionViewModelProvider.notifier)
              .skipPreparingRoute();
        }
      });
    }
  }

  @override
  void dispose() {
    _sheetController.removeListener(_handleSheetChanged);
    _sheetController.dispose();
    _preparingRouteTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  /// The user reached (or left) the waypoint by GPS. Debug builds with the
  /// demo menu keep the map tap as a way to test without walking.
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
      // A waypoint that only asks for presence is done on arrival.
      if (mission.currentWaypoint.isGpsOnly) {
        if (debugEnabled) {
          notifier.debugSkipCurrentWaypoint();
        } else {
          notifier.verifyCurrentWaypointOnServer('CHECKIN');
        }
      }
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
    final destinationName =
        state.destination?.name.replaceFirst('Candi ', '') ?? 'Destinasi';
    final missionTitle = state.missionTitle ?? 'Misi $destinationName';
    final modeLabel = state.isPracticeReplay
        ? 'Mode Latihan · tanpa XP'
        : state.playMode == ExplorationMissionPlayMode.challenge
        ? 'Mode Tantangan'
        : 'Mode Santai';

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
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
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              state.isPracticeReplay
                  ? modeLabel
                  : state.stage == ExplorationActiveMissionStage.waypointVerified
                  ? 'Jejak Nusantara · Babak 02'
                  : modeLabel,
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
                    'AP',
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
                return Stack(
                  children: [
                    Positioned.fill(
                      child: ExplorationBorobudurSchematicMap(
                        waypoints: state.waypoints,
                        currentWaypointIndex: state.currentWaypointIndex,
                        completedWaypointIds: state.completedWaypointIds,
                        onArriveWaypoint: _handleArriveTap,
                        onOpenWaypointList: _openWaypointListSheet,
                        onMapTap: (pos, point) {
                          if (_isMissionSheetOpen) {
                            setState(() {
                              _isMissionSheetOpen = false;
                            });
                          }
                        },
                      ),
                    ),
                    if (state.stage == ExplorationActiveMissionStage.preparingRoute)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildPreparingRouteSheet(state),
                      )
                    else if (_isMissionSheetOpen)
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
                        left: 12,
                        child: ExplorationDebugOverlay(
                          mode: ExplorationDebugModeContext.activeMission,
                          onOpenMissionCompleted: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ExplorationMissionCompletedView(),
                              ),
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

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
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
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isChallenge
                      ? AppColors.errorRedPastel
                      : AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isChallenge ? '● LIVE' : '● Santai',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isChallenge
                        ? AppColors.badgeRed
                        : AppColors.brandBlueDark,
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
                    onTap: _handleTimeUp,
                    child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.slateDivider,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.slateBorderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 12,
                          color: AppColors.slateTextDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          remainingTimer,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              const Spacer(),
              if (state.stage == ExplorationActiveMissionStage.preparingRoute)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$totalWaypoints waypoint',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlueDark,
                    ),
                  ),
                )
              else if (state.isPracticeReplay)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'LATIHAN · TANPA XP',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandBlueDark,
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
                    color: AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '⚡ +${state.currentWaypoint.xpReward} XP',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rewardAmberText,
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
                  color: AppColors.slateTextDark,
                ),
              ),
              Text(
                '$completionPercentage%',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlue,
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
                  ? AppColors.brandBlue
                  : isCurrent
                  ? AppColors.brandBlue.withValues(alpha: 0.45)
                  : AppColors.slateDivider;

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
    );
  }

  Widget _buildDraggableMissionSheet(
    ExplorationActiveMissionState state, {
    required double contentSnap,
  }) {
    final snapSizes = <double>[0.0, _minimizedSnap, contentSnap];

    return DraggableScrollableSheet(
      key: const ValueKey('active-mission-draggable-sheet'),
      controller: _sheetController,
      initialChildSize: contentSnap,
      minChildSize: 0.0,
      maxChildSize: contentSnap,
      snap: true,
      snapSizes: snapSizes,
      builder: (context, scrollController) {
        return ClippedSheetSurface(
          color: AppColors.cardWhite,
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
          color: AppColors.slateDivider,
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
                          ? AppColors.successGreenPastel
                          : AppColors.brandBluePastel,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isVerified
                          ? Icons.check_rounded
                          : isNear
                          ? Icons.qr_code_scanner_rounded
                          : Icons.turn_left_rounded,
                      color: isVerified
                          ? AppColors.successGreen
                          : AppColors.brandBlue,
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
                            color: AppColors.slateTextDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          isNear
                              ? '● Dalam jangkauan scan (${currentWp.scanRadiusMeters} m)'
                              : isVerified
                              ? state.isPracticeReplay
                                    ? 'Selesai di mode latihan · tanpa XP'
                                    : 'Terverifikasi (+${currentWp.xpReward} XP)'
                              : '${currentWp.distanceText} · ${currentWp.durationText}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isVerified
                                ? AppColors.successGreenDark
                                : isNear
                                ? AppColors.successGreenDark
                                : AppColors.slateTextMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: AppColors.slateTextMuted,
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
        return const SizedBox.shrink();
      case ExplorationActiveMissionStage.navigating:
        return _buildNavigatingSheet(state, scrollController: scrollController);
      case ExplorationActiveMissionStage.nearWaypoint:
        return _buildNearWaypointSheet(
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

  Widget _buildReopenSheetPill(ExplorationActiveMissionState state) {
    final currentWp = state.currentWaypoint;

    return Positioned(
      left: 24,
      right: 24,
      bottom: 24,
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

  Widget _buildPreparingRouteSheet(ExplorationActiveMissionState state) {
    final currentWp = state.currentWaypoint;

    return ClippedSheetSurface(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      color: AppColors.cardWhite,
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
        child: Row(
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                value: 0.75,
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandBlue),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Misi dimulai! Menyiapkan rute...',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    'Menuju WP #${currentWp.number} · ${currentWp.title}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              key: const ValueKey('skip-preparing-route-button'),
              onPressed: () {
                ref
                    .read(explorationActiveMissionViewModelProvider.notifier)
                    .skipPreparingRoute();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBluePastel,
                foregroundColor: AppColors.brandBlueDark,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Lewati',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigatingSheet(
    ExplorationActiveMissionState state, {
    ScrollController? scrollController,
  }) {
    final currentWp = state.currentWaypoint;

    return _buildSheetScrollFrame(
      state,
      scrollController: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildDragHandle(),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.brandBluePastel,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.turn_left_rounded,
                  color: AppColors.brandBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentWp.instructionTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      currentWp.instructionSubtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currentWp.distanceText,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    currentWp.durationText,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.slateBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.missionPurplePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'WAYPOINT #${currentWp.number}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.missionPurpleText,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Radius scan ${currentWp.scanRadiusMeters} m',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlueDark,
                  ),
                ),
              ),
              if (currentWp.isLastWaypoint) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorRedPastel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'TITIK TERAKHIR',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.badgeRed,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currentWp.title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            currentWp.subtitle,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.slateTextMuted,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 16,
                  color: AppColors.brandBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    currentWp.autoOpenHint,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _openWaypointListSheet,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slateBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.format_list_bulleted_rounded,
                        size: 16,
                        color: AppColors.slateTextDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Daftar Waypoint',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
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
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Ikuti arah panah di peta menuju ${currentWp.title}',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slateBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: AppColors.rewardAmberDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Petunjuk',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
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
    );
  }

  Widget _buildNearWaypointSheet(
    ExplorationActiveMissionState state, {
    ScrollController? scrollController,
  }) {
    final currentWp = state.currentWaypoint;
    final completedCount = state.completedCount;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: _sheetScrollKey(state),
            controller: scrollController,
            physics: _sheetScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDragHandle(),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.missionPurplePastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'WAYPOINT #${currentWp.number}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.missionPurpleText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successGreenPastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '● ${currentWp.nearDistanceMeters} Meter',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.successGreenText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successGreenPastel,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Dalam jangkauan scan (radius ${currentWp.scanRadiusMeters} m)',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.successGreenText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildMiniIndicatorItem(
                      icon: Icons.timer_outlined,
                      label: currentWp.durationText.isNotEmpty
                          ? currentWp.durationText
                          : '~${currentWp.estimatedMinutes} Menit',
                      color: AppColors.brandBlueDark,
                      bgColor: AppColors.brandBluePastel,
                    ),
                    if (state.destination?.mission?.difficulty.isNotEmpty ==
                        true) ...[
                      const SizedBox(width: 6),
                      _buildMiniIndicatorItem(
                        icon: Icons.speed_rounded,
                        label: state.destination!.mission!.difficulty,
                        color: AppColors.successGreenText,
                        bgColor: AppColors.successGreenPastel,
                      ),
                    ],
                    const SizedBox(width: 6),
                    _buildMiniIndicatorItem(
                      icon: Icons.bolt_rounded,
                      label: state.isPracticeReplay
                          ? 'Mode Latihan'
                          : '+${currentWp.xpReward} XP',
                      color: AppColors.missionPurpleText,
                      bgColor: AppColors.missionPurplePastel,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.rewardAmberBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.rewardAmberDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pastikan plakat terbaca jelas di dalam bingkai.',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.rewardAmberText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.pageBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.slateBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TARGET IDENTIFIKASI',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentWp.targetTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateTextDark,
                        ),
                      ),
                      Text(
                        currentWp.targetSubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pageBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.slateBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: AppColors.socialPink,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'STEMPEL PASPOR',
                                    style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateTextMuted,
                                    ),
                                  ),
                                  Text(
                                    '${completedCount + 1}/${state.totalWaypoints} stempel',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateTextDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pageBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.slateBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.speed_rounded,
                              size: 16,
                              color: AppColors.successGreen,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AKURASI GPS',
                                    style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateTextMuted,
                                    ),
                                  ),
                                  Text(
                                    'Tinggi (±3 m)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slateTextDark,
                                    ),
                                  ),
                                ],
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
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.cardWhite,
            border: Border(top: BorderSide(color: AppColors.slateBorderLight)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  key: const ValueKey('scan-qr-plakat-button'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ExplorationWaypointVerificationView(
                          waypoint: currentWp,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        currentWp.isPhotoCheck
                            ? Icons.photo_camera_rounded
                            : currentWp.isGpsOnly
                            ? Icons.my_location_rounded
                            : Icons.qr_code_scanner_rounded,
                        size: 18,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          currentWp.isPhotoCheck
                              ? 'Foto Objek'
                              : currentWp.isGpsOnly
                              ? 'Check-in'
                              : 'Scan QR Plakat',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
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
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Arahkan kamera ke plakat batu di sekitar ${currentWp.title}',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slateBorder),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: AppColors.rewardAmberDark,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Petunjuk',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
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
        ),
      ],
    );
  }

  Widget _buildMiniIndicatorItem({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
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

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: _sheetScrollKey(state),
            controller: scrollController,
            physics: _sheetScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDragHandle(),
                Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.successGreenPastel,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 32,
                      color: AppColors.successGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Waypoint #${currentWp.number} Terverifikasi!',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: currentWp.number == 1
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandBluePastel,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                currentWp.isGpsOnly
                                    ? 'Lokasi terverifikasi'
                                    : (currentWp.isPhotoCheck
                                          ? 'Foto terverifikasi'
                                          : 'Kode terverifikasi'),
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandBlueDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                currentWp.verifiedLocationSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.slateTextMuted,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Text(
                          currentWp.verifiedLocationSubtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                _buildVerifiedMetricsRow(state, currentWp),
                const SizedBox(height: 12),
                _buildNextPreviewCard(currentWp, isLastWaypoint),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.cardWhite,
            border: Border(top: BorderSide(color: AppColors.slateBorderLight)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isLastWaypoint) ...[
                ElevatedButton(
                  key: const ValueKey('next-waypoint-button'),
                  onPressed: () {
                    ref
                        .read(
                          explorationActiveMissionViewModelProvider.notifier,
                        )
                        .advanceToNextWaypoint();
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
                    'Lanjut ke Waypoint #$nextWpNumber →',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: TextButton(
                        key: const ValueKey('sheet-daftar-waypoint-button'),
                        onPressed: _openWaypointListSheet,
                        child: Text(
                          'Daftar Waypoint',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlueDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.slateBorderLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: TextButton(
                        key: const ValueKey('sheet-jeda-misi-button'),
                        onPressed: _handlePause,
                        child: Text(
                          'Jeda Misi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                ElevatedButton(
                  key: const ValueKey('finish-mission-button'),
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const ExplorationMissionCompletedView(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.rewardAmberDark,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '🏆 Selesaikan Misi',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedMetricsRow(
    ExplorationActiveMissionState state,
    ExplorationWaypointTask currentWp,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildVerifiedMetricCard(
            icon: Icons.bolt_rounded,
            iconColor: AppColors.rewardAmberDark,
            value: state.isPracticeReplay
                ? 'Latihan'
                : '+${currentWp.xpReward} XP',
            valueColor: AppColors.rewardAmberDark,
            label: state.isPracticeReplay ? 'Tanpa XP' : 'Reward waypoint',
          ),
          const SizedBox(width: 8),
          _buildVerifiedMetricCard(
            icon: Icons.flag_rounded,
            iconColor: AppColors.brandBlueDark,
            value: '${state.completedCount}/${state.totalWaypoints}',
            valueColor: AppColors.brandBlueDark,
            label: 'Waypoint',
          ),
          const SizedBox(width: 8),
          _buildVerifiedMetricCard(
            icon: Icons.stars_rounded,
            iconColor: AppColors.slateTextDark,
            value: '${state.earnedWaypointXp} XP',
            valueColor: AppColors.slateTextDark,
            label: currentWp.isLastWaypoint ? 'Total waypoint' : 'Total misi',
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedMetricCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slateBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: iconColor),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                color: AppColors.slateTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextPreviewCard(
    ExplorationWaypointTask currentWp,
    bool isLastWaypoint,
  ) {
    if (!isLastWaypoint) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.missionPurplePastel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.missionPurple.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.missionPurple.withValues(alpha: 0.3),
                ),
              ),
              child: const Icon(
                Icons.directions_walk_rounded,
                size: 20,
                color: AppColors.missionPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentWp.nextPreviewText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.missionPurpleText,
                    ),
                  ),
                  Text(
                    currentWp.nextDistanceDurationText,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.missionPurpleText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.successGreenPastel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.successGreen),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 22,
                color: AppColors.rewardAmberDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Semua waypoint selesai!',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.successGreenText,
                    ),
                  ),
                  Text(
                    'Selesaikan misi untuk klaim hadiah',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.successGreenText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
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
        Navigator.of(context).pop();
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
        Navigator.of(context).pop();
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
        Navigator.of(context).pop();
      },
    );
  }

  void _openWaypointListSheet() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) {
        return ExplorationWaypointListSheet(
          waypoints: state.waypoints,
          currentWaypointIndex: state.currentWaypointIndex,
          completedWaypointIds: state.completedWaypointIds,
          placeName: state.destination?.name,
          onNavigateToActive: () {},
        );
      },
    );
  }
}
