import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class EventHeroPostcard extends StatelessWidget {
  final EventHeroData data;
  final VoidCallback onAction;
  final EventHeroTone tone;
  final bool showRewardBadge;

  const EventHeroPostcard({
    super.key,
    required this.data,
    required this.onAction,
    this.tone = EventHeroTone.light,
    this.showRewardBadge = false,
  });

  static const double _stackWidth = 116;
  static const double _stackHeight = 132;

  @override
  Widget build(BuildContext context) {
    final palette = EventHeroPalette.ofContext(context, tone);
    final onDark = tone == EventHeroTone.dark || context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceGradient == null ? palette.surfaceColor : null,
        gradient: palette.surfaceGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(
              height: 5,
              child: CustomPaint(painter: _AirmailStripePainter()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _stackWidth,
                        height: _stackHeight,
                        child: _PrintStack(stops: data.stops, cover: data),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInfo(palette, onDark)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  EventHeroDashedLine(color: palette.divider, dash: 3, gap: 4),
                  const SizedBox(height: 12),
                  if (showRewardBadge) ...[
                    EventHeroRewardBadgeChip(label: data.rewardBadgeLabel),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (data.showXp)
                              EventHeroXpChip(label: data.xpLabel),
                            ViajaChip(
                              label: data.metaChipLabel,
                              icon: data.metaChipIcon,
                              iconColor: AppColors.rewardAmber,
                              backgroundColor: palette.softFill,
                              textColor: palette.rankText,
                              fontSize: 10,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      EventHeroActionButton(
                        label: data.actionLabel,
                        icon: data.actionIcon,
                        onPressed: data.actionEnabled ? onAction : null,
                        background: palette.buttonBackground,
                        foreground: palette.buttonForeground,
                        height: 36,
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

  Widget _buildInfo(EventHeroPalette palette, bool onDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EventHeroStatusBadge(data: data, onDark: onDark),
        const SizedBox(height: 6),
        Text(
          data.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 15,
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
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: palette.accent,
          ),
        ),
        const SizedBox(height: 8),
        ViajaChip(
          label: data.countdownValue,
          icon: Icons.timer_outlined,
          backgroundColor: palette.softFill,
          textColor: palette.softText,
          fontSize: 10,
        ),
        const SizedBox(height: 10),
        EventHeroProgressHeader(
          data: data,
          textColor: palette.title,
          accentColor: palette.accent,
        ),
        if (!data.isAnnouncement) ...[
          const SizedBox(height: 6),
          EventHeroSegmentBar(
            filled: data.keysCount,
            total: data.totalKeys,
            filledColor: palette.trackFilled,
            emptyColor: palette.trackEmpty,
            height: 5,
          ),
        ],
      ],
    );
  }
}

class _PrintStack extends StatelessWidget {
  final List<EventHeroStop> stops;
  final EventHeroData cover;

  const _PrintStack({required this.stops, required this.cover});

  static const List<Offset> _positions = [
    Offset(30, 0),
    Offset(14, 16),
    Offset(0, 34),
  ];
  static const List<double> _angles = [0.13, -0.05, -0.1];

  @override
  Widget build(BuildContext context) {
    final items = stops.isEmpty
        ? [
            EventHeroStop(
              name: cover.title,
              photoAsset: cover.coverAsset,
              isClaimed: false,
              isNext: true,
            ),
          ]
        : stops.take(3).toList();
    final focusIndex = _focusIndex(items);
    final order = <int>[
      for (var i = 0; i < items.length; i++)
        if (i != focusIndex) i,
      focusIndex,
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var slot = 0; slot < order.length; slot++)
          Positioned(
            left: _positions[slot + 3 - order.length].dx,
            top: _positions[slot + 3 - order.length].dy,
            child: Transform.rotate(
              angle: _angles[slot + 3 - order.length],
              child: _PolaroidPrint(
                stop: items[order[slot]],
                isFront: slot == order.length - 1,
              ),
            ),
          ),
      ],
    );
  }

  int _focusIndex(List<EventHeroStop> items) {
    final next = items.indexWhere((s) => s.isNext);
    if (next >= 0) return next;
    final lastClaimed = items.lastIndexWhere((s) => s.isClaimed);
    return lastClaimed >= 0 ? lastClaimed : 0;
  }
}

class _PolaroidPrint extends StatelessWidget {
  final EventHeroStop stop;
  final bool isFront;

  const _PolaroidPrint({required this.stop, required this.isFront});

  static const double _photoSize = 70;

  @override
  Widget build(BuildContext context) {
    final veiled = !stop.isClaimed && !isFront;
    return Container(
      width: _photoSize + 8,
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.slateDivider),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadowNavy,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: _photoSize,
            height: _photoSize,
            child: Stack(
              children: [
                Positioned.fill(child: EventHeroPhoto(asset: stop.photoAsset)),
                if (veiled)
                  const Positioned.fill(
                    child: ColoredBox(color: AppColors.eventPrintVeil),
                  ),
                if (veiled)
                  const Center(
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: AppColors.cardWhite,
                    ),
                  ),
                if (stop.isClaimed)
                  const Positioned(right: 2, top: 2, child: _KeyStamp()),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            stop.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 7.5,
              fontWeight: FontWeight.w600,
              color: AppColors.slateTextMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyStamp extends StatelessWidget {
  const _KeyStamp();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.35,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.infoCyanPastel,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.infoCyanDark, width: 1.5),
        ),
        child: const Icon(
          Icons.vpn_key_rounded,
          size: 15,
          color: AppColors.infoCyanText,
        ),
      ),
    );
  }
}

class _AirmailStripePainter extends CustomPainter {
  const _AirmailStripePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 10.0;
    final colors = [AppColors.eventNavyEnd, AppColors.infoCyan];
    var x = -size.height;
    var i = 0;
    while (x < size.width + size.height) {
      final paint = Paint()..color = colors[i % colors.length];
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + size.height, 0)
        ..lineTo(x + size.height + stripe, 0)
        ..lineTo(x + stripe, size.height)
        ..close();
      canvas.drawPath(path, paint);
      x += stripe * 1.6;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _AirmailStripePainter oldDelegate) => false;
}
