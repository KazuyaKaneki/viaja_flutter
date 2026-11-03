import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';

class EventHeroPoster extends StatelessWidget {
  final EventHeroData data;
  final VoidCallback onAction;
  final bool showRewardBadge;

  const EventHeroPoster({
    super.key,
    required this.data,
    required this.onAction,
    this.showRewardBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadowNavy,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(child: EventHeroPhoto(asset: data.coverAsset)),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.eventPhotoScrimGradient,
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.eventBorderCyan),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: EventHeroStatusBadge(
                          data: data,
                          onDark: true,
                          background: AppColors.eventPhotoChipFill,
                        ),
                      ),
                      const SizedBox(width: 8),
                      EventHeroGlassChip(
                        label: data.countdownValue,
                        icon: Icons.timer_outlined,
                        background: AppColors.eventPhotoChipFill,
                      ),
                    ],
                  ),
                  const SizedBox(height: 52),
                  Text(
                    data.roundLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.infoCyan,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.tagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.eventMutedOnDark,
                    ),
                  ),
                  if (showRewardBadge) ...[
                    const SizedBox(height: 8),
                    EventHeroRewardBadgeChip(label: data.rewardBadgeLabel),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: AppColors.eventGlassFill,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.eventGlassBorder),
                    ),
                    child: Column(
                      children: [
                        EventHeroProgressHeader(
                          data: data,
                          textColor: AppColors.cardWhite,
                          accentColor: AppColors.infoCyan,
                        ),
                        if (!data.isAnnouncement) ...[
                          const SizedBox(height: 10),
                          EventKeyTrail(stops: data.stops),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (data.showXp)
                              EventHeroXpChip(label: data.xpLabel),
                            EventHeroGlassChip(
                              label: data.metaChipLabel,
                              icon: data.metaChipIcon,
                              iconColor: AppColors.rewardAmber,
                              textColor: AppColors.goldPillText,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      EventHeroActionButton(
                        label: data.actionLabel,
                        icon: data.actionIcon,
                        onPressed: data.actionEnabled ? onAction : null,
                        background: AppColors.cardWhite,
                        foreground: AppColors.navyDarkText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
