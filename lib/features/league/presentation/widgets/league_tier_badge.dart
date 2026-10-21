import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';

class LeagueTierPalette {
  final LinearGradient body;
  final LinearGradient facet;
  final LinearGradient plate;
  final Color stroke;
  final Color ink;
  final Color accent;
  final Color paper;
  final Color secondary;

  const LeagueTierPalette({
    required this.body,
    required this.facet,
    required this.plate,
    required this.stroke,
    required this.ink,
    required this.accent,
    required this.paper,
    required this.secondary,
  });

  static LeagueTierPalette of(LeagueTierKind kind) {
    switch (kind) {
      case LeagueTierKind.bronze:
        return const LeagueTierPalette(
          body: AppColors.leagueBronzeBadgeGradient,
          facet: AppColors.leagueBronzeFacetGradient,
          plate: AppColors.leagueBronzePlateGradient,
          stroke: AppColors.leagueBronzeStroke,
          ink: AppColors.leagueBronzeDeep,
          accent: AppColors.leagueBronzePillText,
          paper: AppColors.leagueBronzePillBackground,
          secondary: AppColors.leagueBronzeMid,
        );
      case LeagueTierKind.silver:
        return const LeagueTierPalette(
          body: AppColors.leagueSilverBadgeGradient,
          facet: AppColors.leagueSilverCoreGradient,
          plate: AppColors.leagueSilverPlateGradient,
          stroke: AppColors.brandBlue,
          ink: AppColors.leagueSilverPillText,
          accent: AppColors.brandBlue,
          paper: AppColors.cardWhite,
          secondary: AppColors.leagueSilverBadgeDeep,
        );
      case LeagueTierKind.gold:
        return const LeagueTierPalette(
          body: AppColors.leagueGoldBadgeGradient,
          facet: AppColors.leagueGoldFacetGradient,
          plate: AppColors.leagueGoldPlateGradient,
          stroke: AppColors.rewardAmberText,
          ink: AppColors.leagueGoldLock,
          accent: AppColors.streakOrangeDark,
          paper: AppColors.cardWhite,
          secondary: AppColors.streakFlameCream,
        );
      case LeagueTierKind.emerald:
        return const LeagueTierPalette(
          body: AppColors.leagueEmeraldBadgeGradient,
          facet: AppColors.leagueEmeraldFacetGradient,
          plate: AppColors.leagueEmeraldPlateGradient,
          stroke: AppColors.leagueEmeraldDeep,
          ink: AppColors.leagueEmeraldDeep,
          accent: AppColors.streakOrange,
          paper: AppColors.cardWhite,
          secondary: AppColors.leagueEmeraldMid,
        );
      case LeagueTierKind.diamond:
        return const LeagueTierPalette(
          body: AppColors.leagueDiamondBadgeGradient,
          facet: AppColors.leagueDiamondFacetGradient,
          plate: AppColors.leagueDiamondPlateGradient,
          stroke: AppColors.leagueDiamondDeep,
          ink: AppColors.leagueDiamondDeep,
          accent: AppColors.rewardAmber,
          paper: AppColors.cardWhite,
          secondary: AppColors.leagueDiamondMid,
        );
    }
  }
}

class LeagueTierBadge extends StatelessWidget {
  static const double heightRatio = 1.125;

  final LeagueTierKind tier;
  final LeagueTierStatus state;
  final double size;
  final bool showGlow;
  final String? label;

  const LeagueTierBadge({
    super.key,
    required this.tier,
    required this.state,
    required this.size,
    this.showGlow = true,
    this.label,
  });

  factory LeagueTierBadge.fromTier(
    LeagueTier tier, {
    Key? key,
    required double size,
    bool showGlow = true,
  }) {
    return LeagueTierBadge(
      key: key,
      tier: tier.kind,
      state: tier.status,
      size: size,
      showGlow: showGlow,
      label: tier.displayName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = LeagueTierPalette.of(tier);
    final height = size * heightRatio;
    final markerSize = (size * 0.36).clamp(16.0, 28.0);
    return Semantics(
      label: label ?? tier.name,
      image: true,
      child: SizedBox(
        key: ValueKey('league-tier-${tier.name}-${state.name}'),
        width: size,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: LeagueTierBadgePainter(
                  kind: tier,
                  palette: palette,
                  state: state,
                  showGlow: showGlow,
                ),
              ),
            ),
            if (state == LeagueTierStatus.passed)
              Positioned(
                right: -3,
                bottom: 0,
                child: _StatusMarker(
                  key: ValueKey('league-tier-passed-${tier.name}'),
                  size: markerSize,
                  color: AppColors.successGreen,
                  icon: Icons.check_rounded,
                ),
              ),
            if (state == LeagueTierStatus.locked)
              Positioned(
                right: -3,
                bottom: 0,
                child: _StatusMarker(
                  key: ValueKey('league-tier-locked-${tier.name}'),
                  size: markerSize,
                  color: AppColors.slateTextMuted,
                  icon: Icons.lock_rounded,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusMarker extends StatelessWidget {
  final double size;
  final Color color;
  final IconData icon;

  const _StatusMarker({
    super.key,
    required this.size,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cardWhite, width: 2),
      ),
      child: Icon(icon, size: size * 0.6, color: AppColors.cardWhite),
    );
  }
}

class LeagueTierBadgePainter extends CustomPainter {
  final LeagueTierKind kind;
  final LeagueTierPalette palette;
  final LeagueTierStatus state;
  final bool showGlow;

  const LeagueTierBadgePainter({
    required this.kind,
    required this.palette,
    required this.state,
    required this.showGlow,
  });

  bool get _isCurrent => state == LeagueTierStatus.current;

  static List<Offset> hexPoints(Rect rect) {
    final cx = rect.center.dx;
    return [
      Offset(cx, rect.top),
      Offset(rect.right, rect.top + rect.height * 0.25),
      Offset(rect.right, rect.top + rect.height * 0.75),
      Offset(cx, rect.bottom),
      Offset(rect.left, rect.top + rect.height * 0.75),
      Offset(rect.left, rect.top + rect.height * 0.25),
    ];
  }

  static Path roundedPolygon(List<Offset> points, double radius) {
    final path = Path();
    final count = points.length;
    for (var i = 0; i < count; i++) {
      final prev = points[(i - 1 + count) % count];
      final current = points[i];
      final next = points[(i + 1) % count];
      final toPrev = prev - current;
      final toNext = next - current;
      final r = math.min(
        radius,
        math.min(toPrev.distance, toNext.distance) / 2,
      );
      final start = current + toPrev / toPrev.distance * r;
      final end = current + toNext / toNext.distance * r;
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(current.dx, current.dy, end.dx, end.dy);
    }
    path.close();
    return path;
  }

  static Rect _scaled(Rect rect, double factor) {
    return Rect.fromCenter(
      center: rect.center,
      width: rect.width * factor,
      height: rect.height * factor,
    );
  }

  static void drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 4,
    double gap = 3,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = _isCurrent ? math.max(2.0, size.width * 0.03) : 1.5;
    final outerRect = (Offset.zero & size).deflate(strokeWidth / 2);
    final cornerRadius = size.width * 0.08;
    final outerPoints = hexPoints(outerRect);
    final outerPath = roundedPolygon(outerPoints, cornerRadius);

    if (_isCurrent && showGlow) {
      canvas.drawPath(
        outerPath,
        Paint()
          ..color = AppColors.brandBlue.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    canvas.drawPath(
      outerPath,
      Paint()..shader = palette.body.createShader(outerRect),
    );

    final innerRect = _scaled(outerRect, 0.7);
    final innerPoints = hexPoints(innerRect);

    final bevelPaint = Paint()
      ..color = AppColors.cardWhite.withValues(alpha: 0.35)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < outerPoints.length; i++) {
      canvas.drawLine(outerPoints[i], innerPoints[i], bevelPaint);
    }

    if (_isCurrent) {
      final ringPath = roundedPolygon(
        hexPoints(_scaled(outerRect, 0.85)),
        cornerRadius * 0.85,
      );
      drawDashedPath(
        canvas,
        ringPath,
        Paint()
          ..color = AppColors.brandBlueLight
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
    }

    final innerPath = roundedPolygon(innerPoints, cornerRadius * 0.6);
    canvas.drawPath(
      innerPath,
      Paint()..shader = palette.plate.createShader(innerRect),
    );

    if (_isCurrent) {
      canvas.drawPath(
        innerPath,
        Paint()
          ..shader = ui.Gradient.radial(
            innerRect.topLeft +
                Offset(innerRect.width * 0.3, innerRect.height * 0.25),
            innerRect.width * 0.55,
            [
              AppColors.cardWhite.withValues(alpha: 0.7),
              AppColors.cardWhite.withValues(alpha: 0),
            ],
          ),
      );
    }

    canvas.drawPath(
      innerPath,
      Paint()
        ..color = _isCurrent
            ? palette.stroke.withValues(alpha: 0.55)
            : AppColors.cardWhite.withValues(alpha: 0.5)
        ..strokeWidth = _isCurrent ? 1.2 : 0.8
        ..style = PaintingStyle.stroke,
    );

    final glyphSide = innerRect.width * 0.8;
    final glyphRect = Rect.fromCenter(
      center: innerRect.center,
      width: glyphSide,
      height: glyphSide,
    );
    final dimmed = state == LeagueTierStatus.locked;
    if (dimmed) {
      canvas.saveLayer(
        glyphRect.inflate(glyphSide * 0.1),
        Paint()..color = AppColors.black.withValues(alpha: 0.4),
      );
    }
    LeagueTierGlyphs.paint(canvas, kind, glyphRect, palette);
    if (dimmed) canvas.restore();

    canvas.drawPath(
      outerPath,
      Paint()
        ..color = palette.stroke
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant LeagueTierBadgePainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.palette != palette ||
        oldDelegate.state != state ||
        oldDelegate.showGlow != showGlow;
  }
}

class LeagueTierGlyphs {
  const LeagueTierGlyphs._();

  static void paint(
    Canvas canvas,
    LeagueTierKind kind,
    Rect box,
    LeagueTierPalette palette,
  ) {
    final g = _GlyphCanvas(canvas, box);
    switch (kind) {
      case LeagueTierKind.bronze:
        _backpack(g, palette);
      case LeagueTierKind.silver:
        _compass(g, palette);
      case LeagueTierKind.gold:
        _map(g, palette);
      case LeagueTierKind.emerald:
        _mountain(g, palette);
      case LeagueTierKind.diamond:
        _globe(g, palette);
    }
  }

  static void _backpack(_GlyphCanvas g, LeagueTierPalette p) {
    g.stroke(
      Path()
        ..moveTo(g.x(40), g.y(30))
        ..cubicTo(g.x(40), g.y(14), g.x(60), g.y(14), g.x(60), g.y(30)),
      p.ink,
      6,
    );
    g.fill(
      Path()
        ..moveTo(g.x(18), g.y(58))
        ..lineTo(g.x(26), g.y(52))
        ..lineTo(g.x(26), g.y(82))
        ..lineTo(g.x(18), g.y(80))
        ..close(),
      p.secondary,
    );
    g.fill(
      Path()
        ..moveTo(g.x(82), g.y(58))
        ..lineTo(g.x(74), g.y(52))
        ..lineTo(g.x(74), g.y(82))
        ..lineTo(g.x(82), g.y(80))
        ..close(),
      p.secondary,
    );
    g.fill(Path()..addRRect(g.rrect(24, 26, 76, 92, 13)), p.ink);
    g.fill(
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            g.rect(24, 26, 76, 50),
            topLeft: Radius.circular(g.s(13)),
            topRight: Radius.circular(g.s(13)),
            bottomLeft: Radius.circular(g.s(4)),
            bottomRight: Radius.circular(g.s(4)),
          ),
        ),
      p.accent,
    );
    g.fill(Path()..addRRect(g.rrect(44, 44, 56, 56, 2.5)), p.paper);
    g.fill(Path()..addRRect(g.rrect(34, 62, 66, 84, 5)), p.paper);
    g.stroke(
      Path()
        ..moveTo(g.x(34), g.y(70))
        ..lineTo(g.x(66), g.y(70)),
      p.ink,
      3,
    );
  }

  static void _compass(_GlyphCanvas g, LeagueTierPalette p) {
    final center = g.point(50, 50);
    g.canvas.drawCircle(center, g.s(42), Paint()..color = p.paper);
    g.canvas.drawCircle(
      center,
      g.s(42),
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(6),
    );
    final tick = Paint()
      ..color = p.ink
      ..strokeWidth = g.s(3.5)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      if (i.isEven) continue;
      final angle = i * math.pi / 4;
      final dir = Offset(math.cos(angle), math.sin(angle));
      g.canvas.drawLine(
        center + dir * g.s(30),
        center + dir * g.s(35),
        tick,
      );
    }
    g.fill(
      Path()
        ..moveTo(g.x(78), g.y(50))
        ..lineTo(g.x(50), g.y(43))
        ..lineTo(g.x(22), g.y(50))
        ..lineTo(g.x(50), g.y(57))
        ..close(),
      p.secondary,
    );
    g.fill(
      Path()
        ..moveTo(g.x(50), g.y(12))
        ..lineTo(g.x(60), g.y(50))
        ..lineTo(g.x(40), g.y(50))
        ..close(),
      p.accent,
    );
    g.fill(
      Path()
        ..moveTo(g.x(50), g.y(88))
        ..lineTo(g.x(60), g.y(50))
        ..lineTo(g.x(40), g.y(50))
        ..close(),
      p.ink,
    );
    g.canvas.drawCircle(center, g.s(6), Paint()..color = p.paper);
    g.canvas.drawCircle(
      center,
      g.s(6),
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(2.5),
    );
  }

  static void _map(_GlyphCanvas g, LeagueTierPalette p) {
    final left = Path()
      ..moveTo(g.x(10), g.y(30))
      ..lineTo(g.x(37), g.y(20))
      ..lineTo(g.x(37), g.y(80))
      ..lineTo(g.x(10), g.y(90))
      ..close();
    final middle = Path()
      ..moveTo(g.x(37), g.y(20))
      ..lineTo(g.x(63), g.y(30))
      ..lineTo(g.x(63), g.y(90))
      ..lineTo(g.x(37), g.y(80))
      ..close();
    final right = Path()
      ..moveTo(g.x(63), g.y(30))
      ..lineTo(g.x(90), g.y(20))
      ..lineTo(g.x(90), g.y(80))
      ..lineTo(g.x(63), g.y(90))
      ..close();
    g.fill(left, p.paper);
    g.fill(middle, p.secondary);
    g.fill(right, p.paper);
    for (final panel in [left, middle, right]) {
      g.stroke(panel, p.ink, 4);
    }
    final route = Path()
      ..moveTo(g.x(18), g.y(76))
      ..cubicTo(g.x(30), g.y(62), g.x(42), g.y(80), g.x(52), g.y(62))
      ..cubicTo(g.x(58), g.y(52), g.x(64), g.y(58), g.x(70), g.y(50));
    LeagueTierBadgePainter.drawDashedPath(
      g.canvas,
      route,
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(4)
        ..strokeCap = StrokeCap.round,
      dash: g.s(7),
      gap: g.s(5),
    );
    final pin = Path()
      ..moveTo(g.x(72), g.y(54))
      ..cubicTo(g.x(62), g.y(42), g.x(60), g.y(38), g.x(60), g.y(32))
      ..arcToPoint(
        g.point(84, 32),
        radius: Radius.circular(g.s(12)),
        clockwise: true,
      )
      ..cubicTo(g.x(84), g.y(38), g.x(82), g.y(42), g.x(72), g.y(54))
      ..close();
    g.fill(pin, p.accent);
    g.canvas.drawCircle(g.point(72, 32), g.s(4.5), Paint()..color = p.paper);
  }

  static void _mountain(_GlyphCanvas g, LeagueTierPalette p) {
    g.fill(
      Path()
        ..moveTo(g.x(46), g.y(86))
        ..lineTo(g.x(70), g.y(40))
        ..lineTo(g.x(96), g.y(86))
        ..close(),
      p.secondary,
    );
    g.fill(
      Path()
        ..moveTo(g.x(4), g.y(86))
        ..lineTo(g.x(40), g.y(26))
        ..lineTo(g.x(76), g.y(86))
        ..close(),
      p.ink,
    );
    g.fill(
      Path()
        ..moveTo(g.x(40), g.y(26))
        ..lineTo(g.x(51), g.y(44))
        ..lineTo(g.x(45), g.y(41))
        ..lineTo(g.x(40), g.y(47))
        ..lineTo(g.x(35), g.y(41))
        ..lineTo(g.x(29), g.y(44))
        ..close(),
      p.paper,
    );
    g.stroke(
      Path()
        ..moveTo(g.x(40), g.y(27))
        ..lineTo(g.x(40), g.y(6)),
      p.ink,
      4,
    );
    g.fill(
      Path()
        ..moveTo(g.x(41), g.y(6))
        ..lineTo(g.x(60), g.y(11.5))
        ..lineTo(g.x(41), g.y(17))
        ..close(),
      p.accent,
    );
    g.fill(Path()..addRRect(g.rrect(4, 84, 96, 90, 3)), p.ink);
  }

  static void _globe(_GlyphCanvas g, LeagueTierPalette p) {
    final center = g.point(46, 54);
    final radius = g.s(32);
    g.canvas.drawCircle(center, radius, Paint()..color = p.secondary);
    final line = Paint()
      ..color = p.paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.s(3);
    g.canvas.drawOval(
      Rect.fromCenter(center: center, width: g.s(30), height: radius * 2),
      line,
    );
    g.canvas.drawLine(
      center.translate(0, -radius),
      center.translate(0, radius),
      line,
    );
    g.canvas.drawLine(
      center.translate(-radius, 0),
      center.translate(radius, 0),
      line,
    );
    g.canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(4),
    );

    final orbitCenter = g.point(50, 52);
    const tilt = -0.42;
    final rx = g.s(46);
    final ry = g.s(15);
    g.canvas.save();
    g.canvas.translate(orbitCenter.dx, orbitCenter.dy);
    g.canvas.rotate(tilt);
    LeagueTierBadgePainter.drawDashedPath(
      g.canvas,
      Path()
        ..addOval(Rect.fromCenter(
          center: Offset.zero,
          width: rx * 2,
          height: ry * 2,
        )),
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(3)
        ..strokeCap = StrokeCap.round,
      dash: g.s(7),
      gap: g.s(4),
    );
    const t = -0.95;
    final planePos = Offset(rx * math.cos(t), ry * math.sin(t));
    final tangent = math.atan2(ry * math.cos(t), -rx * math.sin(t));
    g.canvas.translate(planePos.dx, planePos.dy);
    g.canvas.rotate(tangent + math.pi);
    final u = g.s(1);
    final plane = Path()
      ..moveTo(12 * u, 0)
      ..cubicTo(12 * u, -2.4 * u, 10 * u, -2.6 * u, 8 * u, -2.6 * u)
      ..lineTo(3 * u, -2.6 * u)
      ..lineTo(-3 * u, -11 * u)
      ..lineTo(-7 * u, -11 * u)
      ..lineTo(-3 * u, -2.6 * u)
      ..lineTo(-8 * u, -2.6 * u)
      ..lineTo(-11 * u, -6.5 * u)
      ..lineTo(-14 * u, -6.5 * u)
      ..lineTo(-12 * u, 0)
      ..lineTo(-14 * u, 6.5 * u)
      ..lineTo(-11 * u, 6.5 * u)
      ..lineTo(-8 * u, 2.6 * u)
      ..lineTo(-3 * u, 2.6 * u)
      ..lineTo(-7 * u, 11 * u)
      ..lineTo(-3 * u, 11 * u)
      ..lineTo(3 * u, 2.6 * u)
      ..lineTo(8 * u, 2.6 * u)
      ..cubicTo(10 * u, 2.6 * u, 12 * u, 2.4 * u, 12 * u, 0)
      ..close();
    g.canvas.drawPath(plane, Paint()..color = p.accent);
    g.canvas.drawPath(
      plane,
      Paint()
        ..color = p.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.s(1.6)
        ..strokeJoin = StrokeJoin.round,
    );
    g.canvas.restore();
  }
}

class _GlyphCanvas {
  final Canvas canvas;
  final Rect box;

  const _GlyphCanvas(this.canvas, this.box);

  double s(double units) => box.width * units / 100;

  double x(double units) => box.left + s(units);

  double y(double units) => box.top + box.height * units / 100;

  Offset point(double px, double py) => Offset(x(px), y(py));

  Rect rect(double l, double t, double r, double b) =>
      Rect.fromLTRB(x(l), y(t), x(r), y(b));

  RRect rrect(double l, double t, double r, double b, double radius) =>
      RRect.fromRectAndRadius(rect(l, t, r, b), Radius.circular(s(radius)));

  void fill(Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color);
  }

  void stroke(Path path, Color color, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s(width)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
}
