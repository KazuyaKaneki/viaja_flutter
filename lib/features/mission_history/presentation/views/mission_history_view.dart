import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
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

void openMissionHistory(BuildContext context) {
  AppNav.push(
    context,
    AppRoutes.missionHistory,
    fallback: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const MissionHistoryView())),
  );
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
    final isWide = ResponsiveLayout.isTabletOrDesktop(context);
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);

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
                child: ResponsiveCenter(
                  maxWidth: 1080,
                  padding: EdgeInsets.fromLTRB(
                    isWide ? horizontalPad : 20,
                    18,
                    isWide ? horizontalPad : 20,
                    0,
                  ),
                  child: const _SectionLabel(
                    title: 'Dinding Cap',
                    caption: 'Ketuk cap untuk membuka ceritanya',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ResponsiveCenter(
                  maxWidth: 1080,
                  child: MissionStampWall(
                    missions: state.missions,
                    onOpen: (mission) => _openDetail(context, ref, mission),
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: ResponsiveCenter(
                maxWidth: 1080,
                padding: EdgeInsets.fromLTRB(
                  isWide ? horizontalPad : 20,
                  10,
                  isWide ? horizontalPad : 20,
                  10,
                ),
                child: const _SectionLabel(
                  title: 'Linimasa Misi',
                  caption: 'Urut dari yang terbaru',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveCenter(
                maxWidth: 1080,
                child: MissionHistoryFilterBar(
                  state: state,
                  onSelected: viewModel.setFilter,
                ),
              ),
            ),
            if (months.isEmpty)
              SliverToBoxAdapter(
                child: ResponsiveCenter(
                  maxWidth: 1080,
                  child: MissionHistoryEmpty(
                    filterLabel: missionHistoryFilterLabel(state.filter),
                  ),
                ),
              )
            else
              for (final month in months) ...[
                SliverToBoxAdapter(
                  child: ResponsiveCenter(
                    maxWidth: 1080,
                    child: MissionHistoryMonthHeader(month: month),
                  ),
                ),
                if (isWide)
                  SliverList.builder(
                    itemCount: (month.missions.length / 2).ceil(),
                    itemBuilder: (context, rowIndex) {
                      final leftIdx = rowIndex * 2;
                      final rightIdx = leftIdx + 1;
                      final hasRight = rightIdx < month.missions.length;
                      return ResponsiveCenter(
                        maxWidth: 1080,
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPad - 12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: MissionHistoryEntry(
                                mission: month.missions[leftIdx],
                                isLast: true,
                                onTap: () => _openDetail(
                                  context,
                                  ref,
                                  month.missions[leftIdx],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: hasRight
                                  ? MissionHistoryEntry(
                                      mission: month.missions[rightIdx],
                                      isLast: true,
                                      onTap: () => _openDetail(
                                        context,
                                        ref,
                                        month.missions[rightIdx],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                else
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
