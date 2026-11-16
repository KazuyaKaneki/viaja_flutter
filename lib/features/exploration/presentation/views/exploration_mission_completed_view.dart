import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

class ExplorationMissionCompletedView extends ConsumerStatefulWidget {
  const ExplorationMissionCompletedView({super.key});

  @override
  ConsumerState<ExplorationMissionCompletedView> createState() =>
      _ExplorationMissionCompletedViewState();
}

class _ExplorationMissionCompletedViewState
    extends ConsumerState<ExplorationMissionCompletedView> {
  /// Name of the finished mission, e.g. "Tantangan Borobudur".
  String get _missionTitle {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    final destination = state.destination;
    return state.missionTitle ??
        destination?.mission?.title ??
        destination?.name ??
        'Misi';
  }

  String get _placeName =>
      ref.read(explorationActiveMissionViewModelProvider).destination?.name ??
      'destinasi ini';

  /// Badge of the finished mission (same as on its mission card).
  MissionBadgeReward get _badge {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    final mission = state.destination?.mission;
    return MissionBadgeCatalog.forMission(
      missionId:
          mission?.id ??
          (state.serverMissionId == null
              ? ''
              : 'srv-mission-${state.serverMissionId}'),
      title: _missionTitle,
      xpReward: mission?.xpReward ?? state.totalMissionXp,
    );
  }

  FeedBadgeAttachment _shareBadge() {
    final badge = _badge;
    final destination = ref
        .read(explorationActiveMissionViewModelProvider)
        .destination;
    return FeedBadgeAttachment(
      id: badge.id,
      name: badge.name,
      subtitle: badge.subtitle,
      rarity: FeedBadgeRarity.values.byName(badge.rarity.name),
      progressLabel: _waypointProgress,
      iconKey: badge.iconKey,
      location: destination?.address.isNotEmpty == true
          ? destination!.address
          : _placeName,
    );
  }

  bool _hasSharedToFeeds = false;
  bool _isComposingShare = false;

  Future<void> _shareToFeeds() async {
    if (_hasSharedToFeeds || _isComposingShare) return;
    _isComposingShare = true;
    final mission = ref.read(explorationActiveMissionViewModelProvider);
    final destinationName = _placeName;
    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FeedCreatePostView(
          initialDestinationName: destinationName,
          initialLocation: mission.destination?.address.isNotEmpty == true
              ? mission.destination!.address
              : destinationName,
          initialSpot: 'Spot: $destinationName',
          initialCaption:
              'Baru saja menuntaskan $_missionTitle dan meraih lencana ${_badge.name}!',
          initialBadge: _shareBadge(),
          awardPostXp: false,
          missionServerId: mission.serverMissionId,
        ),
      ),
    );
    _isComposingShare = false;
    if (published != true || !mounted || _hasSharedToFeeds) return;
    setState(() {
      _hasSharedToFeeds = true;
    });
    // XP for the post is given by the server (shown in the post dialog).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Berhasil dibagikan ke Feeds!',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        backgroundColor: AppColors.brandBlue,
      ),
    );
  }

  String _formatXp(int xp) {
    if (xp >= 1000) {
      final thousands = xp ~/ 1000;
      final hundreds = (xp % 1000).toString().padLeft(3, '0');
      return '$thousands.$hundreds';
    }
    return '$xp';
  }

  void _claimAndExit() {
    final state = ref.read(explorationActiveMissionViewModelProvider);
    final totalXp = state.totalMissionXp;
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.isPracticeReplay
              ? 'Latihan selesai. Progres misi asli dan XP tetap aman.'
              : state.isServerBacked
              ? 'Misi selesai! +${_formatXp(totalXp)} XP sudah masuk ke akunmu'
              : 'Misi demo selesai. XP diberikan untuk misi di server.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.cardWhite,
          ),
        ),
        backgroundColor: AppColors.successGreen,
      ),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _backToHome() {
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _viewInProfile() {
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();
    ref.read(homeViewModelProvider.notifier).setNavIndex(4);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationActiveMissionViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                children: [
                  _buildTrophyMedallion(),
                  const SizedBox(height: 14),
                  _buildStatusPill(),
                  const SizedBox(height: 10),
                  Text(
                    state.isPracticeReplay
                        ? 'Latihan $_missionTitle Selesai'
                        : '$_missionTitle Tuntas!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.isPracticeReplay
                        ? 'Semua waypoint latihan di $_placeName selesai. Progres misi asli tidak berubah dan XP tidak diberikan.'
                        : 'Hebat! Kamu berhasil menuntaskan semua waypoint di kawasan $_placeName.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.slateTextMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildRewardCard(state),
                  if (!state.isPracticeReplay) ...[
                    const SizedBox(height: 16),
                    _buildBadgeCard(),
                  ],
                  const SizedBox(height: 16),
                  _buildStatsRow(state),
                  if (!state.isPracticeReplay) ...[
                    const SizedBox(height: 16),
                    _buildActionCards(),
                  ],
                ],
              ),
            ),
          ),
          _buildBottomActions(),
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
                key: const ValueKey('close-mission-completed-button'),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.cardWhite,
                  size: 22,
                ),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Misi Selesai',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      _missionTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.brandBluePastel,
                      ),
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

  Widget _buildTrophyMedallion() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.rewardAmberPastel,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.rewardAmberBorder, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.emoji_events_rounded,
        size: 46,
        color: AppColors.rewardAmber,
      ),
    );
  }

  /// Verified waypoints of this run, e.g. 1/1 for a server mission.
  String get _waypointProgress {
    final state = ref.watch(explorationActiveMissionViewModelProvider);
    return '${state.completedCount}/${state.totalWaypoints}';
  }

  Widget _buildStatusPill() {
    final state = ref.watch(explorationActiveMissionViewModelProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.successGreenPastel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.successGreen, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.successGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              state.isPracticeReplay
                  ? 'Mode Latihan · $_waypointProgress Waypoint'
                  : 'Misi Selesai · $_waypointProgress Waypoint',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.successGreenText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardCard(ExplorationActiveMissionState state) {
    if (state.isPracticeReplay) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.brandBluePastel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.school_rounded,
              color: AppColors.brandBlueDark,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode latihan selesai. Tidak ada XP atau hadiah tambahan.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBlueDark,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rewardAmberBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Total XP Diperoleh',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rewardAmberText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+${_formatXp(state.totalMissionXp)} XP',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.rewardAmberDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.rewardAmberBorder),
          const SizedBox(height: 12),
          _buildBreakdownRow(
            '${state.totalWaypoints} Waypoint Terverifikasi',
            '+${state.earnedWaypointXp} XP',
          ),
          const SizedBox(height: 8),
          _buildBreakdownRow(
            'Bonus Penyelesaian',
            '+${state.completionBonusXp} XP',
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.rewardAmberText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.rewardAmberDark,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.missionPurplePastel,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.military_tech_rounded,
              size: 28,
              color: AppColors.missionPurple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lencana',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                Text(
                  '${_badge.name} · $_waypointProgress',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.slateTextMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: MissionBadgeColors.rarity(_badge.rarity).$1,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: MissionBadgeColors.rarity(_badge.rarity).$2,
                width: 0.8,
              ),
            ),
            child: Text(
              _badge.rarityLabel,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MissionBadgeColors.rarity(_badge.rarity).$2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(ExplorationActiveMissionState state) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 16,
                      color: AppColors.brandBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Sisa waktu',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  state.hasTimer
                      ? ExplorationActiveMissionState.formatClock(
                          state.remainingAt(ref.read(missionClockProvider)()),
                        )
                      : 'Tanpa Timer',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.slateBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                      color: AppColors.successGreen,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Foto & QR',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.slateTextMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _waypointProgress,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCards() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: const ValueKey('view-profile-button'),
            onTap: _viewInProfile,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.slateBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 18,
                    color: AppColors.rewardAmberDark,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Lihat di Profil',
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
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            key: const ValueKey('share-to-feeds-button'),
            onTap: _shareToFeeds,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _hasSharedToFeeds
                      ? AppColors.successGreen
                      : AppColors.brandBlue,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _hasSharedToFeeds
                        ? Icons.check_circle_rounded
                        : Icons.share_rounded,
                    size: 18,
                    color: _hasSharedToFeeds
                        ? AppColors.successGreen
                        : AppColors.brandBlue,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _hasSharedToFeeds ? 'Dibagikan' : 'Bagikan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _hasSharedToFeeds
                            ? AppColors.successGreenText
                            : AppColors.brandBlueDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!_hasSharedToFeeds) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+50 XP',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              key: const ValueKey('claim-mission-reward-button'),
              onPressed: _claimAndExit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                ref.watch(explorationActiveMissionViewModelProvider).isPracticeReplay
                    ? 'Selesai · Kembali →'
                    : 'Klaim Hadiah & Lihat Lencana →',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('back-to-home-button'),
              onPressed: _backToHome,
              child: Text(
                'Kembali ke Beranda',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
