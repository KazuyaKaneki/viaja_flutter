import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class StreakFlameIllustration extends StatelessWidget {
  final double size;

  const StreakFlameIllustration({super.key, this.size = 116});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: StreakFlamePainter()),
    );
  }
}

class StreakFlamePainter extends CustomPainter {
  const StreakFlamePainter();

  static const double _base = 116;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _base;
    canvas.save();
    canvas.translate(
      (size.width - _base * scale) / 2,
      (size.height - _base * scale) / 2,
    );
    canvas.scale(scale);

    final fill = Paint()..style = PaintingStyle.fill;

    fill.color = AppColors.streakOrangeText.withValues(alpha: 0.28);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(58, 104), width: 70, height: 12),
      fill,
    );

    fill.color = AppColors.streakOrange;
    canvas.drawPath(_outerFlame(), fill);

    fill.color = AppColors.streakFlameLight;
    canvas.drawPath(_innerFlame(), fill);

    fill.color = AppColors.streakFlameCream;
    canvas.drawPath(_core(), fill);

    fill.color = AppColors.streakSparkle;
    canvas.drawPath(_diamond(const Offset(18, 32), 7), fill);
    canvas.drawPath(_diamond(const Offset(99, 22), 5), fill);

    canvas.restore();
  }

  Path _outerFlame() {
    return Path()
      ..moveTo(58, 102)
      ..cubicTo(34, 102, 22, 86, 24, 68)
      ..cubicTo(26, 52, 36, 44, 40, 30)
      ..cubicTo(46, 40, 46, 48, 50, 52)
      ..cubicTo(52, 36, 58, 22, 66, 8)
      ..cubicTo(70, 26, 78, 34, 84, 46)
      ..cubicTo(90, 56, 94, 66, 92, 76)
      ..cubicTo(90, 92, 76, 102, 58, 102)
      ..close();
  }

  Path _innerFlame() {
    return Path()
      ..moveTo(58, 98)
      ..cubicTo(42, 98, 34, 88, 36, 76)
      ..cubicTo(38, 64, 46, 58, 50, 46)
      ..cubicTo(54, 56, 58, 60, 60, 64)
      ..cubicTo(62, 54, 66, 48, 70, 38)
      ..cubicTo(76, 52, 82, 62, 80, 76)
      ..cubicTo(79, 90, 70, 98, 58, 98)
      ..close();
  }

  Path _core() {
    return Path()
      ..moveTo(58, 94)
      ..cubicTo(49, 94, 45, 87, 46, 80)
      ..cubicTo(47, 72, 54, 68, 58, 58)
      ..cubicTo(62, 68, 69, 72, 70, 80)
      ..cubicTo(71, 87, 67, 94, 58, 94)
      ..close();
  }

  Path _diamond(Offset center, double radius) {
    return Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.7, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.7, center.dy)
      ..close();
  }

  @override
  bool shouldRepaint(covariant StreakFlamePainter oldDelegate) => false;
}
