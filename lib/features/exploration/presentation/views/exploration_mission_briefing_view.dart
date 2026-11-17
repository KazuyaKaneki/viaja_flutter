import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';

/// The "what you will do" lines of a briefing, built from the mission's own
/// waypoints: how many stops, and how each is verified.
@visibleForTesting
List<String> briefingSteps(
  String placeName,
  List<ExplorationWaypointTask> waypoints, {
  int bonusXp = 0,
}) {
  if (waypoints.isEmpty) return const ['Misi ini belum punya waypoint.'];
  final byType = <String, int>{};
  for (final waypoint in waypoints) {
    final type = switch (waypoint.verificationType) {
      'photo' || 'photo_ai' => 'photo',
      'code' => 'code',
      'qr' => 'qr',
      'qr_or_photo' => 'either',
      _ => 'gps',
    };
    byType[type] = (byType[type] ?? 0) + 1;
  }
  return [
    'Datangi ${waypoints.length} titik waypoint di $placeName',
    if (byType['code'] case final count?)
      'Masukkan kode plakat di $count titik',
    if (byType['qr'] case final count?) 'Scan QR di $count titik',
    if (byType['photo'] case final count?)
      'Ambil foto objek yang diminta di $count titik',
    if (byType['either'] case final count?)
      'Scan QR atau ambil foto di $count titik',
    if (byType['gps'] case final count?)
      'Cukup tiba di lokasi untuk $count titik',
    if (bonusXp > 0) 'Selesaikan semua titik untuk bonus +$bonusXp XP',
  ];
}

class ExplorationMissionBriefingView extends ConsumerStatefulWidget {
  final ExplorationDestination destination;
  final ExplorationMission? mission;

  const ExplorationMissionBriefingView({
    super.key,
    required this.destination,
    this.mission,
  });

  @override
  ConsumerState<ExplorationMissionBriefingView> createState() =>
      _ExplorationMissionBriefingViewState();
}

class _ExplorationMissionBriefingViewState
    extends ConsumerState<ExplorationMissionBriefingView> {
  ExplorationMissionPlayMode _selectedMode =
      ExplorationMissionPlayMode.challenge;

  @override
  Widget build(BuildContext context) {
    final mission =
        widget.mission ??
        ref.watch(destinationMissionProvider(widget.destination));
    final missionTitle = mission?.title ?? widget.destination.name;
    final run = widget.destination.serverId == null
        ? null
        : ref
              .watch(serverMissionRunProvider(widget.destination.serverId!))
              .value;
    final waypoints =
        run?.waypoints ??
        (mission == null
            ? const <ExplorationWaypointTask>[]
            : ref
                  .watch(explorationRepositoryProvider)
                  .getMissionWaypoints(mission.id));

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          key: const ValueKey('mission-briefing-back-button'),
          icon: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.cardWhite,
              size: 22,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Briefing Misi',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              missionTitle,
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroCard(mission),
                  const SizedBox(height: 14),
                  _buildModeSelectionCard(),
                  const SizedBox(height: 14),
                  _buildActionStepsCard(
                    briefingSteps(
                      widget.destination.name,
                      waypoints,
                      bonusXp: run?.completionBonusXp ?? 0,
                    ),
                  ),
                  if (widget.destination.safetyRules.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildSafetyRulesCard(widget.destination.safetyRules),
                  ],
                  const SizedBox(height: 14),
                  _buildReadinessPillsRow(
                    needsCamera: waypoints.any(
                      (w) => const {
                        'photo',
                        'photo_ai',
                        'qr_or_photo',
                      }.contains(w.verificationType),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _buildStickyBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeroCard(ExplorationMission? mission) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  color: AppColors.slateBorder,
                  child: widget.destination.assetPath != null
                      ? Image(
                          image: destinationImageProvider(
                            widget.destination.assetPath!,
                          ),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildHeroPlaceholder(),
                        )
                      : _buildHeroPlaceholder(),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mapPhotoOverlay,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Misi Waypoint',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.rewardAmberPastel,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '+${ExplorationMissionCard.formatXp(mission?.xpReward ?? 0)} XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmberDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildMetricChip(
                    icon: Icons.flag_rounded,
                    label: '${mission?.waypointCount ?? 0} waypoint',
                    bgColor: AppColors.brandBluePastel,
                    textColor: AppColors.brandBlueDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricChip(
                    icon: Icons.timer_outlined,
                    label: ExplorationMissionCard.formatDuration(
                      mission?.durationMinutes ?? 0,
                    ),
                    bgColor: AppColors.pageBackground,
                    textColor: AppColors.slateTextDark,
                  ),
                ),
                if (_difficulty() case final difficulty?) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricChip(
                      icon: Icons.show_chart_rounded,
                      label: difficulty,
                      bgColor: AppColors.difficultyMediumPastel,
                      textColor: AppColors.difficultyMediumText,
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

  /// The route difficulty the server holds for the destination, if any.
  String? _difficulty() {
    final text = widget.destination.info?.difficulty?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  Widget _buildHeroPlaceholder() {
    return const Center(
      child: Icon(
        Icons.image_outlined,
        size: 40,
        color: AppColors.slateTextMuted,
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelectionCard() {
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
            'Mode Bermain',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPlayModeOption(
                  mode: ExplorationMissionPlayMode.relaxed,
                  title: 'Santai',
                  subtitle: 'Tanpa timer',
                  keyStr: 'mission-mode-relaxed',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPlayModeOption(
                  mode: ExplorationMissionPlayMode.challenge,
                  title: 'Tantangan',
                  subtitle: 'Timer 02:00:00 · uji kecepatan',
                  keyStr: 'mission-mode-challenge',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayModeOption({
    required ExplorationMissionPlayMode mode,
    required String title,
    required String subtitle,
    required String keyStr,
  }) {
    final isSelected = _selectedMode == mode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey(keyStr),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _selectedMode = mode;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandBluePastel : AppColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.brandBlueDark
                            : AppColors.slateTextDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.brandBlue,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.brandBlueDark
                      : AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionStepsCard(List<String> steps) {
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
            'Yang akan kamu lakukan',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _buildNumberedStep(number: '${i + 1}', text: steps[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildNumberedStep({required String number, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.brandBluePastel,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.brandBlue,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyRulesCard(List<String> rules) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.rewardAmberBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 18,
                color: AppColors.rewardAmberDark,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Aturan & Keselamatan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rewardAmberDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < rules.length; i++) ...[
            if (i > 0) const SizedBox(height: 4),
            _buildRuleItem(rules[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text) {
    return Row(
      children: [
        const Icon(
          Icons.check_rounded,
          size: 14,
          color: AppColors.rewardAmberDark,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.slateTextDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadinessPillsRow({required bool needsCamera}) {
    final checkedIn = ref
        .watch(checkedInDestinationsProvider)
        .containsKey(widget.destination.id);
    final gpsReady = ref.watch(userLocationProvider).hasAccurateFix;
    return Row(
      children: [
        Expanded(
          child: _buildReadinessPill(
            checkedIn ? '✓ Check-in' : 'Belum check-in',
            ready: checkedIn,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildReadinessPill(
            gpsReady ? '✓ GPS akurat' : 'GPS belum akurat',
            ready: gpsReady,
          ),
        ),
        if (needsCamera) ...[
          const SizedBox(width: 8),
          Expanded(child: _buildReadinessPill('Kamera dipakai', ready: true)),
        ],
      ],
    );
  }

  Widget _buildReadinessPill(String label, {required bool ready}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: ready
            ? AppColors.successGreenPastel
            : AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ready ? AppColors.successGreen : AppColors.rewardAmberBorder,
          width: 1.2,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ready
                ? AppColors.successGreenDark
                : AppColors.rewardAmberDark,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildStickyBottomBar() {
    final activeMissionState = ref.watch(
      explorationActiveMissionViewModelProvider,
    );
    final serverId = widget.destination.serverId;
    final run = serverId == null
        ? null
        : ref.watch(serverMissionRunProvider(serverId)).value;
    final stageInfo = ref.watch(destinationStageProvider(widget.destination));
    final isResuming =
        activeMissionState.isPaused &&
        (activeMissionState.completedWaypointIds.isNotEmpty ||
            activeMissionState.isPracticeReplay) &&
        !activeMissionState.isMissionCompleted &&
        activeMissionState.destination?.id == widget.destination.id;

    final activePracticeHere =
        activeMissionState.isPracticeReplay &&
        activeMissionState.destination?.id == widget.destination.id;
    final isPracticeInProgress =
        activePracticeHere && !activeMissionState.isMissionCompleted;
    final isMissionCompleted =
        !isPracticeInProgress &&
        ((activeMissionState.isMissionCompleted &&
                activeMissionState.destination?.id == widget.destination.id) ||
            (run?.isCompleted ?? false));

    final buttonLabel = isResuming
        ? 'Lanjutkan Misi (${activeMissionState.completedCount}/${activeMissionState.totalWaypoints} Waypoint)'
        : (isMissionCompleted ? 'Ulangi Misi' : 'Mulai Misi');

    final subtext = isMissionCompleted
        ? 'Mode latihan di lokasi · tanpa XP · progres misi tetap aman'
        : _selectedMode == ExplorationMissionPlayMode.challenge
        ? 'Timer 02:00:00 dimulai saat kamu menekan tombol'
        : 'Jelajahi dengan santai tanpa batas waktu';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        border: Border(top: BorderSide(color: AppColors.slateBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const ValueKey('mission-briefing-start-button'),
                onPressed: () async {
                  if (isMissionCompleted) {
                    if (!stageInfo.isAtLocation) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Latihan ulang hanya bisa dimulai di lokasi misi.',
                          ),
                        ),
                      );
                      return;
                    }
                    final started = await ref
                        .read(
                          explorationActiveMissionViewModelProvider.notifier,
                        )
                        .startPracticeReplay(
                          widget.destination,
                          playMode: _selectedMode,
                          waypoints: run?.waypoints,
                          missionTitle: run?.title,
                          serverMissionId: run?.missionId,
                        );
                    if (!mounted) return;
                    if (!started) {
                      final error = ref
                          .read(
                            explorationActiveMissionViewModelProvider.notifier,
                          )
                          .lastStartError;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'Rute latihan misi tidak tersedia.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ExplorationActiveMissionView(),
                      ),
                    );
                  } else {
                    ref
                        .read(explorationActiveMissionLauncherProvider)
                        .launchActiveMission(
                          context,
                          widget.destination,
                          playMode: _selectedMode,
                        );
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
                    const Icon(
                      Icons.flag_rounded,
                      size: 18,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        buttonLabel,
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
            const SizedBox(height: 6),
            Text(
              subtext,
              key: const ValueKey('mission-briefing-subtext'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.slateTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
