import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';

class StreakWeekCard extends StatelessWidget {
  final StreakState state;

  const StreakWeekCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return StreakCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Minggu Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              Text(
                '${state.weekDoneCount} dari 7 hari',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in state.weekDays)
                _buildDay(day, isToday: state.isToday(day.date)),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.slateDivider),
          const SizedBox(height: 12),
          Text(
            state.isActiveToday
                ? 'Streak hari ini sudah aman. Kembali besok agar apimu tetap menyala.'
                : 'Selesaikan 1 misi harian lagi atau check-in di destinasi agar streak tidak padam.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.streakBodyText,
              height: 1.45,
            ),
          ),
          if (!state.isActiveToday) ...[
            const SizedBox(height: 12),
            const StreakCountdownPill(),
          ],
        ],
      ),
    );
  }

  Widget _buildDay(StreakWeekDay day, {required bool isToday}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day.label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday
                ? AppColors.streakOrangeDark
                : AppColors.slateTextMuted,
          ),
        ),
        const SizedBox(height: 6),
        _buildCircle(day.status),
      ],
    );
  }

  Widget _buildCircle(StreakWeekDayStatus status) {
    switch (status) {
      case StreakWeekDayStatus.done:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.streakOrangeDark,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.streakOrangeDark.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 18,
            color: AppColors.white,
          ),
        );
      case StreakWeekDayStatus.today:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.streakOrangeDark, width: 2),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.streakOrangeDark,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case StreakWeekDayStatus.missed:
      case StreakWeekDayStatus.future:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.slateDivider,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.slateBorder),
          ),
        );
    }
  }
}

class StreakCountdownPill extends ConsumerStatefulWidget {
  const StreakCountdownPill({super.key});

  @override
  ConsumerState<StreakCountdownPill> createState() =>
      _StreakCountdownPillState();
}

class _StreakCountdownPillState extends ConsumerState<StreakCountdownPill> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      ref.read(streakViewModelProvider.notifier).refreshClock();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeLeft = ref.watch(
      streakViewModelProvider.select((s) => s.timeLeftToday.inMinutes),
    );
    return Container(
      key: const ValueKey('streak-countdown-pill'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.streakPeach,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.streakPeachBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule_rounded,
            size: 14,
            color: AppColors.streakPeachText,
          ),
          const SizedBox(width: 6),
          Text(
            'Sisa ${StreakFormatters.countdown(Duration(minutes: timeLeft))}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.streakPeachText,
            ),
          ),
        ],
      ),
    );
  }
}
