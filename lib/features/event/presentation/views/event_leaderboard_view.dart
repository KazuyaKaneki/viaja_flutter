import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_leaderboard_podium_widget.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_leaderboard_row_widget.dart';

class EventLeaderboardView extends ConsumerStatefulWidget {
  const EventLeaderboardView({super.key});

  @override
  ConsumerState<EventLeaderboardView> createState() =>
      _EventLeaderboardViewState();
}

class _EventLeaderboardViewState extends ConsumerState<EventLeaderboardView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventViewModelProvider);
    final leaderboard = state.leaderboard;
    final topThree = leaderboard
        .where((e) => e.rank > 0 && e.rank <= 3)
        .take(3)
        .toList();
    final podiumKeys = topThree.map((e) => '${e.rank}:${e.name}').toSet();
    final restEntries = leaderboard
        .where((e) => !podiumKeys.contains('${e.rank}:${e.name}'))
        .toList();
    final q = _searchQuery.trim().toLowerCase();
    final visibleEntries = q.isEmpty
        ? restEntries
        : leaderboard
              .where((e) => e.name.toLowerCase().contains(q))
              .toList();
    final currentUser = state.currentUserEntry;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.eventBackgroundDark,
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: _buildLandscapeHeader(
                context,
                state.activeBabak.totalParticipants,
                roundTitle: state.activeBabak.roundTitle,
              ),
            ),
            Positioned.fill(
              top: 170,
              child: ResponsiveCenter(
                maxWidth: 960,
                child: ClippedSheetSurface(
                  color: AppColors.eventSurfaceDark,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border.all(
                  color: AppColors.eventCardBorder,
                  width: 1,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          await ref
                              .read(eventViewModelProvider.notifier)
                              .refreshFromServer();
                        },
                        child: leaderboard.isEmpty
                            ? ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.sizeOf(context).height,
                                    child: _buildEmptyState(),
                                  ),
                                ],
                              )
                            : CustomScrollView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverToBoxAdapter(
                                  child: EventLeaderboardPodiumWidget(
                                    topThree: topThree,
                                  ),
                                ),
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      14,
                                      20,
                                      6,
                                    ),
                                    child: TextField(
                                      controller: _searchController,
                                      onChanged: (val) =>
                                          setState(() => _searchQuery = val),
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: AppColors.cardWhite,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Cari nama peserta…',
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          color: AppColors.cardWhite.withValues(
                                            alpha: 0.55,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search_rounded,
                                          size: 19,
                                          color: AppColors.cardWhite.withValues(
                                            alpha: 0.7,
                                          ),
                                        ),
                                        suffixIcon: _searchQuery.isEmpty
                                            ? null
                                            : IconButton(
                                                tooltip: 'Hapus pencarian',
                                                icon: Icon(
                                                  Icons.close_rounded,
                                                  size: 18,
                                                  color: AppColors.cardWhite
                                                      .withValues(alpha: 0.7),
                                                ),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(
                                                    () => _searchQuery = '',
                                                  );
                                                },
                                              ),
                                        filled: true,
                                        fillColor: AppColors.cardWhite
                                            .withValues(alpha: 0.08),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.cardWhite
                                                .withValues(alpha: 0.15),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.cardWhite
                                                .withValues(alpha: 0.15),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (visibleEntries.isNotEmpty) ...[
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        10,
                                        20,
                                        10,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'PENJELAJAH LAINNYA',
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.8,
                                                color: AppColors.cardWhite
                                                    .withValues(alpha: 0.7),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.info_outline_rounded,
                                                size: 13,
                                                color: AppColors.slateTextMuted,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Kunci & progres',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                  color:
                                                      AppColors.slateTextMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SliverList(
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      return EventLeaderboardRowWidget(
                                        entry: visibleEntries[index],
                                      );
                                    }, childCount: visibleEntries.length),
                                  ),
                                ] else if (q.isNotEmpty)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 28,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Peserta tidak ditemukan.',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: AppColors.cardWhite
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 96),
                                ),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: ResponsiveCenter(
                  maxWidth: 960,
                  child: _buildStickyUserBar(currentUser),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscapeHeader(
    BuildContext context,
    int totalParticipants, {
    String roundTitle = '',
  }) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: AppColors.eventCardDark),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.black.withValues(alpha: 0.65),
                AppColors.eventBackgroundDark.withValues(alpha: 0.85),
                AppColors.eventBackgroundDark,
              ],
            ),
          ),
        ),
        SafeArea(
          child: ResponsiveCenter(
            maxWidth: 960,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => AppNav.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.cardWhite,
                        size: 20,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardWhite.withValues(
                          alpha: 0.15,
                        ),
                        shape: const CircleBorder(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  roundTitle.isNotEmpty
                      ? roundTitle
                      : 'KLASEMEN EVENT',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.infoCyan,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Klasemen',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Diperbarui baru saja · $totalParticipants penjelajah',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.cardWhite.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyUserBar(EventLeaderboardEntry currentUser) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.infoCyan, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              currentUser.rank.toString(),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.infoCyan,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.eventSurfaceDark,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.infoCyan.withValues(alpha: 0.5),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              currentUser.initials,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentUser.name,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${currentUser.locationsCompleted} dari 3 Lokasi',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: AppColors.slateTextLight,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${currentUser.keysCount} Kunci',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: currentUser.keysCount > 0
                      ? AppColors.rewardAmber
                      : AppColors.cardWhite,
                ),
              ),
              if (currentUser.timingSubtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  currentUser.timingSubtitle!,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: currentUser.keysCount == 3
                        ? AppColors.infoCyan
                        : AppColors.slateTextLight,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.eventCardDark,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.eventCardBorder),
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.slateTextMuted,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada penjelajah di klasemen',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Mulai jelajahi pos dan jadilah yang pertama memperoleh kunci!',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.slateTextLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
