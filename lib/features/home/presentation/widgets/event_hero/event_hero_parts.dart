import 'package:viaja_app/core/widgets/destination_image.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

enum EventHeroTone { light, dark }

class EventHeroPalette {
  final Gradient? surfaceGradient;
  final Color surfaceColor;
  final Color border;
  final Color title;
  final Color muted;
  final Color accent;
  final Color trackFilled;
  final Color trackEmpty;
  final Color buttonBackground;
  final Color buttonForeground;
  final Color softFill;
  final Color softText;
  final Color rankText;
  final Color divider;
  final Color shadow;

  const EventHeroPalette({
    this.surfaceGradient,
    required this.surfaceColor,
    required this.border,
    required this.title,
    required this.muted,
    required this.accent,
    required this.trackFilled,
    required this.trackEmpty,
    required this.buttonBackground,
    required this.buttonForeground,
    required this.softFill,
    required this.softText,
    required this.rankText,
    required this.divider,
    required this.shadow,
  });

  static const EventHeroPalette light = EventHeroPalette(
    surfaceColor: AppColors.cardWhite,
    border: AppColors.slateBorder,
    title: AppColors.navyDarkText,
    muted: AppColors.slateTextMuted,
    accent: AppColors.infoCyanText,
    trackFilled: AppColors.infoCyanDark,
    trackEmpty: AppColors.slateDivider,
    buttonBackground: AppColors.eventNavyEnd,
    buttonForeground: AppColors.cardWhite,
    softFill: AppColors.eventNavyTint,
    softText: AppColors.navyDarkText,
    rankText: AppColors.navyDarkText,
    divider: AppColors.slateBorderLight,
    shadow: AppColors.shadowLight,
  );

  static const EventHeroPalette dark = EventHeroPalette(
    surfaceGradient: AppColors.eventHeroNavyGradient,
    surfaceColor: AppColors.eventNavyStart,
    border: AppColors.eventBorderCyan,
    title: AppColors.cardWhite,
    muted: AppColors.eventMutedOnDark,
    accent: AppColors.infoCyan,
    trackFilled: AppColors.infoCyan,
    trackEmpty: AppColors.eventTrackEmptyDark,
    buttonBackground: AppColors.cardWhite,
    buttonForeground: AppColors.navyDarkText,
    softFill: AppColors.eventGlassFill,
    softText: AppColors.cardWhite,
    rankText: AppColors.goldPillText,
    divider: AppColors.eventGlassBorder,
    shadow: AppColors.eventShadowNavy,
  );

  static EventHeroPalette of(EventHeroTone tone) {
    return tone == EventHeroTone.light ? light : dark;
  }

  static EventHeroPalette ofContext(BuildContext context, EventHeroTone tone) {
    if (tone == EventHeroTone.dark) return dark;
    if (!context.isDarkMode) return light;
    return EventHeroPalette(
      surfaceColor: context.cardBg,
      border: context.borderColor,
      title: context.textPrimary,
      muted: context.textMuted,
      accent: context.brandColor,
      trackFilled: context.brandColor,
      trackEmpty: context.dividerColor,
      buttonBackground: AppColors.brandBlue,
      buttonForeground: AppColors.cardWhite,
      softFill: context.subtleBg,
      softText: context.textPrimary,
      rankText: context.textPrimary,
      divider: context.borderLight,
      shadow: Colors.black.withValues(alpha: 0.28),
    );
  }
}

class EventHeroPhoto extends StatelessWidget {
  final String asset;
  final BoxFit fit;
  final double? width;
  final double? height;

  const EventHeroPhoto({
    super.key,
    required this.asset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image(
      image: destinationImageProvider(asset),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          EventHeroPhotoFallback(width: width, height: height),
    );
  }
}

class EventHeroPhotoFallback extends StatelessWidget {
  final double? width;
  final double? height;

  const EventHeroPhotoFallback({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: AppColors.eventHeroNavyGradient,
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.landscape_rounded,
        color: AppColors.eventBorderCyan,
        size: 28,
      ),
    );
  }
}

class EventHeroStatusBadge extends StatelessWidget {
  final EventHeroData data;
  final bool onDark;
  final Color background;

  const EventHeroStatusBadge({
    super.key,
    required this.data,
    required this.onDark,
    this.background = AppColors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = data.isCompleted
        ? AppColors.slateTextLight
        : AppColors.streakOrange;
    final textColor = data.isCompleted
        ? (onDark ? AppColors.slateTextLight : AppColors.slateTextMuted)
        : (onDark ? AppColors.streakOrange : AppColors.streakOrangeText);
    return ViajaChip(
      label: data.badgeLabel,
      icon: data.isCompleted
          ? Icons.flag_rounded
          : Icons.local_fire_department_rounded,
      backgroundColor: background,
      textColor: textColor,
      iconColor: onDark || data.isCompleted
          ? textColor
          : AppColors.streakOrange,
      fontSize: 10,
      border: Border.all(color: borderColor, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    );
  }
}

class EventHeroXpChip extends StatelessWidget {
  final String label;

  const EventHeroXpChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return ViajaChip(
      label: label,
      icon: Icons.flash_on_rounded,
      backgroundColor: isDark
          ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
          : AppColors.rewardAmberPastel,
      textColor: isDark ? AppColors.rewardAmber : AppColors.rewardAmberText,
      fontSize: 10,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    );
  }
}

class EventHeroRewardBadgeChip extends StatelessWidget {
  final String label;
  final String? compactLabel;

  const EventHeroRewardBadgeChip({
    super.key,
    required this.label,
    this.compactLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final chip = ViajaChip(
      label: compactLabel ?? label,
      icon: Icons.military_tech_rounded,
      backgroundColor: isDark
          ? AppColors.missionPurple.withValues(alpha: 0.18)
          : AppColors.missionPurplePastel,
      textColor: isDark
          ? const Color(0xFFC084FC)
          : AppColors.missionPurpleText,
      fontSize: 10,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    );
    if (compactLabel == null) return chip;
    return Tooltip(
      message: label,
      child: Semantics(label: label, excludeSemantics: true, child: chip),
    );
  }
}

class EventHeroGlassChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color background;

  const EventHeroGlassChip({
    super.key,
    required this.label,
    required this.icon,
    this.iconColor = AppColors.cardWhite,
    this.textColor = AppColors.cardWhite,
    this.background = AppColors.eventGlassFill,
  });

  @override
  Widget build(BuildContext context) {
    return ViajaChip(
      label: label,
      icon: icon,
      iconColor: iconColor,
      backgroundColor: background,
      textColor: textColor,
      fontSize: 10,
      border: Border.all(color: AppColors.eventGlassBorder, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}

class EventHeroActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double height;
  final bool expand;

  const EventHeroActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.height = 38,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.45),
          disabledForegroundColor: foreground.withValues(alpha: 0.7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(icon, size: 16, color: foreground),
          ],
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class EventHeroProgressHeader extends StatelessWidget {
  final EventHeroData data;
  final Color textColor;
  final Color accentColor;

  const EventHeroProgressHeader({
    super.key,
    required this.data,
    required this.textColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isAnnouncement) {
      return Row(
        children: [
          Icon(Icons.place_rounded, size: 13, color: accentColor),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              data.announcementInfo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Icon(Icons.vpn_key_rounded, size: 13, color: accentColor),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            data.progressText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${data.percentage}%',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}

class EventHeroSegmentBar extends StatelessWidget {
  final int filled;
  final int total;
  final Color filledColor;
  final Color emptyColor;
  final double height;

  const EventHeroSegmentBar({
    super.key,
    required this.filled,
    required this.total,
    required this.filledColor,
    required this.emptyColor,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (index) {
        return Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(right: index == total - 1 ? 0 : 5),
            decoration: BoxDecoration(
              color: index < filled ? filledColor : emptyColor,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        );
      }),
    );
  }
}

class EventKeyTrail extends StatelessWidget {
  final List<EventHeroStop> stops;
  final double nodeSize;

  const EventKeyTrail({super.key, required this.stops, this.nodeSize = 26});

  @override
  Widget build(BuildContext context) {
    if (stops.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = constraints.maxWidth / stops.length;
        return Stack(
          children: [
            Positioned(
              top: nodeSize / 2 - 1,
              left: columnWidth / 2,
              right: columnWidth / 2,
              height: 2,
              child: CustomPaint(
                painter: _TrailPainter(
                  segmentsSolid: [
                    for (var i = 0; i < stops.length - 1; i++)
                      stops[i].isClaimed && stops[i + 1].isClaimed,
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (final stop in stops)
                  Expanded(
                    child: Column(
                      children: [
                        _TrailNode(stop: stop, size: nodeSize),
                        const SizedBox(height: 4),
                        Text(
                          stop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: stop.isNext
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: stop.isClaimed || stop.isNext
                                ? AppColors.cardWhite
                                : AppColors.eventMutedOnDark,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _TrailNode extends StatelessWidget {
  final EventHeroStop stop;
  final double size;

  const _TrailNode({required this.stop, required this.size});

  @override
  Widget build(BuildContext context) {
    if (stop.isClaimed) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.infoCyan,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.vpn_key_rounded,
          size: size * 0.55,
          color: AppColors.navyDarkText,
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: stop.isNext ? AppColors.eventNavyEnd : AppColors.eventNavyStart,
        shape: BoxShape.circle,
        border: Border.all(
          color: stop.isNext ? AppColors.infoCyan : AppColors.eventGlassBorder,
          width: stop.isNext ? 1.6 : 1,
        ),
      ),
      child: Icon(
        stop.isNext ? Icons.vpn_key_outlined : Icons.lock_outline_rounded,
        size: size * 0.48,
        color: stop.isNext ? AppColors.infoCyan : AppColors.eventMutedOnDark,
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  final List<bool> segmentsSolid;

  const _TrailPainter({required this.segmentsSolid});

  @override
  void paint(Canvas canvas, Size size) {
    if (segmentsSolid.isEmpty) return;
    final segmentWidth = size.width / segmentsSolid.length;
    final y = size.height / 2;
    for (var i = 0; i < segmentsSolid.length; i++) {
      final startX = i * segmentWidth;
      final endX = startX + segmentWidth;
      final paint = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = segmentsSolid[i]
            ? AppColors.infoCyan
            : AppColors.eventGlassBorder;
      if (segmentsSolid[i]) {
        canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
      } else {
        var x = startX;
        while (x < endX) {
          canvas.drawLine(
            Offset(x, y),
            Offset(math.min(x + 4, endX), y),
            paint,
          );
          x += 8;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) {
    if (oldDelegate.segmentsSolid.length != segmentsSolid.length) return true;
    for (var i = 0; i < segmentsSolid.length; i++) {
      if (oldDelegate.segmentsSolid[i] != segmentsSolid[i]) return true;
    }
    return false;
  }
}

class EventHeroDashedLine extends StatelessWidget {
  final Axis axis;
  final Color color;
  final double dash;
  final double gap;
  final double thickness;

  const EventHeroDashedLine({
    super.key,
    required this.color,
    this.axis = Axis.horizontal,
    this.dash = 4,
    this.gap = 4,
    this.thickness = 1,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: axis == Axis.horizontal
          ? Size(double.infinity, thickness)
          : Size(thickness, double.infinity),
      painter: _DashedLinePainter(
        axis: axis,
        color: color,
        dash: dash,
        gap: gap,
        thickness: thickness,
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Axis axis;
  final Color color;
  final double dash;
  final double gap;
  final double thickness;

  const _DashedLinePainter({
    required this.axis,
    required this.color,
    required this.dash,
    required this.gap,
    required this.thickness,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    final length = axis == Axis.horizontal ? size.width : size.height;
    var offset = 0.0;
    while (offset < length) {
      final end = math.min(offset + dash, length);
      if (axis == Axis.horizontal) {
        final y = size.height / 2;
        canvas.drawLine(Offset(offset, y), Offset(end, y), paint);
      } else {
        final x = size.width / 2;
        canvas.drawLine(Offset(x, offset), Offset(x, end), paint);
      }
      offset += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.axis != axis ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap ||
        oldDelegate.thickness != thickness;
  }
}

class EventTicketShapeBorder extends ShapeBorder {
  final double notchX;
  final double notchRadius;
  final double radius;
  final BorderSide side;

  const EventTicketShapeBorder({
    required this.notchX,
    this.notchRadius = 9,
    this.radius = 22,
    this.side = BorderSide.none,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect, textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = math.min(radius, rect.shortestSide / 2);
    final cx = rect.left + notchX;
    final n = notchRadius;
    return Path()
      ..moveTo(rect.left + r, rect.top)
      ..lineTo(cx - n, rect.top)
      ..arcToPoint(
        Offset(cx + n, rect.top),
        radius: Radius.circular(n),
        clockwise: false,
      )
      ..lineTo(rect.right - r, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + r), radius: Radius.circular(r))
      ..lineTo(rect.right, rect.bottom - r)
      ..arcToPoint(
        Offset(rect.right - r, rect.bottom),
        radius: Radius.circular(r),
      )
      ..lineTo(cx + n, rect.bottom)
      ..arcToPoint(
        Offset(cx - n, rect.bottom),
        radius: Radius.circular(n),
        clockwise: false,
      )
      ..lineTo(rect.left + r, rect.bottom)
      ..arcToPoint(
        Offset(rect.left, rect.bottom - r),
        radius: Radius.circular(r),
      )
      ..lineTo(rect.left, rect.top + r)
      ..arcToPoint(Offset(rect.left + r, rect.top), radius: Radius.circular(r))
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      getOuterPath(rect, textDirection: textDirection),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) {
    return EventTicketShapeBorder(
      notchX: notchX,
      notchRadius: notchRadius * t,
      radius: radius * t,
      side: side.scale(t),
    );
  }
}
