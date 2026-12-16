import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/expedition/speed_leaderboard_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';

class SpeedBoardFilterNotifier extends Notifier<SpeedBoardFilter> {
  @override
  SpeedBoardFilter build() => SpeedBoardFilter.all;

  void select(SpeedBoardFilter filter) => state = filter;
}

final speedBoardFilterProvider =
    NotifierProvider.autoDispose<SpeedBoardFilterNotifier, SpeedBoardFilter>(
      SpeedBoardFilterNotifier.new,
    );

class EventSpeedLeaderboardView extends ConsumerWidget {
  const EventSpeedLeaderboardView({super.key});

  List<EventLeaderboardEntry> _filtered(
    List<EventLeaderboardEntry> entries,
    SpeedBoardFilter filter,
  ) {
    switch (filter) {
      case SpeedBoardFilter.all:
        return entries;
      case SpeedBoardFilter.finished:
        return entries.where((e) => e.hasCompletedAll).toList();
      case SpeedBoardFilter.onTheWay:
        return entries
            .where((e) => e.keysCount > 0 && !e.hasCompletedAll)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventViewModelProvider);
    final filter = ref.watch(speedBoardFilterProvider);
    final total = state.totalDestinations;
    final sorted = List<EventLeaderboardEntry>.of(state.leaderboard)
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final podium = sorted.where((e) => e.rank > 0 && e.rank <= 3).toList();
    final podiumNames = podium.map((e) => '${e.rank}:${e.name}').toSet();
    final rest = _filtered(
      sorted,
      filter,
    ).where((e) => !podiumNames.contains('${e.rank}:${e.name}')).toList();
    final me = state.currentUserEntry;
    final isCompleted = state.activeBabak.status == EventStatus.completed;
    final finishedCount = sorted.where((e) => e.hasCompletedAll).length;
    final firstZeroIndex = rest.indexWhere((e) => e.keysCount == 0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.pageBg,
        bottomNavigationBar: _MyStandingBar(
          entry: me,
          total: total,
          onBack: () => AppNav.maybePop(context),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await ref.read(eventViewModelProvider.notifier).refreshFromServer();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _BoardHeader(
                title: state.activeBabak.title,
                participants: state.activeBabak.totalParticipants,
                isCompleted: isCompleted,
                podium: podium,
                total: total,
                onInfo: () => EventKetentuanDialog.show(
                  context,
                  terms: state.activeBabak.terms,
                  eventTitle: state.activeBabak.title,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveCenter(
                maxWidth: 960,
                padding: EdgeInsets.fromLTRB(
                  ResponsiveLayout.horizontalPadding(context),
                  16,
                  ResponsiveLayout.horizontalPadding(context),
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RuleNote(total: total, finishedCount: finishedCount),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: 'Semua',
                        selected: filter == SpeedBoardFilter.all,
                        onTap: () => ref
                            .read(speedBoardFilterProvider.notifier)
                            .select(SpeedBoardFilter.all),
                      ),
                      _FilterChip(
                        label: 'Sudah selesai',
                        selected: filter == SpeedBoardFilter.finished,
                        onTap: () => ref
                            .read(speedBoardFilterProvider.notifier)
                            .select(SpeedBoardFilter.finished),
                      ),
                      _FilterChip(
                        label: 'Dalam perjalanan',
                        selected: filter == SpeedBoardFilter.onTheWay,
                        onTap: () => ref
                            .read(speedBoardFilterProvider.notifier)
                            .select(SpeedBoardFilter.onTheWay),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: rest.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Text(
                              'Belum ada penjelajah di kategori ini.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: context.textMuted,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < rest.length; i++) ...[
                                if (i == firstZeroIndex && i > 0)
                                  const _ZeroDivider(),
                                SpeedBoardRow(
                                  key: ValueKey('speed-row-${rest[i].name}'),
                                  entry: rest[i],
                                  total: total,
                                  highlight: rest[i].isCurrentUser,
                                ),
                              ],
                            ],
                          ),
                  ),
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
}

class _BoardHeader extends StatelessWidget {
  final String title;
  final int participants;
  final bool isCompleted;
  final List<EventLeaderboardEntry> podium;
  final int total;
  final VoidCallback onInfo;

  const _BoardHeader({
    required this.title,
    required this.participants,
    required this.isCompleted,
    required this.podium,
    required this.total,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        ResponsiveLayout.horizontalPadding(context),
        top + 10,
        ResponsiveLayout.horizontalPadding(context),
        0,
      ),
      child: ResponsiveCenter(
        maxWidth: 960,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            children: [
              _HeaderButton(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: 'Kembali',
                onTap: () => AppNav.maybePop(context),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Klasemen',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      isCompleted ? 'Hasil akhir · $title' : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.infoCyan,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderButton(
                icon: Icons.info_outline_rounded,
                tooltip: 'Ketentuan event',
                onTap: onInfo,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: EventHeroGlassChip(
              icon: Icons.groups_rounded,
              label:
                  '${AppNumberFormatter.formatThousands(participants)} penjelajah · diperbarui baru saja',
            ),
          ),
          const SizedBox(height: 18),
          SpeedBoardPodium(topThree: podium, total: total),
        ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: context.isDarkMode
                  ? context.textPrimary
                  : AppColors.eventNavyStart,
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleNote extends StatelessWidget {
  final int total;
  final int finishedCount;

  const _RuleNote({required this.total, required this.finishedCount});

  @override
  Widget build(BuildContext context) {
    final accent = context.isDarkMode
        ? context.brandColor
        : AppColors.eventNavyEnd;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.brandColor.withValues(alpha: 0.14)
            : AppColors.eventNavyTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 20,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  height: 1.45,
                  color: context.textPrimary,
                ),
                children: [
                  const TextSpan(
                    text:
                        'Diurutkan dari poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir. Banyak peserta bisa mengklaim pos yang sama. ',
                  ),
                  TextSpan(
                    text: '$finishedCount penjelajah sudah selesai.',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = context.isDarkMode
        ? context.brandColor
        : AppColors.eventNavyEnd;
    final activeFg = context.isDarkMode
        ? const Color(0xFF082F49)
        : AppColors.cardWhite;
    return Material(
      color: selected ? activeBg : context.cardBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeBg : context.borderColor,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? activeFg : context.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZeroDivider extends StatelessWidget {
  const _ZeroDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: EventHeroDashedLine(
              color: context.borderLight,
              dash: 4,
              gap: 4,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Belum menemukan kode',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
          ),
          Expanded(
            child: EventHeroDashedLine(
              color: context.borderLight,
              dash: 4,
              gap: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class _MyStandingBar extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final int total;
  final VoidCallback onBack;

  const _MyStandingBar({
    required this.entry,
    required this.total,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      decoration: BoxDecoration(
        color: context.cardBg,
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.3)
                : AppColors.shadowLight,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ResponsiveCenter(
        maxWidth: 720,
        child: Row(
          children: [
          Expanded(
            child: SpeedBoardRow(
              key: const ValueKey('speed-row-me-sticky'),
              entry: entry,
              total: total,
              highlight: true,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: onBack,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.isDarkMode
                    ? context.brandColor
                    : AppColors.eventNavyEnd,
                foregroundColor: context.isDarkMode
                    ? const Color(0xFF082F49)
                    : AppColors.cardWhite,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Rute'),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
