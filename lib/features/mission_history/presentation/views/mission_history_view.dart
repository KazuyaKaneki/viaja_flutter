import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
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
    builder: (_) => const MissionHistoryView(),
  );
}

class MissionHistoryView extends ConsumerStatefulWidget {
  const MissionHistoryView({super.key});

  @override
  ConsumerState<MissionHistoryView> createState() => _MissionHistoryViewState();
}

class _MissionHistoryViewState extends ConsumerState<MissionHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(
    BuildContext context,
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
        AppNav.popToRoot(context, goLocation: AppRoutes.tabPath(1));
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
  Widget build(BuildContext context) {
    final state = ref.watch(missionHistoryViewModelProvider);
    final viewModel = ref.read(missionHistoryViewModelProvider.notifier);
    final q = _searchQuery.trim().toLowerCase();
    final months = q.isEmpty
        ? state.months
        : [
            for (final month in state.months)
              if (month.missions.any(
                (m) =>
                    m.title.toLowerCase().contains(q) ||
                    m.destinationName.toLowerCase().contains(q),
              ))
                MissionHistoryMonth(
                  month: month.month,
                  missions: month.missions
                      .where(
                        (m) =>
                            m.title.toLowerCase().contains(q) ||
                            m.destinationName.toLowerCase().contains(q),
                      )
                      .toList(),
                ),
          ];
    final isWide = ResponsiveLayout.isTabletOrDesktop(context);
    final horizontalPad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      backgroundColor: context.pageBg,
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
                onBack: () => AppNav.maybePop(context),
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
                    onOpen: (mission) => _openDetail(context, mission),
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
            if (state.missions.isNotEmpty)
              SliverToBoxAdapter(
                child: ResponsiveCenter(
                  maxWidth: 1080,
                  padding: EdgeInsets.fromLTRB(
                    isWide ? horizontalPad : 20,
                    10,
                    isWide ? horizontalPad : 20,
                    4,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: context.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari misi atau destinasi…',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: context.textMuted,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: context.textMuted,
                      ),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: context.textMuted,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            ),
                      filled: true,
                      fillColor: context.cardBg,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: context.borderColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: context.borderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: context.brandColor,
                          width: 1.4,
                        ),
                      ),
                    ),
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
                        onTap: () => _openDetail(context, mission),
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
            color: context.textPrimary,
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
                color: context.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
