import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';

enum SpeedBoardFilter { all, finished, onTheWay }

extension SpeedBoardEntryLabels on EventLeaderboardEntry {
  String timeLabel(int total) {
    if (keysCount == 0) return '—';
    if (hasCompletedAll) {
      final duration = formattedDuration;
      if (total > 1 && duration != null) return duration;
      return formattedLastClaimTime ?? 'Selesai';
    }
    return '$keysCount/$total kode';
  }

  String detailLabel(int total) {
    if (keysCount == 0) return 'Belum menemukan kode';
    final last = formattedLastClaimTime;
    final base = '$keysCount/$total kode';
    return last == null ? base : '$base · terakhir $last';
  }
}

Color speedBoardMedalColor(int rank) {
  switch (rank) {
    case 1:
      return AppColors.rewardAmber;
    case 2:
      return AppColors.slateTextLight;
    case 3:
      return AppColors.streakOrange;
    default:
      return AppColors.eventNavyEnd;
  }
}

class SpeedBoardAvatar extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final double size;
  final Color ring;
  final bool onDark;

  const SpeedBoardAvatar({
    super.key,
    required this.entry,
    required this.size,
    required this.ring,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark
            ? AppColors.cardWhite
            : entry.isCurrentUser
            ? (context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel)
            : (context.isDarkMode
                  ? context.subtleBg
                  : AppColors.eventNavyTint),
        border: Border.all(color: ring, width: size > 50 ? 3 : 2),
      ),
      alignment: Alignment.center,
      child: entry.avatarAsset != null
          ? ClipOval(
              child: Image.asset(
                entry.avatarAsset!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => _initials(context),
              ),
            )
          : _initials(context),
    );
  }

  Widget _initials(BuildContext context) {
    return Text(
      entry.initials,
      style: GoogleFonts.poppins(
        fontSize: size * 0.32,
        fontWeight: FontWeight.w700,
        color: onDark
            ? AppColors.eventNavyEnd
            : entry.isCurrentUser
            ? (context.isDarkMode ? context.brandColor : AppColors.brandBlueDark)
            : (context.isDarkMode ? context.textPrimary : AppColors.eventNavyEnd),
      ),
    );
  }
}

class SpeedBoardPodium extends StatelessWidget {
  final List<EventLeaderboardEntry> topThree;
  final int total;

  const SpeedBoardPodium({
    super.key,
    required this.topThree,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    EventLeaderboardEntry? at(int rank) {
      final match = topThree.where((e) => e.rank == rank);
      return match.isEmpty ? null : match.first;
    }

    final order = [at(2), at(1), at(3)];
    final heights = [64.0, 88.0, 50.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: order[i] == null
                ? const SizedBox.shrink()
                : _PodiumColumn(
                    entry: order[i]!,
                    total: total,
                    pedestalHeight: heights[i],
                    isChampion: i == 1,
                  ),
          ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final int total;
  final double pedestalHeight;
  final bool isChampion;

  const _PodiumColumn({
    required this.entry,
    required this.total,
    required this.pedestalHeight,
    required this.isChampion,
  });

  @override
  Widget build(BuildContext context) {
    final medal = speedBoardMedalColor(entry.rank);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isChampion)
            const Icon(
              Icons.emoji_events_rounded,
              size: 22,
              color: AppColors.rewardAmber,
            ),
          SpeedBoardAvatar(
            entry: entry,
            size: isChampion ? 60 : 50,
            ring: medal,
            onDark: true,
          ),
          const SizedBox(height: 6),
          Text(
            entry.isCurrentUser ? 'Kamu' : entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: isChampion ? 13.5 : 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                entry.hasCompletedAll
                    ? Icons.timer_outlined
                    : Icons.vpn_key_rounded,
                size: 12,
                color: AppColors.infoCyan,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  entry.keysCount == 0 ? 'Belum mulai' : entry.timeLabel(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.infoCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: pedestalHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: medal.withValues(alpha: isChampion ? 0.95 : 0.85),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
                bottom: Radius.circular(4),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '${entry.rank}',
              style: GoogleFonts.poppins(
                fontSize: isChampion ? 34 : 26,
                fontWeight: FontWeight.w800,
                color: AppColors.cardWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SpeedBoardRow extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final int total;
  final bool highlight;

  const SpeedBoardRow({
    super.key,
    required this.entry,
    required this.total,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final finished = entry.hasCompletedAll;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: highlight ? 10 : 4,
        vertical: 10,
      ),
      decoration: highlight
          ? BoxDecoration(
              color: context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.16)
                  : AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.brandColor, width: 1.5),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${entry.rank}',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: highlight
                    ? (context.isDarkMode
                          ? context.brandColor
                          : AppColors.brandBlueDark)
                    : (context.isDarkMode
                          ? context.textPrimary
                          : AppColors.eventNavyEnd),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SpeedBoardAvatar(
            entry: entry,
            size: 40,
            ring: highlight ? context.brandColor : context.borderColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.isCurrentUser ? 'Kamu' : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: highlight
                        ? (context.isDarkMode
                              ? context.brandColor
                              : AppColors.brandBlueDark)
                        : context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                EventHeroSegmentBar(
                  filled: entry.keysCount,
                  total: total,
                  filledColor: finished
                      ? AppColors.successGreen
                      : AppColors.infoCyanDark,
                  emptyColor: context.dividerColor,
                ),
                const SizedBox(height: 3),
                Text(
                  entry.detailLabel(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(
                finished
                    ? Icons.flag_circle_rounded
                    : entry.keysCount > 0
                    ? Icons.directions_walk_rounded
                    : Icons.hourglass_empty_rounded,
                size: 16,
                color: finished ? AppColors.successGreen : context.textMuted,
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 92),
                child: Text(
                  entry.timeLabel(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: finished
                        ? (context.isDarkMode
                              ? const Color(0xFF4ADE80)
                              : AppColors.successGreenText)
                        : context.textPrimary,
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
