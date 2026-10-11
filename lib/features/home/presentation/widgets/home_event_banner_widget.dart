import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';

class HomeEventBannerWidget extends ConsumerWidget {
  final String? locationProgress;
  final String? buttonText;
  final VoidCallback? onAction;

  const HomeEventBannerWidget({
    super.key,
    this.locationProgress,
    this.buttonText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(eventViewModelProvider);
    final isCompleted = eventState.activeBabak.status == EventStatus.completed;
    final keysCount = eventState.userKeysCount;
    final percentage = eventState.userProgressPercentage;
    final progressText = locationProgress ?? eventState.userProgressText;
    final rankText = 'Peringkat #${eventState.currentUserEntry.rank}';
    final timerLabel = isCompleted ? 'STATUS' : 'SELESAI DALAM';
    final timerValue = eventState.remainingTimeFormatted;
    final badgeLabel = isCompleted ? 'EVENT SELESAI' : 'EVENT AKTIF';
    final badgeColor =
        isCompleted ? AppColors.slateTextMuted : AppColors.streakOrange;
    final resolvedButtonText =
        buttonText ?? (isCompleted ? 'Lihat Hasil' : 'Lanjutkan Event');
    final resolvedAction = onAction ?? () => openEventView(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.infoCyan.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.eventNavyStart.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: badgeColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.flash_on_rounded,
                      size: 13,
                      color: AppColors.rewardAmberText,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '+1.200 XP',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rewardAmberText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.eventNavyEnd,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.infoCyan.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.vpn_key_rounded,
                    color: AppColors.infoCyan,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Berburu Cahaya Timur',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Jejak Nusantara · Babak 01',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.infoCyan,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    timerLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cardWhite.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    timerValue,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progressText,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.cardWhite.withValues(alpha: 0.9),
                ),
              ),
              Text(
                '$percentage%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.infoCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(3, (index) {
              final isFilled = index < keysCount;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? AppColors.infoCyan
                        : AppColors.cardWhite.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.eventNavyEnd,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.infoCyan.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        size: 14,
                        color: AppColors.rewardAmber,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          rankText,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.goldPillText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: resolvedAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardWhite,
                    foregroundColor: AppColors.navyDarkText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        resolvedButtonText,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyDarkText,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.play_arrow_rounded,
                        size: 16,
                        color: AppColors.navyDarkText,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
