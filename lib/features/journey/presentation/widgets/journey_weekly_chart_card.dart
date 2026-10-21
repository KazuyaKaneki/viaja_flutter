import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_card.dart';

class JourneyWeeklyChartCard extends StatelessWidget {
  final JourneyState state;

  const JourneyWeeklyChartCard({super.key, required this.state});

  static const double _chartHeight = 110;
  static const double _minBarHeight = 6;

  @override
  Widget build(BuildContext context) {
    return JourneyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyCardHeader(
            icon: Icons.bar_chart_rounded,
            title: '7 Hari Terakhir',
            trailing: state.weeklyTotalLabel,
            trailingKey: const ValueKey('journey-weekly-total'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _chartHeight + 52,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: state.weekDays
                  .map((day) => Expanded(child: _buildBar(day)))
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: AppColors.slateDivider),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummary(
                  key: const ValueKey('journey-monthly-total'),
                  label: 'Total bulan ini',
                  value: state.monthlyTotalLabel,
                  icon: Icons.calendar_month_rounded,
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.slateDivider),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummary(
                  label: 'Rata-rata harian',
                  value: state.averageDailyLabel,
                  icon: Icons.speed_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(JourneyDayDistance day) {
    final ratio = state.barRatio(day);
    final barHeight = day.km <= 0
        ? _minBarHeight
        : _minBarHeight + (_chartHeight - _minBarHeight) * ratio;
    return Padding(
      key: ValueKey('journey-bar-${day.label}${day.isToday ? '-today' : ''}'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              day.kmLabel,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
                color: day.isToday
                    ? AppColors.statMintText
                    : AppColors.slateTextMuted,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: barHeight,
            constraints: const BoxConstraints(maxWidth: 28),
            decoration: BoxDecoration(
              gradient: day.isToday ? AppColors.journeyBarGradient : null,
              color: day.isToday
                  ? null
                  : day.km <= 0
                  ? AppColors.slateDivider
                  : AppColors.journeyMintLight,
              borderRadius: BorderRadius.circular(8),
              boxShadow: day.isToday
                  ? [
                      BoxShadow(
                        color: AppColors.successGreen.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            day.label,
            maxLines: 1,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
              color: day.isToday
                  ? AppColors.successGreenDark
                  : AppColors.slateTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary({
    Key? key,
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.statMintIcon),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.slateTextMuted,
                ),
              ),
              Text(
                value,
                key: key,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
