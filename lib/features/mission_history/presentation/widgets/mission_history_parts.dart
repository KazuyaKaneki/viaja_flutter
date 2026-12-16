import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/mission_history/presentation/utils/mission_history_formatters.dart';
import 'package:viaja_app/features/mission_history/presentation/view_models/mission_history_view_model.dart';

Color missionHistoryCategoryColor(MissionHistoryCategory category) {
  switch (category) {
    case MissionHistoryCategory.budaya:
      return AppColors.brandBlue;
    case MissionHistoryCategory.alam:
      return AppColors.infoCyanDark;
    case MissionHistoryCategory.bahari:
      return AppColors.brandBlueDark;
  }
}

String missionHistoryFilterLabel(MissionHistoryFilter filter) {
  switch (filter) {
    case MissionHistoryFilter.all:
      return 'Semua';
    case MissionHistoryFilter.budaya:
      return 'Budaya';
    case MissionHistoryFilter.alam:
      return 'Alam';
    case MissionHistoryFilter.bahari:
      return 'Bahari';
  }
}

class MissionHistoryHeader extends StatelessWidget {
  final MissionHistoryState state;
  final VoidCallback onBack;

  const MissionHistoryHeader({
    super.key,
    required this.state,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.homeSecondaryHeroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: top + 6,
            child: Transform.rotate(
              angle: -0.22,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.cardWhite.withValues(alpha: 0.08),
                    width: 10,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.public_rounded,
                  size: 72,
                  color: AppColors.cardWhite.withValues(alpha: 0.06),
                ),
              ),
            ),
          ),
          ResponsiveCenter(
            maxWidth: 1080,
            padding: EdgeInsets.fromLTRB(
              ResponsiveLayout.isTabletOrDesktop(context)
                  ? ResponsiveLayout.horizontalPadding(context) - 12
                  : 12,
              top + 6,
              ResponsiveLayout.horizontalPadding(context),
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('mission-history-back'),
                      onPressed: onBack,
                      tooltip: 'Kembali',
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.cardWhite,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Riwayat Misi',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PASPOR JELAJAH',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmber,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.missions.length} cap misi terkumpul',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Setiap misi tuntas tercetak sebagai cap di paspormu.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.cardWhite.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    children: [
                      _HeaderStat(
                        icon: Icons.flash_on_rounded,
                        value: AppNumberFormatter.formatThousands(
                          state.totalXp,
                        ),
                        label: 'XP diraih',
                        accent: AppColors.rewardAmber,
                      ),
                      const SizedBox(width: 8),
                      _HeaderStat(
                        icon: Icons.military_tech_rounded,
                        value: '${state.badgeCount}',
                        label: 'Lencana',
                        accent: AppColors.cardWhite,
                      ),
                      if (state.totalKm > 0) ...[
                        const SizedBox(width: 8),
                        _HeaderStat(
                          icon: Icons.route_rounded,
                          value: AppNumberFormatter.formatDistanceKm(
                            state.totalKm,
                          ),
                          label: 'Ditempuh',
                          accent: AppColors.cardWhite,
                        ),
                      ],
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
}

class _HeaderStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  const _HeaderStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
        decoration: BoxDecoration(
          color: AppColors.cardWhite.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardWhite.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.cardWhite,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                color: AppColors.cardWhite.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MissionPassportStamp extends StatelessWidget {
  final CompletedMission mission;
  final double size;
  final double tilt;

  const MissionPassportStamp({
    super.key,
    required this.mission,
    this.size = 92,
    this.tilt = 0,
  });

  @override
  Widget build(BuildContext context) {
    final ink = missionHistoryCategoryColor(mission.category);
    return Transform.rotate(
      angle: tilt,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _StampRingPainter(color: ink),
          child: Padding(
            padding: EdgeInsets.all(size * 0.13),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MissionBadgeMedallion(
                  badge: mission.badge,
                  size: size * 0.32,
                  ringColor: context.cardBg,
                ),
                SizedBox(height: size * 0.02),
                // Nama destinasi, supaya tiap cap bisa dibedakan.
                Text(
                  (mission.destinationName.trim().isEmpty
                          ? mission.badge.name
                          : mission.destinationName)
                      .toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: size * 0.08,
                    height: 1.15,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                Text(
                  '${MissionHistoryFormatters.stampDay(mission.completedAt)} '
                  '${MissionHistoryFormatters.stampMonth(mission.completedAt)} '
                  '${mission.completedAt.year}',
                  maxLines: 1,
                  style: GoogleFonts.poppins(
                    fontSize: size * 0.075,
                    fontWeight: FontWeight.w600,
                    color: ink.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StampRingPainter extends CustomPainter {
  final Color color;

  const _StampRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final fill = Paint()..color = color.withValues(alpha: 0.06);
    canvas.drawCircle(center, radius - 1, fill);
    final outer = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 1.5, outer);
    final dash = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const segments = 36;
    final inner = radius - 6;
    for (var i = 0; i < segments; i++) {
      final start = (i / segments) * 2 * math.pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: inner),
        start,
        (math.pi / segments),
        false,
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StampRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

class MissionStampWall extends StatelessWidget {
  final List<CompletedMission> missions;
  final ValueChanged<CompletedMission> onOpen;

  const MissionStampWall({
    super.key,
    required this.missions,
    required this.onOpen,
  });

  static const List<double> _tilts = [-0.12, 0.08, -0.05, 0.11, -0.09, 0.04];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        key: const ValueKey('mission-history-stamp-wall'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: missions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final mission = missions[index];
          return Semantics(
            button: true,
            label: 'Cap ${mission.title}',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('mission-stamp-${mission.id}'),
                customBorder: const CircleBorder(),
                onTap: () => onOpen(mission),
                child: MissionPassportStamp(
                mission: mission,
                size: 100,
                tilt: _tilts[index % _tilts.length],
              ),
            ),
          ),
        );
        },
      ),
    );
  }
}

class MissionHistoryFilterBar extends StatelessWidget {
  final MissionHistoryState state;
  final ValueChanged<MissionHistoryFilter> onSelected;

  const MissionHistoryFilterBar({
    super.key,
    required this.state,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final filter in MissionHistoryFilter.values) ...[
            _FilterChip(
              key: ValueKey('mission-history-filter-${filter.name}'),
              label: missionHistoryFilterLabel(filter),
              count: state.countFor(filter),
              selected: state.filter == filter,
              onTap: () => onSelected(filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeFg = context.isDarkMode
        ? const Color(0xFF082F49)
        : AppColors.cardWhite;
    return Material(
      color: selected ? context.brandColor : context.cardBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? context.brandColor : context.borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? activeFg : context.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? activeFg.withValues(alpha: 0.8)
                      : context.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MissionHistoryMonthHeader extends StatelessWidget {
  final MissionHistoryMonth month;

  const MissionHistoryMonthHeader({super.key, required this.month});

  @override
  Widget build(BuildContext context) {
    final xp = month.missions.fold<int>(0, (sum, m) => sum + m.xpEarned);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MissionHistoryFormatters.month(month.month),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  '${month.missions.length} misi · +${AppNumberFormatter.formatThousands(xp)} XP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MissionHistoryEntry extends StatelessWidget {
  final CompletedMission mission;
  final bool isLast;
  final VoidCallback onTap;

  const MissionHistoryEntry({
    super.key,
    required this.mission,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = missionHistoryCategoryColor(mission.category);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                const SizedBox(height: 14),
                Text(
                  MissionHistoryFormatters.stampDay(mission.completedAt),
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  MissionHistoryFormatters.stampMonth(mission.completedAt),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.cardBg, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 4),
                      color: context.borderColor,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 20, bottom: 12),
              child: Material(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  key: ValueKey('mission-history-entry-${mission.id}'),
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AppPathImage(
                                  path: mission.imagePath,
                                  width: 66,
                                  height: 74,
                                  fallback: Container(
                                    width: 66,
                                    height: 74,
                                    color: context.dividerColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 34),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        mission.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          height: 1.25,
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        mission.destinationName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: context.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 4,
                                        runSpacing: 4,
                                        children: [
                                          if (mission.duration > Duration.zero)
                                            _MiniFact(
                                              icon: Icons.timer_outlined,
                                              label:
                                                  MissionHistoryFormatters.duration(
                                                    mission.duration,
                                                  ),
                                            ),
                                          _MiniFact(
                                            icon: Icons.flag_rounded,
                                            label:
                                                '${mission.waypointCount} titik',
                                          ),
                                          _MiniFact(
                                            icon: Icons.flash_on_rounded,
                                            label: '+${mission.xpEarned} XP',
                                            highlight: true,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Transform.rotate(
                            angle: 0.18,
                            child: MissionBadgeMedallion(
                              badge: mission.badge,
                              size: 34,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniFact extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _MiniFact({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = highlight
        ? (context.isDarkMode
              ? AppColors.rewardAmber
              : AppColors.rewardAmberText)
        : context.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: highlight
            ? (context.isDarkMode
                  ? AppColors.rewardAmber.withValues(alpha: 0.16)
                  : AppColors.rewardAmberPastel)
            : context.dividerColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class MissionHistoryEmpty extends StatelessWidget {
  final String filterLabel;

  const MissionHistoryEmpty({super.key, required this.filterLabel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('mission-history-empty'),
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 24),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: context.borderColor, width: 2),
            ),
            child: Icon(
              Icons.approval_rounded,
              size: 36,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            filterLabel == missionHistoryFilterLabel(MissionHistoryFilter.all)
                ? 'Belum ada cap misi'
                : 'Belum ada cap $filterLabel',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            filterLabel == missionHistoryFilterLabel(MissionHistoryFilter.all)
                ? 'Tuntaskan misi pertamamu untuk mengisi halaman paspormu.'
                : 'Tuntaskan misi di destinasi kategori ini untuk mengisi halaman paspormu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
