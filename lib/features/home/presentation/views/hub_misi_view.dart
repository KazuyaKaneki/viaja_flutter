import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/geo/searched_place.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/core/widgets/region_place_actions.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/data/repositories/quest_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/hub_misi_hero_cards.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/journey/presentation/views/journey_view.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';
import 'package:viaja_app/features/league/presentation/views/league_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/mission_history/presentation/utils/mission_history_formatters.dart';
import 'package:viaja_app/features/mission_history/presentation/view_models/mission_history_view_model.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';
import 'package:viaja_app/core/config/sample_data.dart';

class HubMisiView extends ConsumerWidget {
  final bool showBackButton;

  const HubMisiView({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hubMisiViewModelProvider);
    final viewModel = ref.read(hubMisiViewModelProvider.notifier);
    final userProgress = ref.watch(userProgressProvider);
    final avatarPath = ref.watch(
      profileViewModelProvider.select(
        (profileState) => profileState.userProfile.avatarPath,
      ),
    );
    final leagueState = ref.watch(leagueViewModelProvider);
    final journeyState = ref.watch(journeyViewModelProvider);
    final streakState = ref.watch(streakViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.brandBlue,
        elevation: 0,
        surfaceTintColor: AppColors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          'Hub Misi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildMergedLeagueCard(
              context,
              userProgress,
              leagueState,
              streakState,
              avatarPath,
            ),
            _buildTwoWeeklyStatCards(context, journeyState, streakState),
            const EventHeroCard(placement: EventHeroPlacement.hubMisi),
            _buildOngoingMissionCard(context, ref, state),
            const DailyMissionSection(),
            _buildRegionalMissionsSection(context, state, viewModel, ref),
            _buildCompletedMissionsSection(context, ref),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  String _rankDeltaLabel(LeagueState league) {
    final delta = league.rankDelta;
    if (delta > 0) return 'naik $delta peringkat';
    if (delta < 0) return 'turun ${-delta} peringkat';
    return 'peringkat tetap';
  }

  Widget _buildMergedLeagueCard(
    BuildContext context,
    UserProgress userProgress,
    LeagueState league,
    StreakState streak,
    String avatarPath,
  ) {
    return HubLeagueHeroCard(
      userProgress: userProgress,
      league: league,
      streak: streak,
      avatarPath: avatarPath,
      rankDeltaLabel: _rankDeltaLabel(league),
      onTap: () => LeagueSheet.show(context),
      onStreakTap: () => _openStreak(context),
    );
  }

  void _openStreak(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const StreakView()));
  }

  void _openJourney(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const JourneyView()));
  }

  Widget _buildTwoWeeklyStatCards(
    BuildContext context,
    JourneyState journey,
    StreakState streak,
  ) {
    return HubWeeklyStatCards(
      journey: journey,
      streak: streak,
      onJourneyTap: () => _openJourney(context),
      onStreakTap: () => _openStreak(context),
    );
  }

  void _showMissionNotReadySnackBar(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Misi ini belum siap dimainkan',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navyDarkText,
        ),
      );
  }

  /// Opens a quest in Explore: server quests focus their destination on the
  /// map; sample quests just switch to the Explore tab.
  void _openQuest(BuildContext context, WidgetRef ref, QuestItem quest) {
    if (quest.waypointCount <= 0) {
      _showMissionNotReadySnackBar(context);
      return;
    }
    final serverId = quest.destinationId;
    if (serverId != null) {
      final localId = ref
          .read(destinationDirectoryProvider)
          .localIdForServerId(serverId);
      if (localId == null ||
          ref
                  .read(explorationRepositoryProvider)
                  .getDestinationById(localId) ==
              null) {
        _showMissionNotReadySnackBar(context);
        return;
      }
      ref.read(explorationFocusDestinationProvider.notifier).focus(localId);
    } else if (!SampleData.enabled) {
      _showMissionNotReadySnackBar(context);
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    ref.read(homeViewModelProvider.notifier).setNavIndex(1);
  }

  /// The quest photo: the server image when there is one, with the asset as
  /// placeholder and fallback.
  Widget _questImage(QuestItem quest, double size) {
    final path =
        quest.imageUrl ??
        quest.imagePath ??
        QuestRemoteRepository.fallbackImage;
    return AppPathImage(
      path: path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      fallback: Container(
        width: size,
        height: size,
        color: AppColors.slateDivider,
        child: const Icon(Icons.image, color: AppColors.slateTextMuted),
      ),
    );
  }

  Widget _buildOngoingMissionCard(
    BuildContext context,
    WidgetRef ref,
    HubMisiState state,
  ) {
    if (!state.isServerBacked) {
      return SampleData.enabled
          ? _buildSampleOngoingCard(context, ref)
          : const SizedBox.shrink();
    }
    final quest = state.ongoingQuest;
    if (quest == null) return const SizedBox.shrink();
    final percent = (quest.progressRatio * 100).round();
    return Container(
      key: const ValueKey('hub-misi-ongoing-card'),
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ViajaChip(
            label: 'SEDANG BERJALAN',
            backgroundColor: AppColors.rewardAmberPastel,
            textColor: AppColors.rewardAmberText,
            fontSize: 10,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _questImage(quest, 60),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    if (quest.subtitle.isNotEmpty)
                      Text(
                        quest.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextMuted,
                        ),
                      ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: quest.progressRatio,
                        minHeight: 5,
                        backgroundColor: AppColors.slateDivider,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.brandBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Waypoint ${quest.currentProgress} dari ${quest.maxProgress}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ViajaChip(
            label: '+${quest.xpReward} XP',
            backgroundColor: AppColors.rewardAmberPastel,
            textColor: AppColors.rewardAmberText,
            fontSize: 10,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: () => _openQuest(context, ref, quest),
              icon: const Icon(
                Icons.play_arrow_rounded,
                size: 18,
                color: AppColors.cardWhite,
              ),
              label: Text(
                'Lanjutkan Misi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Signed out / offline: the sample "Tantangan Borobudur" card.
  Widget _buildSampleOngoingCard(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ViajaChip(
                label: 'SEDANG BERJALAN',
                backgroundColor: AppColors.rewardAmberPastel,
                textColor: AppColors.rewardAmberText,
                fontSize: 10,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Tantangan #01',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slateTextMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AppPathImage(
                  path: '/storage/destinations/borobudur.jpg',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  fallback: Container(
                    width: 60,
                    height: 60,
                    color: AppColors.slateDivider,
                    child: const Icon(
                      Icons.image,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tantangan Borobudur',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTextDark,
                      ),
                    ),
                    Text(
                      'Mode Tantangan · Sisa 01:49:30',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.slateTextMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 5,
                        backgroundColor: AppColors.slateDivider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.brandBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Waypoint 3 dari 5',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                        Text(
                          '60%',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ViajaChip(
                label: '+1.200 XP',
                backgroundColor: AppColors.rewardAmberPastel,
                textColor: AppColors.rewardAmberText,
                fontSize: 10,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.stars_rounded,
                color: AppColors.rewardAmberDark,
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Lencana: Borobudur Master Kuil',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateTextDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ViajaChip(
                label: 'Legendary',
                backgroundColor: AppColors.rarityLegendaryPastel,
                textColor: AppColors.rarityLegendaryText,
                fontSize: 9,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
                ref.read(homeViewModelProvider.notifier).setNavIndex(1);
              },
              icon: const Icon(
                Icons.play_arrow_rounded,
                size: 18,
                color: AppColors.cardWhite,
              ),
              label: Text(
                'Lanjutkan Misi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandBlue,
                foregroundColor: AppColors.cardWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionalMissionsSection(
    BuildContext context,
    HubMisiState state,
    HubMisiViewModel viewModel,
    WidgetRef ref,
  ) {
    final place = ref.watch(hubSearchedPlaceProvider);
    final quests = ref.watch(hubVisibleQuestsProvider);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Misi di Wilayah Ini',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: RegionDropdownSelector(
              triggerKey: const ValueKey('hub-misi-wilayah'),
              keyPrefix: 'hub-region',
              triggerStyle: RegionDropdownTriggerStyle.prominent,
              label: 'Wilayah',
              countSuffix: 'misi',
              items: state.regionOptions,
              selectedId: place == null
                  ? state.selectedRegion.id
                  : searchedPlaceRegionId,
              selectedLabel: place?.fullName ?? state.selectedRegion.name,
              onSelected: (item) {
                ref.read(hubSearchedPlaceProvider.notifier).clear();
                viewModel.selectRegionById(item.id);
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RegionPlaceActions(
                    keyPrefix: 'hub',
                    hasPlace: place != null,
                    onSearchTap: () => showPlaceSearchSheet(
                      context,
                      near: ref.read(userLocationProvider).effectiveFix.latLng,
                      onPlaceSelected: (picked) => ref
                          .read(hubSearchedPlaceProvider.notifier)
                          .select(picked),
                    ),
                    onClear: () =>
                        ref.read(hubSearchedPlaceProvider.notifier).clear(),
                  ),
                  const SizedBox(width: 4),
                  ViajaChip(
                    label: '${quests.length} misi',
                    backgroundColor: AppColors.brandBluePastel,
                    textColor: AppColors.brandBlue,
                    fontSize: 11,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${quests.length} misi tersedia · urut ${viewModel.getSortLabel(state.selectedSort).toLowerCase()}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _showSortBottomSheet(context, state, viewModel),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          viewModel.getSortLabel(state.selectedSort),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextDark,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppColors.slateTextMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (place != null && quests.isEmpty)
            _buildNearPlaceEmpty()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              itemCount: quests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final quest = quests[index];
                return _buildQuestCard(context, quest, state, viewModel, ref);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildNearPlaceEmpty() {
    return Container(
      key: const ValueKey('hub-misi-empty'),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.travel_explore_rounded,
            size: 28,
            color: AppColors.slateTextLight,
          ),
          const SizedBox(height: 6),
          Text(
            'Belum ada misi di sekitar sini',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Coba cari tempat lain atau kembali ke lokasimu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showSortBottomSheet(
    BuildContext context,
    HubMisiState state,
    HubMisiViewModel viewModel,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.slateBorderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Urutkan Misi',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                const SizedBox(height: 12),
                ...MissionSortOption.values.map((sortOpt) {
                  final isSelected = sortOpt == state.selectedSort;
                  return InkWell(
                    onTap: () {
                      viewModel.setSortOption(sortOpt);
                      Navigator.of(ctx).pop();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandBluePastel.withValues(alpha: 0.5)
                            : AppColors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandBlue
                              : AppColors.slateBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              viewModel.getSortLabel(sortOpt),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.brandBlue
                                    : AppColors.slateTextDark,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.brandBlue,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestCard(
    BuildContext context,
    QuestItem quest,
    HubMisiState state,
    HubMisiViewModel viewModel,
    WidgetRef ref,
  ) {
    final isLocked = quest.isLocked(state.userLevel);
    final showProgress = !quest.isCompleted && quest.currentProgress > 0;
    final hasBadge = quest.badgeTitle != null || quest.badgeRarity != null;

    return InkWell(
      key: ValueKey('hub-quest-${quest.id}'),
      onTap: () {
        if (isLocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Misi ${quest.title} terbuka di Level ${quest.requiredLevel}. Selesaikan misi lain untuk naik level.',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.navyDarkText,
            ),
          );
          return;
        }
        _openQuest(context, ref, quest);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slateBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (quest.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: isLocked
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          ColorFiltered(
                            colorFilter: const ColorFilter.mode(
                              AppColors.slateTextMuted,
                              BlendMode.saturation,
                            ),
                            child: _questImage(quest, 68),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: AppColors.slateTextDark.withValues(
                                alpha: 0.55,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lock_rounded,
                              size: 15,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ],
                      )
                    : _questImage(quest, 68),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isLocked
                          ? AppColors.slateTextMuted
                          : AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    quest.subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isLocked
                          ? AppColors.slateTextLight
                          : AppColors.slateTextMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (quest.isCompleted)
                        ViajaChip(
                          key: ValueKey('hub-quest-done-${quest.id}'),
                          label: 'Selesai',
                          backgroundColor: AppColors.successGreenPastel,
                          textColor: AppColors.successGreenText,
                          fontSize: 9,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                        ),
                      ViajaChip(
                        label: showProgress
                            ? '${quest.currentProgress}/${quest.maxProgress} waypoint'
                            : '${quest.waypointCount} waypoint',
                        backgroundColor: isLocked
                            ? AppColors.slateDivider
                            : AppColors.waypointPastel,
                        textColor: isLocked
                            ? AppColors.slateTextLight
                            : AppColors.waypointText,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                      ),
                      ViajaChip(
                        label: viewModel.formatDuration(quest.durationMinutes),
                        backgroundColor: isLocked
                            ? AppColors.slateDivider
                            : AppColors.durationPastel,
                        textColor: isLocked
                            ? AppColors.slateTextLight
                            : AppColors.durationText,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                      ),
                      _buildDifficultyChip(quest.difficulty, isLocked),
                    ],
                  ),
                  if (showProgress) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      key: ValueKey('hub-quest-progress-${quest.id}'),
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: quest.progressRatio,
                        minHeight: 3,
                        backgroundColor: AppColors.slateDivider,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.brandBlue,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  if (isLocked)
                    Row(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 14,
                          color: AppColors.slateTextLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Butuh Level ${quest.requiredLevel}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slateTextLight,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.slateBorderLight,
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        if (hasBadge) ...[
                          const Icon(
                            Icons.stars_rounded,
                            size: 15,
                            color: AppColors.missionPurple,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Lencana: ${quest.badgeTitle ?? quest.title}',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slateTextDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ] else
                          const Spacer(),
                        if (quest.badgeRarity != null) ...[
                          Flexible(child: _buildRarityChip(quest.badgeRarity!)),
                          const SizedBox(width: 4),
                        ],
                        ViajaChip(
                          label: '+${quest.xpReward} XP',
                          backgroundColor: AppColors.rewardAmberPastel,
                          textColor: AppColors.rewardAmberText,
                          fontSize: 10,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.slateTextLight,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyChip(MissionDifficulty difficulty, bool isLocked) {
    if (isLocked) {
      return ViajaChip(
        label: 'Tantangan',
        backgroundColor: AppColors.slateDivider,
        textColor: AppColors.slateTextLight,
        fontSize: 9,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
    }
    switch (difficulty) {
      case MissionDifficulty.easy:
        return ViajaChip(
          label: 'Mudah',
          backgroundColor: AppColors.difficultyEasyPastel,
          textColor: AppColors.difficultyEasyText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionDifficulty.medium:
        return ViajaChip(
          label: 'Sedang',
          backgroundColor: AppColors.difficultyMediumPastel,
          textColor: AppColors.difficultyMediumText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionDifficulty.hard:
        return ViajaChip(
          label: 'Tantangan',
          backgroundColor: AppColors.difficultyHardPastel,
          textColor: AppColors.difficultyHardText,
          fontSize: 9,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
    }
  }

  Widget _buildRarityChip(MissionRarity rarity) {
    switch (rarity) {
      case MissionRarity.common:
        return ViajaChip(
          label: 'Common',
          backgroundColor: AppColors.rarityCommonPastel,
          textColor: AppColors.rarityCommonText,
          fontSize: 10,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionRarity.rare:
        return ViajaChip(
          label: 'Rare',
          backgroundColor: AppColors.rarityRarePastel,
          textColor: AppColors.rarityRareText,
          fontSize: 10,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionRarity.epic:
        return ViajaChip(
          label: 'Epic',
          backgroundColor: AppColors.rarityEpicPastel,
          textColor: AppColors.rarityEpicText,
          fontSize: 10,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      case MissionRarity.legendary:
        return ViajaChip(
          label: 'Legendary',
          backgroundColor: AppColors.rarityLegendaryPastel,
          textColor: AppColors.rarityLegendaryText,
          fontSize: 10,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
    }
  }

  Widget _buildCompletedMissionsSection(BuildContext context, WidgetRef ref) {
    final history = ref.watch(missionHistoryViewModelProvider);
    final latest = history.latest;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Misi',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slateTextDark,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: const ValueKey('hub-misi-history-card'),
              onTap: () => openMissionHistory(context),
              borderRadius: BorderRadius.circular(16),
              child: Ink(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slateBorder),
                ),
                child: Row(
                  children: [
                    if (latest != null)
                      MissionBadgeMedallion(
                        badge: latest.badge,
                        size: 44,
                        ringColor: AppColors.successGreenPastel,
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.successGreenPastel,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.successGreen,
                          size: 24,
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            latest?.title ?? 'Belum ada misi tuntas',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                          if (latest != null)
                            Text(
                              'Selesai ${MissionHistoryFormatters.shortDate(latest.completedAt)} · +${latest.xpEarned} XP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.successGreenText,
                              ),
                            ),
                          Text(
                            '${history.missions.length} misi tuntas · ${history.badgeCount} lencana',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              color: AppColors.slateTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Lihat Semua →',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandBlue,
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
}
