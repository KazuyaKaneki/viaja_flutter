import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_clue_sheet.dart';

class EventListSection extends StatelessWidget {
  final List<EventLocation> locations;
  final EventLeaderboardEntry currentUserEntry;
  final ValueChanged<EventLocation> onScan;
  final VoidCallback onOpenLeaderboard;
  final bool isEventCompleted;

  const EventListSection({
    super.key,
    required this.locations,
    required this.currentUserEntry,
    required this.onScan,
    required this.onOpenLeaderboard,
    this.isEventCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTwoPane =
                  constraints.maxWidth >= ResponsiveLayout.twoPaneBreakpoint;
              if (!isTwoPane) {
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: locations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final loc = locations[index];
                    return _EventListCard(
                      location: loc,
                      onScan: () => onScan(loc),
                      onTapClue: () => EventClueSheet.show(context, loc),
                      isEventCompleted: isEventCompleted,
                    );
                  },
                );
              }
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: locations.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 168,
                ),
                itemBuilder: (context, index) {
                  final loc = locations[index];
                  return _EventListCard(
                    location: loc,
                    onScan: () => onScan(loc),
                    onTapClue: () => EventClueSheet.show(context, loc),
                    isEventCompleted: isEventCompleted,
                  );
                },
              );
            },
          ),
        ),
        EventUserRankBar(
          entry: currentUserEntry,
          onOpenLeaderboard: onOpenLeaderboard,
        ),
      ],
    );
  }
}

class _EventListCard extends StatelessWidget {
  final EventLocation location;
  final VoidCallback onScan;
  final VoidCallback onTapClue;
  final bool isEventCompleted;

  const _EventListCard({
    required this.location,
    required this.onScan,
    required this.onTapClue,
    this.isEventCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isClaimed = location.status == EventKeyStatus.claimed;
    final canScan = !isClaimed && !isEventCompleted;
    final String scanText;
    if (isClaimed) {
      scanText = 'Diperoleh';
    } else if (isEventCompleted) {
      scanText = 'Event Berakhir';
    } else {
      scanText = 'SCAN';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isClaimed
              ? AppColors.eventCardBorder
              : AppColors.eventBorderCyan,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 78,
              height: 102,
              child: Image.asset(
                location.photoAsset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.eventSurfaceDark,
                  child: const Icon(
                    Icons.landscape_rounded,
                    color: AppColors.infoCyan,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isClaimed
                              ? AppColors.cardWhite.withValues(alpha: 0.1)
                              : AppColors.rewardAmberPastel,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isClaimed ? 'Kunci Diperoleh' : 'Kunci Tersedia',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isClaimed
                                ? AppColors.slateTextLight
                                : AppColors.rewardAmberText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '0${location.orderIndex} / 0${location.totalLocations}',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.infoCyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.infoCyan,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location.region,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.slateTextLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  location.name,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  location.hint,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.slateTextMuted,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
                      color: AppColors.infoCyanDark.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: onTapClue,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.infoCyan.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 11,
                                color: AppColors.infoCyan,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Clue',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.infoCyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 32,
                      child: ElevatedButton(
                        onPressed: canScan ? onScan : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canScan
                              ? AppColors.cyanVibrant
                              : AppColors.eventSurfaceDark,
                          disabledBackgroundColor: AppColors.eventSurfaceDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: canScan
                                ? BorderSide.none
                                : const BorderSide(
                                    color: AppColors.eventCardBorder,
                                  ),
                          ),
                        ),
                        child: Text(
                          scanText,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: canScan
                                ? AppColors.cardWhite
                                : AppColors.slateTextLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EventUserRankBar extends StatelessWidget {
  final EventLeaderboardEntry entry;
  final VoidCallback onOpenLeaderboard;

  const EventUserRankBar({
    super.key,
    required this.entry,
    required this.onOpenLeaderboard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.eventSurfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.infoCyan.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.eventCardDark,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.initials,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rewardAmber,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#${entry.rank}',
                    style: GoogleFonts.poppins(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      entry.name,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Peringkat ${entry.rank}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.keysCount} Kunci · ${entry.locationsCompleted}/${entry.totalLocations} Titik Babak 01',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.infoCyan,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onOpenLeaderboard,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.cardWhite,
              side: BorderSide(
                color: AppColors.infoCyan.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Klasemen',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: AppColors.infoCyan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
