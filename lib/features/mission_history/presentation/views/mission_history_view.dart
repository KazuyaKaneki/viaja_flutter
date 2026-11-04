import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/mission_history/presentation/view_models/mission_history_view_model.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/presentation/widgets/mission_history_detail_sheet.dart';
import 'package:viaja_app/features/mission_history/presentation/widgets/mission_history_parts.dart';

Future<void> openMissionHistory(BuildContext context) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const MissionHistoryView()));
}

class MissionHistoryView extends ConsumerWidget {
  const MissionHistoryView({super.key});

  void _openDetail(
    BuildContext context,
    WidgetRef ref,
    CompletedMission mission,
  ) {
    showMissionHistoryDetail(
      context,
      mission: mission,
      onShowOnMap: () {
        ref
            .read(explorationFocusDestinationProvider.notifier)
            .focus(mission.destinationId);
        ref.read(homeViewModelProvider.notifier).setNavIndex(1);
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      onOpenBadge: () {
        final badge = ref
            .read(profileViewModelProvider)
            .badgeById(mission.badge.id);
        if (badge != null) BadgeDetailSheet.show(context, badge);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(missionHistoryViewModelProvider);
    final viewModel = ref.read(missionHistoryViewModelProvider.notifier);
    final months = state.months;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(serverMissionHistoryProvider.notifier).refresh();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
        key: const ValueKey('mission-history-scroll'),
        slivers: [
          SliverToBoxAdapter(
            child: MissionHistoryHeader(
              state: state,
              onBack: () => Navigator.of(context).maybePop(),
            ),
          ),
          if (state.missions.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _SectionLabel(
                  title: 'Dinding Cap',
                  caption: 'Ketuk cap untuk membuka ceritanya',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: MissionStampWall(
                missions: state.missions,
                onOpen: (mission) => _openDetail(context, ref, mission),
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: _SectionLabel(
                title: 'Linimasa Misi',
                caption: 'Urut dari yang terbaru',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: MissionHistoryFilterBar(
              state: state,
              onSelected: viewModel.setFilter,
            ),
          ),
          if (months.isEmpty)
            SliverToBoxAdapter(
              child: MissionHistoryEmpty(
                filterLabel: missionHistoryFilterLabel(state.filter),
              ),
            )
          else
            for (final month in months) ...[
              SliverToBoxAdapter(
                child: MissionHistoryMonthHeader(month: month),
              ),
              SliverList.builder(
                itemCount: month.missions.length,
                itemBuilder: (context, index) {
                  final mission = month.missions[index];
                  return MissionHistoryEntry(
                    mission: mission,
                    isLast: index == month.missions.length - 1,
                    onTap: () => _openDetail(context, ref, mission),
                  );
                },
              ),
            ],
          SliverToBoxAdapter(
            child: SizedBox(height: 32 + MediaQuery.of(context).padding.bottom),
          ),
        ],
      ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final String caption;

  const _SectionLabel({required this.title, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.slateTextDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.slateTextMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
