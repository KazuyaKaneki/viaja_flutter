import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';

class EventHeroTicket extends StatelessWidget {
  final EventHeroData data;
  final VoidCallback onAction;
  final EventHeroTone tone;
  final bool showRewardBadge;

  const EventHeroTicket({
    super.key,
    required this.data,
    required this.onAction,
    this.tone = EventHeroTone.light,
    this.showRewardBadge = false,
  });

  static const double _perforationWidth = 18;

  @override
  Widget build(BuildContext context) {
    final palette = EventHeroPalette.of(tone);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stubWidth = (constraints.maxWidth * 0.32).clamp(96.0, 124.0);
        final shape = EventTicketShapeBorder(
          notchX: stubWidth + _perforationWidth / 2,
          side: BorderSide(color: palette.border),
        );
        return Container(
          decoration: ShapeDecoration(
            shape: shape,
            color: palette.surfaceGradient == null
                ? palette.surfaceColor
                : null,
            gradient: palette.surfaceGradient,
            shadows: [
              BoxShadow(
                color: palette.shadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: stubWidth + _perforationWidth,
                  ),
                  child: _buildBody(palette),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: stubWidth,
                  child: _buildStub(),
                ),
                Positioned(
                  left: stubWidth,
                  top: 14,
                  bottom: 14,
                  width: _perforationWidth,
                  child: EventHeroDashedLine(
                    axis: Axis.vertical,
                    color: palette.divider,
                    dash: 5,
                    gap: 4,
                    thickness: 1.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStub() {
    return Stack(
      children: [
        Positioned.fill(child: EventHeroPhoto(asset: data.coverAsset)),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.eventStubScrimGradient,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EventHeroGlassChip(
                label: data.countdownValue,
                icon: Icons.timer_outlined,
                background: AppColors.eventPhotoChipFill,
              ),
              const Spacer(),
              Text(
                data.roundCaption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: AppColors.eventMutedOnDark,
                ),
              ),
              Text(
                data.roundNumber,
                maxLines: 1,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  color: AppColors.cardWhite,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody(EventHeroPalette palette) {
    final onDark = tone == EventHeroTone.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          EventHeroStatusBadge(data: data, onDark: onDark),
          const SizedBox(height: 8),
          Text(
            data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 15.5,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: palette.title,
            ),
          ),
          Text(
            data.roundLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _TicketField(
                caption: 'HADIAH',
                captionColor: palette.muted,
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    EventHeroXpChip(label: data.xpLabel),
                    if (showRewardBadge)
                      EventHeroRewardBadgeChip(label: data.rewardBadgeLabel),
                  ],
                ),
              ),
              _TicketField(
                caption: 'PERINGKAT',
                captionColor: palette.muted,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 15,
                      color: AppColors.rewardAmber,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      data.rankShort,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: palette.rankText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          EventHeroProgressHeader(
            data: data,
            textColor: palette.title,
            accentColor: palette.accent,
          ),
          const SizedBox(height: 6),
          EventHeroSegmentBar(
            filled: data.keysCount,
            total: data.totalKeys,
            filledColor: palette.trackFilled,
            emptyColor: palette.trackEmpty,
          ),
          const SizedBox(height: 12),
          EventHeroActionButton(
            label: data.actionLabel,
            icon: data.actionIcon,
            onPressed: onAction,
            background: palette.buttonBackground,
            foreground: palette.buttonForeground,
            expand: true,
          ),
        ],
      ),
    );
  }
}

class _TicketField extends StatelessWidget {
  final String caption;
  final Color captionColor;
  final Widget child;

  const _TicketField({
    required this.caption,
    required this.captionColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          caption,
          style: GoogleFonts.poppins(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
            color: captionColor,
          ),
        ),
        const SizedBox(height: 3),
        child,
      ],
    );
  }
}
