import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class ExpeditionSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ExpeditionSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            if (actionLabel != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: context.brandColor,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(44, 36),
                ),
                child: Text(
                  actionLabel!,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.45,
              color: context.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class ExpeditionHowToWinCard extends StatelessWidget {
  final int totalDestinations;
  final VoidCallback onReadTerms;

  const ExpeditionHowToWinCard({
    super.key,
    required this.totalDestinations,
    required this.onReadTerms,
  });

  @override
  Widget build(BuildContext context) {
    final allLabel = totalDestinations == 1
        ? 'Temukan kode rahasia'
        : 'Temukan $totalDestinations kode';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _WinStep(
                  icon: Icons.vpn_key_rounded,
                  title: allLabel,
                  detail: 'Pindai di setiap lokasi event',
                ),
              ),
              const _WinArrow(),
              const Expanded(
                child: _WinStep(
                  icon: Icons.timer_outlined,
                  title: 'Waktu dicatat',
                  detail: 'Saat kunci terakhir dipindai',
                ),
              ),
              const _WinArrow(),
              const Expanded(
                child: _WinStep(
                  icon: Icons.emoji_events_rounded,
                  title: 'Tercepat juara',
                  detail: 'Peringkat 1 raih Grand Prize',
                  accent: AppColors.rewardAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.eventGlassFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.eventGlassBorder),
            ),
            child: Text(
              totalDestinations == 1
                  ? 'Grand Prize untuk penjelajah terbaik yang memindai kode di lokasi event. Banyak peserta bisa mengklaim pos yang sama. Urutan pemenang berdasarkan poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir.'
                  : 'Grand Prize untuk penjelajah terbaik yang memindai semua $totalDestinations destinasi. Urutan pos bebas dan banyak peserta bisa mengklaim pos yang sama. Urutan pemenang berdasarkan poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.cardWhite,
              ),
            ),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onReadTerms,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.infoCyan,
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 40),
            ),
            icon: const Icon(Icons.description_outlined, size: 16),
            label: Text(
              'Baca ketentuan lengkap',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WinStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final Color accent;

  const _WinStep({
    required this.icon,
    required this.title,
    required this.detail,
    this.accent = AppColors.infoCyan,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.eventGlassFill,
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.6)),
          ),
          child: Icon(icon, size: 20, color: accent),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: AppColors.cardWhite,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            height: 1.3,
            color: AppColors.eventMutedOnDark,
          ),
        ),
      ],
    );
  }
}

class _WinArrow extends StatelessWidget {
  const _WinArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 12),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: AppColors.eventMutedOnDark,
      ),
    );
  }
}

class ExpeditionPrizeCard extends StatelessWidget {
  final EventState state;

  const ExpeditionPrizeCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final babak = state.activeBabak;
    final prize = babak.grandPrize;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.rewardAmber.withValues(alpha: 0.16)
                      : AppColors.rewardAmberPastel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: context.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.4)
                        : AppColors.rewardAmberBorder,
                  ),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 32,
                  color: AppColors.rewardAmber,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grand Prize · Juara 1',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText,
                      ),
                    ),
                    Text(
                      prize.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      prize.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              EventHeroXpChip(
                label:
                    '+${AppNumberFormatter.formatThousands(babak.rewardXp)} XP',
              ),
              EventHeroRewardBadgeChip(label: babak.badgeRewardLabel),
              ViajaChip(
                label: 'Pemegang kunci +${babak.keyHolderBonusXp} XP',
                icon: Icons.vpn_key_rounded,
                backgroundColor: context.isDarkMode
                    ? context.brandColor.withValues(alpha: 0.16)
                    : AppColors.eventNavyTint,
                textColor: context.isDarkMode
                    ? context.brandColor
                    : AppColors.eventNavyEnd,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExpeditionLeaderboardPreview extends StatelessWidget {
  final EventState state;
  final VoidCallback onOpen;

  const ExpeditionLeaderboardPreview({
    super.key,
    required this.state,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final top = state.leaderboard.where((e) => !e.isCurrentUser).take(3);
    final me = state.currentUserEntry;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      child: Column(
        children: [
          for (final entry in top)
            _BoardRow(entry: entry, total: state.totalDestinations),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: EventHeroDashedLine(
              color: context.borderLight,
              dash: 4,
              gap: 4,
            ),
          ),
          _BoardRow(entry: me, total: state.totalDestinations, highlight: true),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onOpen,
              style: TextButton.styleFrom(
                foregroundColor: context.brandColor,
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(
                'Lihat klasemen lengkap',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardRow extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final int total;
  final bool highlight;

  const _BoardRow({
    required this.entry,
    required this.total,
    this.highlight = false,
  });

  Color _medal(BuildContext context) {
    switch (entry.rank) {
      case 1:
        return AppColors.rewardAmber;
      case 2:
        return context.textMuted;
      case 3:
        return AppColors.streakOrange;
      default:
        return context.isDarkMode ? context.brandColor : AppColors.eventNavyEnd;
    }
  }

  String get _timeLabel {
    if (entry.keysCount == 0) return 'Belum mulai';
    if (entry.hasCompletedAll) {
      final duration = entry.formattedDuration;
      if (total > 1 && duration != null) return duration;
      return entry.formattedLastClaimTime ?? 'Selesai';
    }
    return 'Dalam perjalanan';
  }

  @override
  Widget build(BuildContext context) {
    final medal = _medal(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: EdgeInsets.symmetric(
        horizontal: highlight ? 10 : 0,
        vertical: 8,
      ),
      decoration: highlight
          ? BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(14),
            )
          : null,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: medal.withValues(alpha: entry.rank <= 3 ? 1 : 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${entry.rank}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: entry.rank <= 3 ? AppColors.cardWhite : medal,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight ? 'Kamu' : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: highlight
                        ? (context.isDarkMode
                              ? context.brandColor
                              : AppColors.brandBlueDark)
                        : context.textPrimary,
                  ),
                ),
                Text(
                  '${entry.keysCount}/$total kode',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 14,
                color: context.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                _timeLabel,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExpeditionDemoPanel extends StatelessWidget {
  final int destinationCount;
  final List<EventStopProximity> stops;
  final String? simulatedStopId;
  final ValueChanged<int> onDestinationCount;
  final ValueChanged<String?> onStandAt;
  final VoidCallback onOpenClassicView;

  const ExpeditionDemoPanel({
    super.key,
    required this.destinationCount,
    required this.stops,
    required this.simulatedStopId,
    required this.onDestinationCount,
    required this.onStandAt,
    required this.onOpenClassicView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.science_outlined,
                size: 16,
                color: context.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                'Mode demo',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Jumlah destinasi event',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final count in const [1, 2, 3])
                ChoiceChip(
                  key: ValueKey('demo-destination-count-$count'),
                  label: Text('$count destinasi'),
                  selected: destinationCount == count,
                  onSelected: (_) => onDestinationCount(count),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Simulasi posisi kamu',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceChip(
                key: const ValueKey('demo-stand-real'),
                label: const Text('Lokasi asli'),
                selected: simulatedStopId == null,
                onSelected: (_) => onStandAt(null),
              ),
              for (final stop in stops)
                ChoiceChip(
                  key: ValueKey('demo-stand-${stop.location.id}'),
                  label: Text('Di ${stop.location.name}'),
                  selected: simulatedStopId == stop.location.id,
                  onSelected: (_) => onStandAt(stop.location.id),
                ),
            ],
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onOpenClassicView,
            child: const Text('Buka tampilan carousel lama'),
          ),
        ],
      ),
    );
  }
}

class ExpeditionBottomBar extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? caption;

  const ExpeditionBottomBar({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.caption,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          if (caption != null) ...[
            Text(
              caption!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              key: const ValueKey('expedition-primary-cta'),
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.isDarkMode
                    ? context.brandColor
                    : AppColors.eventNavyEnd,
                foregroundColor: context.isDarkMode
                    ? const Color(0xFF082F49)
                    : AppColors.cardWhite,
                elevation: 0,
                textStyle: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
