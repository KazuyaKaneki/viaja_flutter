import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_animations.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart'
    hide CompletedMission;
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';
import 'package:viaja_app/features/mission_history/presentation/widgets/mission_history_parts.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_trail_section.dart';

class ExplorationMissionCompletedView extends ConsumerStatefulWidget {
  const ExplorationMissionCompletedView({super.key});

  @override
  ConsumerState<ExplorationMissionCompletedView> createState() =>
      _ExplorationMissionCompletedViewState();
}

class _ExplorationMissionCompletedViewState
    extends ConsumerState<ExplorationMissionCompletedView> {
  bool _hasSharedToFeeds = false;
  bool _isComposingShare = false;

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

  String get _waypointProgress {
    final state = ref.watch(explorationActiveMissionViewModelProvider);
    return '${state.completedCount}/${state.totalWaypoints}';
  }

  CompletedMission _buildPassportStampModel(ExplorationActiveMissionState state) {
    final completedAt =
        state.finishedAt ?? ref.read(missionClockProvider)();
    final duration = state.startedAt != null
        ? completedAt.difference(state.startedAt!)
        : Duration.zero;
    final categoryName = state.destination?.category ?? '';
    final stampCategory = MissionHistoryServerMapper.categoryForServer(
      categoryName,
    );
    final stampBadge = MissionBadgeCatalog.forMission(
      missionId: state.serverMissionId != null
          ? 'srv-mission-${state.serverMissionId}'
          : (state.destination?.mission?.id ?? ''),
      title: _missionTitle,
      xpReward: state.totalMissionXp,
    );
    return CompletedMission(
      id: 'completed-${state.serverMissionId ?? _missionTitle}',
      missionId: state.serverMissionId?.toString() ?? '',
      title: _missionTitle,
      destinationId: state.destination?.id ?? '',
      destinationName: _placeName,
      regionLabel: state.destination?.address ?? _placeName,
      category: stampCategory,
      imagePath: '',
      completedAt: completedAt,
      duration: duration.isNegative ? Duration.zero : duration,
      distanceKm: 0,
      xpEarned: state.totalMissionXp,
      waypoints: const [],
      badge: stampBadge,
    );
  }

  FeedBadgeAttachment? _shareBadge(ExplorationActiveMissionState state) {
    final badge = state.unlockedBadge;
    if (badge == null) return null;
    final rarity = switch (badge.difficulty) {
      BadgeDifficulty.hard => FeedBadgeRarity.epic,
      BadgeDifficulty.medium => FeedBadgeRarity.rare,
      BadgeDifficulty.easy => FeedBadgeRarity.common,
    };
    return FeedBadgeAttachment(
      id: badge.id,
      name: badge.name,
      subtitle: badge.subtitle,
      rarity: rarity,
      progressLabel: _waypointProgress,
      iconKey: badge.iconKey,
      location: state.destination?.address.isNotEmpty == true
          ? state.destination!.address
          : _placeName,
    );
  }

  Future<void> _shareToFeeds() async {
    if (_hasSharedToFeeds || _isComposingShare) return;
    _isComposingShare = true;
    final mission = ref.read(explorationActiveMissionViewModelProvider);
    final destinationName = _placeName;
    final unlocked = mission.unlockedBadge;
    final caption = unlocked != null
        ? 'Baru saja menuntaskan $_missionTitle dan meraih lencana ${unlocked.name}!'
        : 'Baru saja menuntaskan misi $_missionTitle di $destinationName!';

    final published = await AppNav.pushPage<bool>(
      context,
      AppRoutes.feedCreate,
      extra: FeedCreatePostArgs(
        initialDestinationName: destinationName,
        initialLocation: mission.destination?.address.isNotEmpty == true
            ? mission.destination!.address
            : destinationName,
        initialSpot: 'Spot: $destinationName',
        initialCaption: caption,
        initialBadge: _shareBadge(mission),
        awardPostXp: false,
        missionServerId: mission.serverMissionId,
      ),
      builder: (_) => FeedCreatePostView(
        initialDestinationName: destinationName,
        initialLocation: mission.destination?.address.isNotEmpty == true
            ? mission.destination!.address
            : destinationName,
        initialSpot: 'Spot: $destinationName',
        initialCaption: caption,
        initialBadge: _shareBadge(mission),
        awardPostXp: false,
        missionServerId: mission.serverMissionId,
      ),
    );
    _isComposingShare = false;
    if (published != true || !mounted || _hasSharedToFeeds) return;
    setState(() => _hasSharedToFeeds = true);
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

  String _formatDuration(ExplorationActiveMissionState state) {
    final start = state.startedAt;
    if (start == null) return 'Selesai';
    final end = state.finishedAt ?? ref.read(missionClockProvider)();
    final diff = end.difference(start);
    if (diff.isNegative || diff.inMinutes < 1) return '< 1 Menit';
    if (diff.inHours >= 1) {
      final mins = diff.inMinutes.remainder(60);
      return mins > 0 ? '${diff.inHours}j ${mins}m' : '${diff.inHours} Jam';
    }
    return '${diff.inMinutes} Menit';
  }

  void _openPrimaryDestination(ExplorationActiveMissionState state) {
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();
    if (state.isPracticeReplay) {
      AppNav.popToRoot(context);
      return;
    }
    final openBadges = state.unlockedBadge != null;
    AppNav.pushReplacement(
      context,
      openBadges ? AppRoutes.badges : AppRoutes.missionHistory,
      builder: (_) =>
          openBadges ? const BadgesListView() : const MissionHistoryView(),
    );
  }

  void _backToExploration() {
    ref
        .read(explorationActiveMissionViewModelProvider.notifier)
        .claimFinalMissionRewards();
    AppNav.popToRoot(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(explorationActiveMissionViewModelProvider);
    final stampMission = _buildPassportStampModel(state);

    return Scaffold(
      backgroundColor: context.pageBg,
      body: Column(
        children: [
          _buildHeroHeader(context, state, stampMission),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: ResponsiveCenter(
                maxWidth: 880,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ViajaStaggeredItem(
                      index: 0,
                      child: _buildRewardCard(state),
                    ),
                    const SizedBox(height: 14),
                    if (!state.isPracticeReplay)
                      ViajaStaggeredItem(
                        index: 1,
                        child: state.unlockedBadge != null
                            ? _buildUnlockedBadgeCard(
                                context,
                                state.unlockedBadge!,
                              )
                            : _buildHistoryRecordCard(),
                      ),
                    const SizedBox(height: 14),
                    ViajaStaggeredItem(
                      index: 2,
                      child: _buildStatsRow(state),
                    ),
                    const SizedBox(height: 18),
                    ViajaStaggeredItem(
                      index: 3,
                      child: _buildBottomActions(state),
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

  Widget _buildHeroHeader(
    BuildContext context,
    ExplorationActiveMissionState state,
    CompletedMission stampMission,
  ) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.homeSecondaryHeroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 880,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            child: Column(
            children: [
              Row(
                children: [
                  Material(
                    color: AppColors.cardWhite.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const ValueKey('close-mission-completed-button'),
                      customBorder: const CircleBorder(),
                      onTap: _backToExploration,
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.cardWhite,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isPracticeReplay
                              ? 'Latihan Selesai'
                              : 'Misi Selesai',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                        Text(
                          _missionTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.brandBluePastel,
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
                      color: AppColors.cardWhite.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$_waypointProgress Waypoint',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                key: const ValueKey('mission-completed-passport-stamp'),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.cardBg,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: MissionPassportStamp(
                  mission: stampMission,
                  size: 110,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                state.isPracticeReplay
                    ? 'Latihan Misi Selesai!'
                    : 'Cap Paspor Tercetak!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                state.isPracticeReplay
                    ? 'Semua titik latihan di $_placeName selesai. Progres asli tidak berubah.'
                    : 'Misi tuntas di $_placeName dan tersimpan ke Riwayat & Linimasa Misi.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.brandBluePastel,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildRewardCard(ExplorationActiveMissionState state) {
    if (state.isPracticeReplay) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.isDarkMode
              ? context.brandColor.withValues(alpha: 0.14)
              : AppColors.brandBluePastel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.brandColor.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.school_rounded,
              color: context.isDarkMode
                  ? context.brandColor
                  : AppColors.brandBlueDark,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode latihan selesai. Tidak ada XP atau lencana tambahan.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: context.isDarkMode
              ? [
                  AppColors.rewardAmber.withValues(alpha: 0.18),
                  AppColors.rewardAmber.withValues(alpha: 0.10),
                ]
              : const [AppColors.rewardAmberPastel, Color(0xFFFEF0B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.isDarkMode
              ? AppColors.rewardAmber.withValues(alpha: 0.35)
              : AppColors.rewardAmberBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total XP Diperoleh',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberText,
                  ),
                ),
              ),
              Text(
                '+${_formatXp(state.totalMissionXp)} XP',
                style: GoogleFonts.poppins(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: context.isDarkMode
                      ? AppColors.rewardAmber
                      : AppColors.rewardAmberDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 1,
            color: context.isDarkMode
                ? AppColors.rewardAmber.withValues(alpha: 0.25)
                : AppColors.rewardAmberBorder,
          ),
          const SizedBox(height: 10),
          _buildBreakdownRow(
            '${state.totalWaypoints} Waypoint Terkonfirmasi',
            '+${state.earnedWaypointXp} XP',
          ),
          const SizedBox(height: 6),
          _buildBreakdownRow(
            'Bonus Penyelesaian Misi',
            '+${state.completionBonusXp} XP',
          ),
          if (state.awardedBadgeXp > 0) ...[
            const SizedBox(height: 6),
            _buildBreakdownRow(
              'Bonus Lencana Misi',
              '+${state.awardedBadgeXp} XP',
            ),
          ],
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
              color: context.isDarkMode
                  ? context.textSecondary
                  : AppColors.rewardAmberText,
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
            color: context.isDarkMode
                ? AppColors.rewardAmber
                : AppColors.rewardAmberDark,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryRecordCard() {
    return Container(
      key: const ValueKey('mission-completed-history-only-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.brandColor.withValues(alpha: 0.14)
            : AppColors.brandBluePastel.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.brandColor.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.18)
                  : AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: 22,
              color: context.isDarkMode
                  ? context.brandColor
                  : AppColors.brandBlueDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tercatat di Riwayat & Linimasa Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? context.brandColor
                        : AppColors.brandBlueDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Misi ini hanya mencetak Cap Paspor (belum ditautkan lencana khusus admin).',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockedBadgeCard(BuildContext context, ProfileBadge badge) {
    return Container(
      key: const ValueKey('mission-completed-admin-badge-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.rewardAmber, width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 86,
            child: BadgePatch(
              badge: badge,
              onTap: () => BadgeDetailSheet.show(context, badge),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.streakOrange,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'BARU',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'LENCANA MISI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberDark,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  badge.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Terbuka di koleksi Badge → Lencana Misi · +${badge.xpReward} XP',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                    height: 1.35,
                  ),
                ),
              ],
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
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.16)
                        : AppColors.brandBluePastel,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: context.brandColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Durasi',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: context.textMuted,
                        ),
                      ),
                      Text(
                        _formatDuration(state),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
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
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.successGreen.withValues(alpha: 0.16)
                        : AppColors.successGreenPastel,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: 18,
                    color: AppColors.successGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konfirmasi',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: context.textMuted,
                        ),
                      ),
                      Text(
                        '$_waypointProgress GPS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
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
    );
  }

  Widget _buildBottomActions(ExplorationActiveMissionState state) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              key: const ValueKey('claim-mission-reward-button'),
              onPressed: () => _openPrimaryDestination(state),
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: Text(
                state.isPracticeReplay
                    ? 'Selesai · Kembali'
                    : state.unlockedBadge != null
                    ? 'Lihat Lencana & Riwayat'
                    : 'Lihat di Riwayat Misi',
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
          if (!state.isPracticeReplay) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                key: const ValueKey('share-to-feeds-button'),
                onPressed: _shareToFeeds,
                icon: Icon(
                  _hasSharedToFeeds
                      ? Icons.check_circle_rounded
                      : Icons.share_outlined,
                  size: 18,
                  color: _hasSharedToFeeds
                      ? AppColors.successGreen
                      : context.brandColor,
                ),
                label: Text(
                  _hasSharedToFeeds ? 'Sudah Dibagikan ke Feeds' : 'Bagikan ke Feeds',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _hasSharedToFeeds
                        ? (context.isDarkMode
                            ? const Color(0xFF4ADE80)
                            : AppColors.successGreenDark)
                        : (context.isDarkMode
                            ? context.brandColor
                            : AppColors.brandBlueDark),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.cardBg,
                  side: BorderSide(
                    color: _hasSharedToFeeds
                        ? AppColors.successGreen
                        : context.brandColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          TextButton(
            key: const ValueKey('back-to-home-button'),
            onPressed: _backToExploration,
            child: Text(
              'Kembali ke Peta Eksplorasi',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
