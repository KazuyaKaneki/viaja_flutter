import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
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

  static const double _cellHeight = 38;
  static const double _rowGap = 6;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final weeks = _buildWeeks(state.visibleMonth);
    return StreakCard(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? context.subtleBg : AppColors.coastalSkySoft,
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? context.borderColor
                      : AppColors.coastalSkyLight,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    StreakFormatters.monthYear(state.visibleMonth),
                    key: const ValueKey('streak-calendar-month'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? context.textPrimary
                          : AppColors.coastalNavy,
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var i = 0; i < streakWeekdayLabels.length; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          streakWeekdayLabels[i],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < weeks.length; i++) ...[
                  if (i > 0) const SizedBox(height: _rowGap),
                  _buildWeekRow(context, weeks[i]),
                ],
                const SizedBox(height: 12),
                _buildLegend(context),
              ],
            ),
          ),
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

  Widget _buildWeekRow(BuildContext context, List<DateTime?> week) {
    return Row(
      children: [
        for (var i = 0; i < week.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: SizedBox(
              height: _cellHeight,
              child: _buildDayCell(context, week[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime? day) {
    if (day == null) return const SizedBox.shrink();
    final isDark = context.isDarkMode;
    final isActive = state.isActive(day);
    final isToday = state.isToday(day);
    final isTarget = state.isTargetDay(day);

    final Widget cell;
    if (isActive) {
      cell = Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          gradient: AppColors.sunriseOrbGradient,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '${day.day}',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
            height: 1.1,
          ),
        ),
      );
    } else if (isToday) {
      cell = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isDark ? context.cardBg : AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.streakOrangeDark, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          '${day.day}',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: isDark
                ? const Color(0xFFFB923C)
                : AppColors.streakOrangeDark,
            height: 1.1,
          ),
        ),
      );
    } else if (isTarget) {
      cell = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
              : AppColors.streakFlameCream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.rewardAmber, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.rewardAmber
                    : AppColors.sunriseAmberDeep,
                height: 1.1,
              ),
            ),
            Icon(
              Icons.flag_outlined,
              key: const ValueKey('streak-calendar-target-flag'),
              size: 10,
              color: isDark ? AppColors.rewardAmber : AppColors.rewardAmberDark,
            ),
          ],
        ),
      );
    } else {
      cell = Text(
        '${day.day}',
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: context.textPrimary,
          height: 1.2,
        ),
      );
    }

    return Center(
      key: ValueKey('streak-calendar-day-${day.year}-${day.month}-${day.day}'),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          cell,
          if (isTarget && (isActive || isToday))
            const Positioned(
              top: -2,
              right: -2,
              child: Icon(
                Icons.flag_outlined,
                key: ValueKey('streak-calendar-target-flag'),
                size: 10,
                color: AppColors.rewardAmberDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    final isDark = context.isDarkMode;
    final labelStyle = GoogleFonts.poppins(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: context.textSecondary,
    );
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _legendItem(
          Container(
            width: 12,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.streakOrangeDark,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Text('Hari aktif', style: labelStyle),
        ),
        _legendItem(
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: isDark ? context.cardBg : AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.streakOrangeDark, width: 2),
            ),
          ),
          Text('Hari ini', style: labelStyle),
        ),
        _legendItem(
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                  : AppColors.streakFlameCream,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.rewardAmber),
            ),
            child: Icon(
              Icons.flag_outlined,
              size: 8,
              color: isDark
                  ? AppColors.rewardAmber
                  : AppColors.sunriseAmberDeep,
            ),
          ),
          Text('Target ${state.targetDays} hari', style: labelStyle),
        ),
      ],
    );
  }

  Widget _legendItem(Widget marker, Widget label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [marker, const SizedBox(width: 5), label],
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
        color: context.cardBg,
        shape: CircleBorder(
          side: BorderSide(
            color: context.isDarkMode
                ? context.borderColor
                : AppColors.coastalSkyBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: context.brandColor),
          ),
        ),
      ),
    );
  }
}
