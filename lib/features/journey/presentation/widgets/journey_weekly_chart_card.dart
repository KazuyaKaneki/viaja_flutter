import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_card.dart';

class JourneyWeeklyChartCard extends StatelessWidget {
  final JourneyState state;

  const JourneyWeeklyChartCard({super.key, required this.state});

  static const double _maxBarHeight = 76;
  static const double _minBarHeight = 8;

  @override
  Widget build(BuildContext context) {
    final hasTodayGain = state.weekDays.any((d) => d.isToday && d.km > 0);
    final maxKm = state.maxDayKm;

    return JourneyCard(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyCardHeader(
            icon: Icons.bar_chart_rounded,
            iconColor: AppColors.streakPrimaryBlue,
            title: '7 Hari Terakhir',
            trailing: state.weeklyTotalLabel,
            trailingKey: const ValueKey('journey-weekly-total'),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 146,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? context.subtleBg
                  : AppColors.coastalSkySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: state.weekDays
                  .map(
                    (day) => Expanded(
                      child: _buildBar(
                        context,
                        day,
                        isHighlight:
                            day.km > 0 &&
                            (day.isToday || (!hasTodayGain && day.km == maxKm)),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummary(
                  context,
                  key: const ValueKey('journey-monthly-total'),
                  icon: Icons.calendar_month_rounded,
                  iconColor: context.brandColor,
                  text: 'Bulan ini: ${state.monthlyTotalLabel}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummary(
                  context,
                  icon: Icons.speed_rounded,
                  iconColor: AppColors.coastalTeal,
                  text: 'Rata-rata: ${state.averageDailyLabel}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    BuildContext context,
    JourneyDayDistance day, {
    required bool isHighlight,
  }) {
    final isDark = context.isDarkMode;
    final ratio = state.barRatio(day);
    final barHeight = day.km <= 0
        ? _minBarHeight
        : _minBarHeight + (_maxBarHeight - _minBarHeight) * ratio;

    return Padding(
      key: ValueKey('journey-bar-${day.label}${day.isToday ? '-today' : ''}'),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isHighlight)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.coastalCoralDark,
                borderRadius: BorderRadius.circular(999),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  day.kmLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                day.kmLabel,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.textMuted,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Container(
            width: isHighlight ? 24 : 20,
            height: barHeight,
            decoration: BoxDecoration(
              gradient: isHighlight ? AppColors.coastalBarGradient : null,
              color: isHighlight
                  ? null
                  : day.km > 0
                  ? (isDark
                        ? context.brandColor.withValues(alpha: 0.45)
                        : AppColors.coastalSkyMid)
                  : (isDark
                        ? context.borderColor
                        : AppColors.coastalSkyBorder),
              borderRadius: BorderRadius.circular(isHighlight ? 10 : 6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            day.label,
            maxLines: 1,
            style: GoogleFonts.poppins(
              fontSize: day.isToday ? 11.5 : 11,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
              color: isDark ? context.textPrimary : AppColors.coastalNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(
    BuildContext context, {
    Key? key,
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            key: key,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
