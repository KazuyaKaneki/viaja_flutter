import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class JourneyRouteIllustration extends StatelessWidget {
  final double height;

  const JourneyRouteIllustration({super.key, this.height = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('journey-route-illustration'),
      width: double.infinity,
      height: height,
      child: const CustomPaint(painter: JourneyRoutePainter()),
    );
  }
}

class JourneyRoutePainter extends CustomPainter {
  const JourneyRoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.58, h * 0.2),
      h * 0.13,
      Paint()..color = AppColors.streakSparkle.withValues(alpha: 0.9),
    );

    final farHills = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.14, h * 0.34, w * 0.3, h * 0.56)
      ..quadraticBezierTo(w * 0.46, h * 0.28, w * 0.64, h * 0.52)
      ..quadraticBezierTo(w * 0.8, h * 0.3, w, h * 0.5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      farHills,
      Paint()..color = AppColors.white.withValues(alpha: 0.16),
    );

    final nearHills = Path()
      ..moveTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.22, h * 0.6, w * 0.44, h * 0.8)
      ..quadraticBezierTo(w * 0.66, h * 0.62, w * 0.84, h * 0.76)
      ..quadraticBezierTo(w * 0.94, h * 0.7, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      nearHills,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.6),
          Offset(0, h),
          [
            AppColors.white.withValues(alpha: 0.3),
            AppColors.white.withValues(alpha: 0.12),
          ],
        ),
    );

    final start = Offset(w * 0.06, h * 0.82);
    final end = Offset(w * 0.9, h * 0.52);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.2, h * 0.5, w * 0.3, h * 0.92, w * 0.46, h * 0.66)
      ..cubicTo(w * 0.6, h * 0.42, w * 0.72, h * 0.78, end.dx, end.dy);

    canvas.drawPath(
      route,
      Paint()
        ..color = AppColors.journeyForestText.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    _drawDashed(
      canvas,
      route,
      Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final metric = route.computeMetrics().first;
    for (final fraction in [0.36, 0.68]) {
      final tangent = metric.getTangentForOffset(metric.length * fraction);
      if (tangent == null) continue;
      canvas.drawCircle(tangent.position, 5, Paint()..color = AppColors.white);
      canvas.drawCircle(
        tangent.position,
        2.5,
        Paint()..color = AppColors.successGreenDark,
      );
    }

    canvas.drawCircle(start, 7, Paint()..color = AppColors.white);
    canvas.drawCircle(start, 3.5, Paint()..color = AppColors.successGreenDark);

    _drawPin(canvas, end, math.min(16.0, h * 0.2));
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    const dash = 7.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  void _drawPin(Canvas canvas, Offset tip, double radius) {
    final center = tip.translate(0, -radius * 1.55);
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        center.dx - radius * 0.7,
        center.dy + radius * 0.9,
        center.dx - radius,
        center.dy + radius * 0.4,
        center.dx - radius,
        center.dy,
      )
      ..arcToPoint(
        center.translate(radius, 0),
        radius: Radius.circular(radius),
      )
      ..cubicTo(
        center.dx + radius,
        center.dy + radius * 0.4,
        center.dx + radius * 0.7,
        center.dy + radius * 0.9,
        tip.dx,
        tip.dy,
      )
      ..close();
    canvas.drawShadow(pin, AppColors.journeyForestText, 3, false);
    canvas.drawPath(pin, Paint()..color = AppColors.streakOrange);
    canvas.drawCircle(center, radius * 0.42, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(covariant JourneyRoutePainter oldDelegate) => false;
}
