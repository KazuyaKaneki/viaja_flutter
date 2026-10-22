import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';

class StreakCalendarCard extends StatelessWidget {
  final StreakState state;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const StreakCalendarCard({
    super.key,
    required this.state,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  static const double _rowHeight = 40;
  static const double _rowGap = 8;
  static const double _bandHeight = 38;

  @override
  Widget build(BuildContext context) {
    final weeks = _buildWeeks(state.visibleMonth);
    return StreakCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  StreakFormatters.monthYear(state.visibleMonth),
                  key: const ValueKey('streak-calendar-month'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              _MonthNavButton(
                key: const ValueKey('streak-calendar-prev'),
                icon: Icons.chevron_left_rounded,
                tooltip: 'Bulan sebelumnya',
                onTap: onPreviousMonth,
              ),
              const SizedBox(width: 8),
              _MonthNavButton(
                key: const ValueKey('streak-calendar-next'),
                icon: Icons.chevron_right_rounded,
                tooltip: 'Bulan berikutnya',
                onTap: onNextMonth,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: streakWeekdayLabels
                .map(
                  (label) => Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slateTextLight,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cellWidth = constraints.maxWidth / 7;
              return Column(
                children: [
                  for (var i = 0; i < weeks.length; i++) ...[
                    if (i > 0) const SizedBox(height: _rowGap),
                    _buildWeekRow(weeks[i], cellWidth),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: AppColors.slateDivider),
          const SizedBox(height: 12),
          _buildLegend(),
        ],
      ),
    );
  }

  List<List<DateTime?>> _buildWeeks(DateTime month) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }

  List<(int, int)> _bandSegments(List<DateTime?> week) {
    final segments = <(int, int)>[];
    int? start;
    for (var i = 0; i < week.length; i++) {
      final day = week[i];
      final active = day != null && state.isActive(day);
      if (active) {
        start ??= i;
      } else if (start != null) {
        segments.add((start, i - 1));
        start = null;
      }
    }
    if (start != null) segments.add((start, week.length - 1));
    return segments;
  }

  Widget _buildWeekRow(List<DateTime?> week, double cellWidth) {
    const inset = 2.0;
    return SizedBox(
      height: _rowHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (start, end) in _bandSegments(week))
            Positioned(
              left: start * cellWidth + inset,
              width: (end - start + 1) * cellWidth - inset * 2,
              top: (_rowHeight - _bandHeight) / 2,
              height: _bandHeight,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.streakBandGradient,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(color: AppColors.streakPeach, spreadRadius: 4),
                  ],
                ),
              ),
            ),
          Row(
            children: week
                .map((day) => Expanded(child: _buildDayCell(day)))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime? day) {
    if (day == null) return const SizedBox.shrink();
    final isActive = state.isActive(day);
    final isToday = state.isToday(day);
    final isTarget = state.isTargetDay(day);
    final isFuture = state.isFuture(day);

    final Color textColor;
    final FontWeight weight;
    if (isToday) {
      textColor = AppColors.streakOrangeDark;
      weight = FontWeight.w700;
    } else if (isActive) {
      textColor = AppColors.streakEmberText;
      weight = FontWeight.w700;
    } else if (isFuture) {
      textColor = AppColors.slateBorderLight;
      weight = FontWeight.w500;
    } else {
      textColor = AppColors.slateTextLight;
      weight = FontWeight.w500;
    }

    final number = Text(
      '${day.day}',
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: weight,
        color: textColor,
        height: 1.2,
      ),
    );

    return Stack(
      key: ValueKey('streak-calendar-day-${day.year}-${day.month}-${day.day}'),
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (isToday)
          Container(
            width: _bandHeight,
            height: _bandHeight,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.streakOrangeDark, width: 2),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(top: isTarget ? 10 : 0),
          child: number,
        ),
        if (isTarget)
          const Positioned(
            top: 1,
            child: Icon(
              Icons.flag_rounded,
              key: ValueKey('streak-calendar-target-flag'),
              size: 13,
              color: AppColors.streakTargetFlag,
            ),
          ),
      ],
    );
  }

  Widget _buildLegend() {
    final labelStyle = GoogleFonts.poppins(
      fontSize: 12,
      color: AppColors.streakBodyText,
    );
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _legendItem(
          Container(
            width: 22,
            height: 12,
            decoration: BoxDecoration(
              gradient: AppColors.streakBandGradient,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Text('Hari aktif', style: labelStyle),
        ),
        _legendItem(
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.streakOrangeDark, width: 2),
            ),
          ),
          Text('Hari ini', style: labelStyle),
        ),
        _legendItem(
          const Icon(
            Icons.flag_rounded,
            size: 14,
            color: AppColors.streakTargetFlag,
          ),
          Text('Target ${state.targetDays} hari', style: labelStyle),
        ),
      ],
    );
  }

  Widget _legendItem(Widget marker, Widget label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [marker, const SizedBox(width: 6), label],
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MonthNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.cardWhite,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.slateBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 20, color: AppColors.slateTextMuted),
          ),
        ),
      ),
    );
  }
}
