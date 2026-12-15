import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/dashed_border_container.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';

class StreakWeekCard extends StatelessWidget {
  final StreakState state;

  const StreakWeekCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isZeroWeek = state.currentStreak == 0 && state.weekDoneCount == 0;
    return StreakCard(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Minggu Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isZeroWeek
                      ? AppColors.pageBackgroundAlt
                      : AppColors.streakPeach,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: isZeroWeek
                          ? AppColors.slateTextMuted
                          : AppColors.statPeachText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${state.weekDoneCount} dari 7 hari',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isZeroWeek
                            ? AppColors.slateTextMuted
                            : AppColors.statPeachText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < state.weekDays.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: _buildDay(
                    state.weekDays[i],
                    isToday: state.isToday(state.weekDays[i].date),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _buildStatusBanner(),
        ],
      ),
    );
  }

  Widget _buildDay(StreakWeekDay day, {required bool isToday}) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day.label,
          maxLines: 1,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday
                ? AppColors.statPeachText
                : AppColors.streakBodyText,
          ),
        ),
        const SizedBox(height: 5),
        _buildCircle(day.status),
      ],
    );

    if (!isToday) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.sunrisePeachSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.rewardAmber, width: 1.5),
      ),
      child: content,
    );
  }

  Widget _buildCircle(StreakWeekDayStatus status) {
    switch (status) {
      case StreakWeekDayStatus.done:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            gradient: AppColors.sunriseOrbGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 16,
            color: AppColors.white,
          ),
        );
      case StreakWeekDayStatus.today:
        return Container(
          width: 28,
          height: 28,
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
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.slateDivider,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.slateBorderLight),
          ),
        );
      case StreakWeekDayStatus.future:
        return const DashedBorderContainer(
          isCircle: true,
          width: 28,
          height: 28,
          backgroundColor: AppColors.white,
          color: AppColors.slateBorderLight,
          strokeWidth: 1.5,
        );
    }
  }

  Widget _buildStatusBanner() {
    if (state.isActiveToday) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.statMintPastel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.journeyMintLight),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.verified_outlined,
              size: 16,
              color: AppColors.sunriseSafeGreen,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Streak hari ini sudah aman. Kembali besok agar apimu tetap menyala.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.statMintText,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.sunrisePeachSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.streakFlameLight),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.statPeachText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.currentStreak > 0
                      ? 'Selesaikan 1 misi harian lagi atau check-in di destinasi agar streak tidak padam.'
                      : 'Selesaikan 1 misi harian atau check-in di destinasi untuk memulai streak.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statPeachText,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const StreakCountdownPill(),
      ],
    );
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
