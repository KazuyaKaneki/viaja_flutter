import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExpeditionHero extends StatelessWidget {
  final EventState state;
  final VoidCallback onBack;
  final VoidCallback onInfo;
  final VoidCallback onShare;

  const ExpeditionHero({
    super.key,
    required this.state,
    required this.onBack,
    required this.onInfo,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final babak = state.activeBabak;
    final isCompleted = babak.status == EventStatus.completed;
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 318 + topInset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          EventHeroPhoto(asset: babak.coverAsset),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.eventPhotoChipFill,
                  AppColors.transparent,
                  AppColors.eventNavyStart,
                ],
                stops: [0.0, 0.35, 0.98],
              ),
            ),
          ),
          Positioned(
            top: topInset + 10,
            left: 0,
            right: 0,
            child: ResponsiveCenter(
              maxWidth: 1080,
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveLayout.horizontalPadding(context),
              ),
              child: Row(
                children: [
                  _HeroButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Kembali',
                    onTap: onBack,
                  ),
                  const Spacer(),
                  _HeroButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Bagikan event',
                    onTap: onShare,
                  ),
                  const SizedBox(width: 10),
                  _HeroButton(
                    icon: Icons.info_outline_rounded,
                    tooltip: 'Ketentuan event',
                    onTap: onInfo,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 52,
            child: ResponsiveCenter(
              maxWidth: 1080,
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveLayout.isTabletOrDesktop(context)
                    ? ResponsiveLayout.horizontalPadding(context)
                    : 20,
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ViajaChip(
                  label: isCompleted ? 'EVENT SELESAI' : 'EVENT AKTIF',
                  icon: isCompleted
                      ? Icons.flag_rounded
                      : Icons.local_fire_department_rounded,
                  backgroundColor: AppColors.eventPhotoChipFill,
                  textColor: isCompleted
                      ? AppColors.slateTextLight
                      : AppColors.streakOrange,
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.slateTextLight
                        : AppColors.streakOrange,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  babak.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    height: 1.1,
                    letterSpacing: -0.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  babak.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.infoCyan,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    EventHeroGlassChip(
                      icon: Icons.timer_outlined,
                      label: isCompleted
                          ? 'Event telah berakhir'
                          : 'Berakhir dalam ${state.remainingTimeFormatted}',
                      background: AppColors.eventPhotoChipFill,
                    ),
                    EventHeroGlassChip(
                      icon: Icons.groups_rounded,
                      label:
                          '${AppNumberFormatter.formatThousands(babak.totalParticipants)} penjelajah',
                      background: AppColors.eventPhotoChipFill,
                    ),
                  ],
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

class _HeroButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeroButton({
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

class ExpeditionTicketCard extends StatelessWidget {
  final EventState state;
  final VoidCallback onPrizeTap;

  const ExpeditionTicketCard({
    super.key,
    required this.state,
    required this.onPrizeTap,
  });

  /// End time on the WIB clock (UTC+7); the demo event ends at 23.59.
  static String _endTimeWib(EventState state) {
    if (!state.isServerBacked) return '23.59';
    final wib = state.eventEndsAt.toUtc().add(const Duration(hours: 7));
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(wib.hour)}.${two(wib.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final babak = state.activeBabak;
    final regions = <String>{
      for (final loc in state.locations) loc.region.split(',').last.trim(),
    }.join(' · ');
    final count = state.totalDestinations;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.32)
                : AppColors.eventShadowNavy,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _TicketColumn(
                icon: Icons.place_rounded,
                caption: 'Lokasi',
                value: count == 1 ? '1 destinasi' : '$count destinasi',
                detail: regions,
              ),
            ),
            const _TicketDivider(),
            Expanded(
              child: _TicketColumn(
                icon: Icons.event_rounded,
                caption: 'Berlaku',
                value: _compactPeriod(babak.periodText),
                detail: 's/d ${_endTimeWib(state)} WIB',
              ),
            ),
            const _TicketDivider(),
            Expanded(
              child: InkWell(
                onTap: onPrizeTap,
                borderRadius: BorderRadius.circular(12),
                child: _TicketColumn(
                  icon: Icons.emoji_events_rounded,
                  caption: 'Hadiah',
                  value: babak.grandPrize.title,
                  detail:
                      '+${AppNumberFormatter.formatThousands(babak.rewardXp)} XP',
                  accent: AppColors.rewardAmber,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _compactPeriod(String period) {
  final match = RegExp(r'^(\d+)\s+(\S+)\s*[–-]\s*(\d+)\s+(\S+)')
      .firstMatch(period.trim());
  if (match == null) return period;
  final startMonth = match.group(2)!;
  final endMonth = match.group(4)!;
  if (startMonth == endMonth) {
    return '${match.group(1)}–${match.group(3)} $endMonth';
  }
  return '${match.group(1)} $startMonth – ${match.group(3)} $endMonth';
}

class _TicketDivider extends StatelessWidget {
  const _TicketDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      child: EventHeroDashedLine(
        axis: Axis.vertical,
        color: context.borderLight,
        dash: 4,
        gap: 4,
        thickness: 1,
      ),
    );
  }
}

class _TicketColumn extends StatelessWidget {
  final IconData icon;
  final String caption;
  final String value;
  final String detail;
  final Color? accent;

  const _TicketColumn({
    required this.icon,
    required this.caption,
    required this.value,
    required this.detail,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent =
        accent ??
        (context.isDarkMode ? context.brandColor : AppColors.eventNavyEnd);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: effectiveAccent),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              height: 1.3,
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class ExpeditionProgressStrip extends StatelessWidget {
  final EventState state;

  const ExpeditionProgressStrip({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final entry = state.currentUserEntry;
    final hasRank = entry.keysCount > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.vpn_key_rounded,
                size: 18,
                color: AppColors.infoCyan,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${state.userKeysCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${state.totalDestinations} kode ditemukan',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.eventMutedOnDark,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.emoji_events_rounded,
                size: 16,
                color: AppColors.rewardAmber,
              ),
              const SizedBox(width: 4),
              Text(
                hasRank ? '#${entry.rank}' : 'Belum masuk',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          EventHeroSegmentBar(
            filled: state.userKeysCount,
            total: state.totalDestinations,
            filledColor: AppColors.infoCyan,
            emptyColor: AppColors.eventTrackEmptyDark,
          ),
          if (state.hasFoundAllCodes &&
              entry.formattedDuration != null &&
              state.totalDestinations > 1) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 14,
                  color: AppColors.infoCyan,
                ),
                const SizedBox(width: 6),
                Text(
                  'Waktu tempuhmu ${entry.formattedDuration}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
