import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/destination_image.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_stage_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';

/// The "what you will do" lines of a briefing, built from the mission's own
/// waypoints: how many stops, and how each is verified.
@visibleForTesting
List<String> briefingSteps(
  String placeName,
  List<ExplorationWaypointTask> waypoints, {
  int bonusXp = 0,
}) {
  if (waypoints.isEmpty) return const ['Misi ini belum punya waypoint.'];
  return [
    'Datangi ${waypoints.length} titik waypoint di $placeName',
    'Masuk area radius GPS lalu ketuk Konfirmasi Tiba di setiap waypoint',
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
      ExplorationMissionPlayMode.relaxed;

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: context.isDarkMode
            ? context.pageBg
            : AppColors.coastalPageBg,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildScenicHero(mission, missionTitle),
                    _buildDossierBody(
                      waypoints,
                      bonusXp: run?.completionBonusXp ?? 0,
                    ),
                  ],
                ),
              ),
            ),
            _buildStickyBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildScenicHero(ExplorationMission? mission, String missionTitle) {
    final assetPath = widget.destination.assetPath;
    final difficulty = _difficulty();
    final metaText = [
      '${mission?.waypointCount ?? 0} Waypoint',
      ExplorationMissionCard.formatDuration(mission?.durationMinutes ?? 0),
      if (difficulty != null) 'Tingkat $difficulty',
    ].join('  ·  ');

    return Stack(
      children: [
        Positioned.fill(
          child: assetPath != null && assetPath.isNotEmpty
              ? Image(
                  image: destinationImageProvider(assetPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildHeroPlaceholder(),
                )
              : _buildHeroPlaceholder(),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.briefingHeroScrimGradient),
          ),
        ),
        SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            maxWidth: 960,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 44),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slateTextDark.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: context.isDarkMode
                            ? context.cardBg
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          key: const ValueKey('mission-briefing-back-button'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => AppNav.pop(context),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: context.isDarkMode
                                  ? context.brandColor
                                  : AppColors.coastalSkyDeep,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? context.cardBg.withValues(alpha: 0.90)
                            : AppColors.briefingAmberPillBg,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: context.isDarkMode
                              ? AppColors.rewardAmber.withValues(alpha: 0.45)
                              : AppColors.rewardAmberBorder,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slateTextDark.withValues(
                              alpha: 0.1,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.explore_outlined,
                            size: 14,
                            color: context.isDarkMode
                                ? AppColors.rewardAmber
                                : AppColors.briefingAmberText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '+${ExplorationMissionCard.formatXp(mission?.xpReward ?? 0)} XP',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: context.isDarkMode
                                  ? AppColors.rewardAmber
                                  : AppColors.briefingAmberText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.briefingHeroTagBg,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.33),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.flag_outlined,
                        size: 12,
                        color: AppColors.white,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'MISI WAYPOINT · BRIEFING',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  missionTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  metaText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.coastalSkyLight,
                  ),
                ),
              ],
            ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 24,
          child: Container(
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.pageBg
                  : AppColors.coastalPageBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDossierBody(
    List<ExplorationWaypointTask> waypoints, {
    int bonusXp = 0,
  }) {
    return ResponsiveCenter(
      maxWidth: 960,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildUnifiedReadinessBanner(),
            const SizedBox(height: 14),
            _buildModeSelectionCard(),
            const SizedBox(height: 14),
            _buildActionStepsCard(
              briefingSteps(
                widget.destination.name,
                waypoints,
                bonusXp: bonusXp,
              ),
            ),
            if (widget.destination.safetyRules.isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildSafetyRulesCard(widget.destination.safetyRules),
            ],
          ],
        ),
      ),
    );
  }

  /// The route difficulty the server holds for the destination, if any.
  String? _difficulty() {
    final text = widget.destination.info?.difficulty?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  Widget _buildHeroPlaceholder() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.coastalSkyDeep, AppColors.coastalSkyMid],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.terrain_rounded,
          size: 52,
          color: AppColors.white.withValues(alpha: 0.25),
        ),
      ),
    );
  }

  Widget _buildUnifiedReadinessBanner() {
    final checkedIn = ref
        .watch(checkedInDestinationsProvider)
        .containsKey(widget.destination.id);
    final gpsReady = ref.watch(userLocationProvider).hasAccurateFix;
    final allReady = checkedIn && gpsReady;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: allReady
            ? (context.isDarkMode
                ? AppColors.successGreen.withValues(alpha: 0.14)
                : AppColors.statMintPastel)
            : (context.isDarkMode
                ? AppColors.rewardAmber.withValues(alpha: 0.14)
                : AppColors.briefingAmberPillBg),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: allReady
              ? (context.isDarkMode
                  ? AppColors.successGreen.withValues(alpha: 0.35)
                  : AppColors.journeyMintLight)
              : (context.isDarkMode
                  ? AppColors.rewardAmber.withValues(alpha: 0.35)
                  : AppColors.rewardAmberBorder),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  checkedIn
                      ? Icons.check_circle_outline_rounded
                      : Icons.schedule_rounded,
                  size: 16,
                  color: checkedIn
                      ? (context.isDarkMode
                          ? const Color(0xFF34D399)
                          : AppColors.statMintText)
                      : (context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.briefingAmberText),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    checkedIn ? 'Check-in Lokasi' : 'Belum check-in',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: checkedIn
                          ? (context.isDarkMode
                              ? const Color(0xFF34D399)
                              : AppColors.statMintText)
                          : (context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.briefingAmberText),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: allReady ? AppColors.successGreen : AppColors.rewardAmber,
              shape: BoxShape.circle,
            ),
          ),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  gpsReady
                      ? Icons.location_on_outlined
                      : Icons.gps_off_rounded,
                  size: 16,
                  color: gpsReady
                      ? (context.isDarkMode
                          ? const Color(0xFF34D399)
                          : AppColors.statMintText)
                      : (context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.briefingAmberText),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    gpsReady ? 'GPS Akurat' : 'GPS belum akurat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: gpsReady
                          ? (context.isDarkMode
                              ? const Color(0xFF34D399)
                              : AppColors.statMintText)
                          : (context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.briefingAmberText),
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

  Widget _buildModeSelectionCard() {
    final isRelaxed = _selectedMode == ExplorationMissionPlayMode.relaxed;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.isDarkMode
              ? context.borderColor
              : AppColors.coastalSkyBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.coastalSkyDeep.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.subtleBg
                  : AppColors.coastalSkyLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildModeSegmentTab(
                    mode: ExplorationMissionPlayMode.relaxed,
                    icon: Icons.explore_outlined,
                    label: 'Santai',
                    keyStr: 'mission-mode-relaxed',
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildModeSegmentTab(
                    mode: ExplorationMissionPlayMode.challenge,
                    icon: Icons.timer_outlined,
                    label: 'Tantangan',
                    keyStr: 'mission-mode-challenge',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.12)
                  : AppColors.coastalSkySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  isRelaxed
                      ? Icons.check_circle_outline_rounded
                      : Icons.timer_outlined,
                  size: 18,
                  color: context.isDarkMode
                      ? context.brandColor
                      : AppColors.coastalSkyDeep,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRelaxed
                            ? 'Mode Santai · Tanpa batas waktu'
                            : 'Mode Tantangan · Timer 02:00:00',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? context.textPrimary
                              : AppColors.coastalNavy,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        isRelaxed
                            ? 'Nikmati setiap titik waypoint dengan ritmemu sendiri.'
                            : 'Uji kecepatanmu menyelesaikan seluruh titik waypoint sebelum waktu habis.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: context.isDarkMode
                              ? context.textSecondary
                              : AppColors.streakBodyText,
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
    );
  }

  Widget _buildModeSegmentTab({
    required ExplorationMissionPlayMode mode,
    required IconData icon,
    required String label,
    required String keyStr,
  }) {
    final isSelected = _selectedMode == mode;
    final fg = isSelected
        ? AppColors.white
        : (context.isDarkMode ? context.textPrimary : AppColors.coastalNavy);

    return Material(
      color: isSelected ? AppColors.coastalSkyDeep : AppColors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey(keyStr),
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() {
            _selectedMode = mode;
          });
        },
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Yang akan kamu lakukan',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _buildNumberedStep(
              number: (i + 1).toString().padLeft(2, '0'),
              text: steps[i],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNumberedStep({required String number, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? context.brandColor.withValues(alpha: 0.16)
                : AppColors.coastalSkyLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.30)
                  : AppColors.coastalSkyBorder,
            ),
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.isDarkMode
                    ? context.brandColor
                    : AppColors.coastalSkyDeep,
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
              height: 1.4,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyRulesCard(List<String> rules) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.rewardAmber.withValues(alpha: 0.12)
            : AppColors.briefingAmberPillBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.isDarkMode
              ? AppColors.rewardAmber.withValues(alpha: 0.35)
              : AppColors.rewardAmberBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 18,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.briefingAmberText,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Aturan & Keselamatan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.briefingAmberText,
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
        Icon(
          Icons.check_rounded,
          size: 14,
          color: context.isDarkMode
              ? AppColors.rewardAmber
              : AppColors.briefingAmberText,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border(top: BorderSide(color: context.borderColor)),
        boxShadow: [
          BoxShadow(
            color: AppColors.slateTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          maxWidth: 960,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 50,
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
                    AppNav.pushPage(
                      context,
                      AppRoutes.explorationActiveMission,
                      builder: (_) => const ExplorationActiveMissionView(),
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
                  backgroundColor: AppColors.coastalSkyDeep,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.flag_outlined,
                      size: 18,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        buttonLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtext,
              key: const ValueKey('mission-briefing-subtext'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: context.isDarkMode
                    ? context.textSecondary
                    : AppColors.streakBodyText,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
