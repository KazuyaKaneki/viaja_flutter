import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A container that paints a crisp dashed border around a circle or rounded rectangle.
class DashedBorderContainer extends StatelessWidget {
  final Color color;
  final double strokeWidth;
  final double borderRadius;
  final bool isCircle;
  final Color? backgroundColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Widget? child;
  final double dashLength;
  final double dashGap;

  const DashedBorderContainer({
    super.key,
    required this.color,
    this.strokeWidth = 1.5,
    this.borderRadius = 12,
    this.isCircle = false,
    this.backgroundColor,
    this.width,
    this.height,
    this.padding,
    this.child,
    this.dashLength = 4,
    this.dashGap = 3,
  });

  @override
  Widget build(BuildContext context) {
    // Di depan child: kalau di belakang, garisnya tertutup warna latar.
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(
        color: color,
        strokeWidth: strokeWidth,
        borderRadius: borderRadius,
        isCircle: isCircle,
        dashLength: dashLength,
        dashGap: dashGap,
      ),
      child: Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double borderRadius;
  final bool isCircle;
  final double dashLength;
  final double dashGap;

  const _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.borderRadius,
    required this.isCircle,
    required this.dashLength,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      math.max(0, size.width - strokeWidth),
      math.max(0, size.height - strokeWidth),
    );
    final path = Path();
    if (isCircle) {
      path.addOval(rect);
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)),
      );
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        strokeWidth != oldDelegate.strokeWidth ||
        borderRadius != oldDelegate.borderRadius ||
        isCircle != oldDelegate.isCircle ||
        dashLength != oldDelegate.dashLength ||
        dashGap != oldDelegate.dashGap;
  }
}
