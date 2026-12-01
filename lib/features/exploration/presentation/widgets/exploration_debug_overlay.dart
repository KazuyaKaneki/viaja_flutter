import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_proximity_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';

enum ExplorationDebugModeContext { mainMap, activeMission }

class ExplorationDebugOverlay extends ConsumerWidget {
  final ExplorationDebugModeContext mode;
  final ValueChanged<LatLng>? onMoveMap;
  final VoidCallback? onOpenMissionCompleted;

  const ExplorationDebugOverlay({
    super.key,
    required this.mode,
    this.onMoveMap,
    this.onOpenMissionCompleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ExplorationDebugConfig.isAvailable) {
      return const SizedBox.shrink();
    }

    final debugState = ref.watch(explorationDebugProvider);
    final debugNotifier = ref.read(explorationDebugProvider.notifier);

    if (!debugState.isPanelExpanded) {
      return _buildCollapsedPill(debugState, debugNotifier);
    }

    final userLocation = ref.watch(userLocationProvider);
    final effectivePos = userLocation.effectiveFix.latLng;
    final explorationState = ref.watch(explorationViewModelProvider);
    final missionState = ref.watch(explorationActiveMissionViewModelProvider);
    final missionNotifier = ref.read(
      explorationActiveMissionViewModelProvider.notifier,
    );
    final proximity = mode == ExplorationDebugModeContext.activeMission
        ? ref.watch(waypointProximityProvider)
        : null;

    final selectedDestination = explorationState.selectedDestination;
    final fallbackTarget =
        selectedDestination ??
        explorationState.destinations
            .where((d) => d.mission != null)
            .firstOrNull ??
        explorationState.destinations.firstOrNull;

    final checkInTarget = selectedDestination == null
        ? null
        : CheckInTarget.of(
            selectedDestination,
            ref.watch(destinationDirectoryProvider),
          );
    final destinationDistance = checkInTarget?.distanceFrom(effectivePos);
    final isDestinationInRadius =
        destinationDistance != null &&
        checkInTarget != null &&
        destinationDistance <= checkInTarget.radiusMeters;

    final sourceLabel = userLocation.isDemo
        ? 'SIMULASI'
        : (userLocation.fix?.isLive ?? false)
        ? 'GPS ASLI'
        : 'FALLBACK';

    return Material(
      key: const ValueKey('exploration-debug-panel'),
      color: AppColors.navyDarkText.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(16),
      elevation: 8,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300, maxHeight: 380),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: debugState.isEnabled
                  ? AppColors.brandBlue.withValues(alpha: 0.7)
                  : AppColors.slateTextMedium.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPanelHeader(debugState, debugNotifier),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTelemetryCard(
                        effectivePos: effectivePos,
                        sourceLabel: sourceLabel,
                        isDemo: userLocation.isDemo,
                        selectedDestination: selectedDestination,
                        destinationDistance: destinationDistance,
                        checkInRadiusMeters: checkInTarget?.radiusMeters,
                        isDestinationInRadius: isDestinationInRadius,
                        missionWaypoints: missionState.waypoints,
                        currentWaypoint: missionState.waypoints.isEmpty
                            ? null
                            : missionState.currentWaypoint,
                        missionStage: missionState.stage,
                        proximity: proximity,
                      ),
                      if (debugState.isEnabled) ...[
                        const SizedBox(height: 10),
                        _buildSwitchRow(
                          key: const ValueKey(
                            'exploration-debug-tap-move-switch',
                          ),
                          label: 'Ketuk peta untuk pindah',
                          value: debugState.tapToMoveEnabled,
                          onChanged: debugNotifier.setTapToMove,
                        ),
                        const SizedBox(height: 8),
                        _buildStepSelector(debugState, debugNotifier),
                        const SizedBox(height: 8),
                        _buildDPad(debugState, debugNotifier),
                        const SizedBox(height: 10),
                        _buildLocationQuickActions(
                          ref: ref,
                          debugNotifier: debugNotifier,
                          selectedDestination: selectedDestination,
                          fallbackTarget: fallbackTarget,
                          destinations: explorationState.destinations,
                          currentWaypoint: missionState.waypoints.isEmpty
                              ? null
                              : missionState.currentWaypoint,
                        ),
                        if (mode == ExplorationDebugModeContext.activeMission &&
                            missionState.waypoints.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _buildMissionActions(
                            debugState: debugState,
                            debugNotifier: debugNotifier,
                            missionState: missionState,
                            missionNotifier: missionNotifier,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsedPill(
    ExplorationDebugState debugState,
    ExplorationDebugNotifier debugNotifier,
  ) {
    return Material(
      key: const ValueKey('exploration-debug-toggle-button'),
      color: AppColors.navyDarkText.withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(20),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: debugNotifier.togglePanel,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: debugState.isEnabled
                  ? AppColors.successGreen
                  : AppColors.slateTextLight.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bug_report_rounded,
                size: 14,
                color: debugState.isEnabled
                    ? AppColors.successGreen
                    : AppColors.rewardAmber,
              ),
              const SizedBox(width: 5),
              Text(
                debugState.isEnabled ? 'DEBUG ON' : 'DEBUG',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
              if (debugState.isEnabled) ...[
                const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.successGreen,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanelHeader(
    ExplorationDebugState debugState,
    ExplorationDebugNotifier debugNotifier,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 6),
      child: Row(
        children: [
          const Icon(
            Icons.bug_report_rounded,
            size: 16,
            color: AppColors.rewardAmber,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Debug Explorasi',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Transform.scale(
            scale: 0.78,
            child: Switch(
              key: const ValueKey('exploration-debug-master-switch'),
              value: debugState.isEnabled,
              activeThumbColor: AppColors.cardWhite,
              activeTrackColor: AppColors.successGreen,
              onChanged: debugNotifier.setEnabled,
            ),
          ),
          IconButton(
            key: const ValueKey('exploration-debug-collapse-button'),
            tooltip: 'Tutup panel debug',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.slateBorder,
            ),
            onPressed: () => debugNotifier.setPanelExpanded(false),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryCard({
    required LatLng effectivePos,
    required String sourceLabel,
    required bool isDemo,
    required ExplorationDestination? selectedDestination,
    required double? destinationDistance,
    required int? checkInRadiusMeters,
    required bool isDestinationInRadius,
    required List<ExplorationWaypointTask> missionWaypoints,
    required ExplorationWaypointTask? currentWaypoint,
    required ExplorationActiveMissionStage missionStage,
    required WaypointProximity? proximity,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${effectivePos.latitude.toStringAsFixed(5)}, '
                  '${effectivePos.longitude.toStringAsFixed(5)}',
                  style: GoogleFonts.robotoMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
              _statusBadge(
                label: sourceLabel,
                bg: isDemo
                    ? AppColors.missionPurple.withValues(alpha: 0.35)
                    : AppColors.brandBlue.withValues(alpha: 0.35),
                fg: AppColors.cardWhite,
              ),
            ],
          ),
          if (mode == ExplorationDebugModeContext.mainMap &&
              selectedDestination != null &&
              destinationDistance != null &&
              checkInRadiusMeters != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${selectedDestination.name} · '
                    '${HaversineDistanceCalculator.formatDistance(destinationDistance)} / '
                    '$checkInRadiusMeters m',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.slateBorder,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                _statusBadge(
                  label: isDestinationInRadius ? 'IN RADIUS' : 'OUT',
                  bg: isDestinationInRadius
                      ? AppColors.successGreen
                      : AppColors.rewardAmberDark,
                  fg: AppColors.cardWhite,
                ),
              ],
            ),
          ],
          if (mode == ExplorationDebugModeContext.activeMission &&
              currentWaypoint != null &&
              missionWaypoints.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'WP #${currentWaypoint.number} · ${currentWaypoint.title}',
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                _statusBadge(
                  label: (proximity?.inRange ?? false) ? 'IN RANGE' : 'OUT',
                  bg: (proximity?.inRange ?? false)
                      ? AppColors.successGreen
                      : AppColors.rewardAmberDark,
                  fg: AppColors.cardWhite,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Jarak: ${proximity?.distanceMeters != null ? HaversineDistanceCalculator.formatDistance(proximity!.distanceMeters!) : "-"} '
              '(radius ${currentWaypoint.scanRadiusMeters} m) · ${missionStage.name}',
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                color: AppColors.slateBorder,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required Key key,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.cardWhite,
            ),
          ),
        ),
        Transform.scale(
          scale: 0.78,
          child: Switch(
            key: key,
            value: value,
            activeThumbColor: AppColors.cardWhite,
            activeTrackColor: AppColors.brandBlue,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildStepSelector(
    ExplorationDebugState debugState,
    ExplorationDebugNotifier debugNotifier,
  ) {
    return Row(
      children: [
        Text(
          'Langkah:',
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            color: AppColors.slateBorder,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final step in ExplorationDebugState.stepOptions)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => debugNotifier.setStepMeters(step),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: debugState.stepMeters == step
                          ? AppColors.brandBlue
                          : Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${step.round()}m',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDPad(
    ExplorationDebugState debugState,
    ExplorationDebugNotifier debugNotifier,
  ) {
    final step = debugState.stepMeters;
    void move(double north, double east) {
      final pos = debugNotifier.moveByMeters(
        northMeters: north,
        eastMeters: east,
      );
      onMoveMap?.call(pos);
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dpadButton(
              key: const ValueKey('debug-move-north'),
              icon: Icons.keyboard_arrow_up_rounded,
              tooltip: 'Utara +${step.round()}m',
              onTap: () => move(step, 0),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dpadButton(
              key: const ValueKey('debug-move-west'),
              icon: Icons.keyboard_arrow_left_rounded,
              tooltip: 'Barat +${step.round()}m',
              onTap: () => move(0, -step),
            ),
            const SizedBox(width: 6),
            _dpadButton(
              key: const ValueKey('debug-move-south'),
              icon: Icons.keyboard_arrow_down_rounded,
              tooltip: 'Selatan +${step.round()}m',
              onTap: () => move(-step, 0),
            ),
            const SizedBox(width: 6),
            _dpadButton(
              key: const ValueKey('debug-move-east'),
              icon: Icons.keyboard_arrow_right_rounded,
              tooltip: 'Timur +${step.round()}m',
              onTap: () => move(0, step),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dpadButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      key: key,
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 38,
            height: 30,
            child: Icon(icon, size: 20, color: AppColors.cardWhite),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationQuickActions({
    required WidgetRef ref,
    required ExplorationDebugNotifier debugNotifier,
    required ExplorationDestination? selectedDestination,
    required ExplorationDestination? fallbackTarget,
    required List<ExplorationDestination> destinations,
    required ExplorationWaypointTask? currentWaypoint,
  }) {
    final targetDest = selectedDestination ?? fallbackTarget;
    final directory = ref.read(destinationDirectoryProvider);
    final checkInTarget = targetDest == null
        ? null
        : CheckInTarget.of(targetDest, directory);
    final missionDest = destinations.where((d) {
      return d.mission != null ||
          ref.read(destinationMissionProvider(d)) != null;
    }).firstOrNull;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (mode == ExplorationDebugModeContext.mainMap &&
            targetDest != null &&
            checkInTarget != null) ...[
          _actionChip(
            key: const ValueKey('debug-teleport-destination'),
            icon: Icons.my_location_rounded,
            label: 'Teleport ke Destinasi',
            color: AppColors.brandBlue,
            onTap: () {
              final pos = debugNotifier.teleportTo(
                checkInTarget.latitude,
                checkInTarget.longitude,
              );
              onMoveMap?.call(pos);
            },
          ),
          _actionChip(
            key: const ValueKey('debug-teleport-near-destination'),
            icon: Icons.directions_walk_rounded,
            label: 'Dekat (+25m)',
            color: AppColors.missionPurple,
            onTap: () {
              final pos = debugNotifier.teleportNear(
                checkInTarget.latitude,
                checkInTarget.longitude,
                offsetMeters: checkInTarget.radiusMeters + 25.0,
              );
              onMoveMap?.call(pos);
            },
          ),
          if (selectedDestination != null)
            _actionChip(
              key: const ValueKey('debug-simulate-checkin'),
              icon: Icons.verified_rounded,
              label: 'Simulasi Check-in',
              color: AppColors.successGreen,
              onTap: () {
                ref
                    .read(checkedInDestinationsProvider.notifier)
                    .checkIn(selectedDestination.id);
              },
            ),
          if (missionDest != null)
            _actionChip(
              key: const ValueKey('debug-teleport-mission-destination'),
              icon: Icons.flag_rounded,
              label: 'Ke Destinasi Bermisi',
              color: AppColors.rewardAmberDark,
              onTap: () {
                final missionTarget = CheckInTarget.of(missionDest, directory);
                ref
                    .read(explorationViewModelProvider.notifier)
                    .openDetailSheet(missionDest);
                final pos = debugNotifier.teleportTo(
                  missionTarget.latitude,
                  missionTarget.longitude,
                );
                onMoveMap?.call(pos);
              },
            ),
        ],
        if (mode == ExplorationDebugModeContext.activeMission &&
            currentWaypoint != null) ...[
          _actionChip(
            key: const ValueKey('debug-teleport-active-wp'),
            icon: Icons.flag_rounded,
            label: 'Teleport ke WP #${currentWaypoint.number}',
            color: AppColors.brandBlue,
            onTap: () {
              final pos = debugNotifier.teleportTo(
                currentWaypoint.latitude,
                currentWaypoint.longitude,
              );
              onMoveMap?.call(pos);
            },
          ),
          _actionChip(
            key: const ValueKey('debug-teleport-outside-wp'),
            icon: Icons.directions_walk_rounded,
            label: 'Luar Radius WP',
            color: AppColors.missionPurple,
            onTap: () {
              final pos = debugNotifier.teleportNear(
                currentWaypoint.latitude,
                currentWaypoint.longitude,
                offsetMeters: currentWaypoint.scanRadiusMeters + 15.0,
              );
              onMoveMap?.call(pos);
            },
          ),
        ],
        _actionChip(
          key: const ValueKey('debug-reset-gps'),
          icon: Icons.gps_fixed_rounded,
          label: 'Reset GPS Asli',
          color: AppColors.slateTextMedium,
          onTap: debugNotifier.resetToRealGps,
        ),
      ],
    );
  }

  Widget _buildMissionActions({
    required ExplorationDebugState debugState,
    required ExplorationDebugNotifier debugNotifier,
    required ExplorationActiveMissionState missionState,
    required ExplorationActiveMissionViewModel missionNotifier,
  }) {
    final currentWp = missionState.currentWaypoint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(color: Colors.white24, height: 8),
        _buildSwitchRow(
          key: const ValueKey('debug-auto-skip-switch'),
          label: 'Auto-skip scan foto/kode',
          value: debugState.autoSkipVerification,
          onChanged: debugNotifier.setAutoSkipVerification,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _actionChip(
              key: const ValueKey('debug-skip-waypoint-button'),
              icon: Icons.fast_forward_rounded,
              label:
                  'Skip WP #${currentWp.number} (${missionState.isPracticeReplay ? "Latihan" : "+${currentWp.xpReward} XP"})',
              color: AppColors.rewardAmberDark,
              onTap: missionNotifier.debugSkipCurrentWaypoint,
            ),
            if (missionState.stage ==
                    ExplorationActiveMissionStage.waypointVerified &&
                !currentWp.isLastWaypoint)
              _actionChip(
                key: const ValueKey('debug-next-waypoint-button'),
                icon: Icons.arrow_forward_rounded,
                label: 'Lanjut WP #${currentWp.number + 1}',
                color: AppColors.brandBlue,
                onTap: missionNotifier.advanceToNextWaypoint,
              ),
            _actionChip(
              key: const ValueKey('debug-complete-mission-button'),
              icon: Icons.emoji_events_rounded,
              label: 'Selesaikan Semua → Achievement',
              color: AppColors.successGreen,
              onTap: () {
                missionNotifier.debugCompleteAllWaypoints();
                onOpenMissionCompleted?.call();
              },
            ),
            _actionChip(
              key: const ValueKey('debug-reset-mission-button'),
              icon: Icons.restart_alt_rounded,
              label: 'Reset Progres Misi',
              color: AppColors.badgeRed,
              onTap: missionNotifier.debugResetMissionProgress,
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionChip({
    required Key key,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      key: key,
      color: color,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: AppColors.cardWhite),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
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
    );
  }

  Widget _statusBadge({
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
