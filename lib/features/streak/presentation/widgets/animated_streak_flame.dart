import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Campfire illustration with smooth living motion:
/// - [isActive] = true: warm breathing glow, swaying organic multi-layer
///   flame, and rising golden ember sparks.
/// - [isActive] = false (0-day streak): charred gray logs, ash mound, dim
///   extinguished flame silhouette, and soft rising smoke wisps.
class AnimatedStreakFlame extends StatefulWidget {
  final bool isActive;
  final double size;
  final bool? animate;

  const AnimatedStreakFlame({
    super.key,
    required this.isActive,
    this.size = 68,
    this.animate,
  });

  @override
  State<AnimatedStreakFlame> createState() => _AnimatedStreakFlameState();
}

class _AnimatedStreakFlameState extends State<AnimatedStreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedStreakFlame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate ||
        oldWidget.isActive != widget.isActive) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final shouldAnimate =
        widget.animate ??
        (!AppMotion.isTestEnvironment && !AppMotion.isReducedMotion(context));
    if (shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0.25;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _AnimatedStreakFlamePainter(
                isActive: widget.isActive,
                phase: _controller.value * math.pi * 2,
                progress: _controller.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedStreakFlamePainter extends CustomPainter {
  final bool isActive;
  final double phase;
  final double progress;

  const _AnimatedStreakFlamePainter({
    required this.isActive,
    required this.phase,
    required this.progress,
  });

  static const double _base = 100.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _base;
    canvas.save();
    canvas.translate(
      (size.width - _base * scale) / 2,
      (size.height - _base * scale) / 2,
    );
    canvas.scale(scale);

    if (isActive) {
      _paintActiveFlame(canvas);
    } else {
      _paintExtinguishedFlame(canvas);
    }

    canvas.restore();
  }

  void _paintActiveFlame(Canvas canvas) {
    final swayA = math.sin(phase) * 2.2;
    final swayB = math.sin(phase * 2 + 0.9) * 1.4;
    final pulse = 0.5 + 0.5 * math.sin(phase * 2);
    final flameStretch = 1.0 + 0.04 * math.sin(phase * 2 + 0.4);

    // Warm breathing radial glow halo behind campfire.
    final haloRadius = 36 + pulse * 6;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.streakOrange.withValues(alpha: 0.28 + pulse * 0.12),
          AppColors.streakFlameLight.withValues(alpha: 0.12),
          AppColors.streakOrange.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: const Offset(50, 56), radius: haloRadius));
    canvas.drawCircle(const Offset(50, 56), haloRadius, haloPaint);

    // Crossed warm wooden campfire logs with glowing ember rim.
    _drawLog(
      canvas,
      center: const Offset(50, 81),
      angle: 0.24,
      color: const Color(0xFF8B3A0E),
      highlightColor: const Color(0xFFC2410C),
    );
    _drawLog(
      canvas,
      center: const Offset(50, 81),
      angle: -0.24,
      color: const Color(0xFFA64B17),
      highlightColor: const Color(0xFFEA580C),
    );

    // Soft ember bed where logs cross.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 77), width: 28, height: 7),
      Paint()
        ..color = AppColors.streakOrange.withValues(alpha: 0.45 + pulse * 0.2),
    );

    // Outer crimson-orange dancing flame.
    final outerPath = _buildFlamePath(
      cx: 50,
      bottomY: 79,
      halfWidth: 23,
      height: 58 * flameStretch,
      tipDx: swayA + swayB,
      midSway: swayA * 0.6,
      leftNotchY: 0.54,
      rightNotchY: 0.42,
    );
    final outerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFEA580C), Color(0xFFF97316)],
      ).createShader(const Rect.fromLTWH(24, 16, 52, 66));
    canvas.drawPath(outerPath, outerPaint);

    // Mid tangerine-amber flame.
    final midPath = _buildFlamePath(
      cx: 50,
      bottomY: 78,
      halfWidth: 15.5,
      height: 41 * flameStretch,
      tipDx: -swayA * 0.5 + swayB * 1.1,
      midSway: -swayB * 0.6,
      leftNotchY: 0.5,
      rightNotchY: 0.5,
    );
    final midPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFFB923C), Color(0xFFFACC15)],
      ).createShader(const Rect.fromLTWH(34, 34, 32, 46));
    canvas.drawPath(midPath, midPaint);

    // Bright inner cream-white core.
    final corePath = _buildFlamePath(
      cx: 50,
      bottomY: 76,
      halfWidth: 8.5,
      height: 23 + pulse * 2.2,
      tipDx: swayB * 0.5,
      midSway: -swayA * 0.35,
      leftNotchY: 0.52,
      rightNotchY: 0.52,
    );
    final corePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFFEF9C3), Colors.white],
      ).createShader(const Rect.fromLTWH(40, 52, 20, 26));
    canvas.drawPath(corePath, corePaint);

    // Rising golden ember sparks.
    const sparkSeeds = [
      (baseX: 30.0, offset: 0.0, amp: 3.5, radius: 2.2),
      (baseX: 69.0, offset: 0.27, amp: -3.2, radius: 2.0),
      (baseX: 38.0, offset: 0.56, amp: 2.6, radius: 1.7),
      (baseX: 61.0, offset: 0.81, amp: -2.4, radius: 1.8),
    ];
    for (final s in sparkSeeds) {
      final t = (progress + s.offset) % 1.0;
      final alpha = math.sin(t * math.pi).clamp(0.0, 1.0);
      final x = s.baseX + math.sin(t * math.pi * 2) * s.amp;
      final y = 52 - t * 38;
      canvas.drawCircle(
        Offset(x, y),
        s.radius * (0.75 + 0.35 * (1 - t)),
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: alpha * 0.9),
      );
    }
  }

  void _paintExtinguishedFlame(Canvas canvas) {
    final sway = math.sin(phase) * 2.4;

    // Subtle cool gray aura behind extinguished campfire.
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFCBD5E1).withValues(alpha: 0.38),
          const Color(0xFFCBD5E1).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: const Offset(50, 66), radius: 34));
    canvas.drawCircle(const Offset(50, 66), 34, haloPaint);

    // Soft ash mound beneath logs.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 84), width: 46, height: 11),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 82), width: 32, height: 7),
      Paint()..color = const Color(0xFF94A3B8),
    );

    // Charred slate-gray crossed logs.
    _drawLog(
      canvas,
      center: const Offset(50, 79),
      angle: 0.24,
      color: const Color(0xFF475569),
      highlightColor: const Color(0xFF64748B),
    );
    _drawLog(
      canvas,
      center: const Offset(50, 79),
      angle: -0.24,
      color: const Color(0xFF64748B),
      highlightColor: const Color(0xFF94A3B8),
    );

    // Small dim muted-gray extinguished flame silhouette.
    final coldEmber = _buildFlamePath(
      cx: 50,
      bottomY: 75,
      halfWidth: 11.5,
      height: 24,
      tipDx: sway * 0.25,
      midSway: 0,
      leftNotchY: 0.55,
      rightNotchY: 0.55,
    );
    canvas.drawPath(
      coldEmber,
      Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: 0.85),
    );
    final innerCold = _buildFlamePath(
      cx: 50,
      bottomY: 74,
      halfWidth: 6.5,
      height: 14,
      tipDx: 0,
      midSway: 0,
      leftNotchY: 0.55,
      rightNotchY: 0.55,
    );
    canvas.drawPath(
      innerCold,
      Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.5),
    );

    // 3 curling translucent gray smoke wisps drifting upward.
    const smokeSeeds = [
      (baseX: 46.0, offset: 0.0, width: 1.8, height: 34.0),
      (baseX: 55.0, offset: 0.34, width: 1.5, height: 30.0),
      (baseX: 50.0, offset: 0.68, width: 2.0, height: 38.0),
    ];
    for (final s in smokeSeeds) {
      final t = (progress + s.offset) % 1.0;
      final alpha = math.sin(t * math.pi).clamp(0.0, 1.0);
      final startY = 64 - t * 28;
      final endY = startY - s.height * 0.55;
      final drift = math.sin(phase + s.offset * 6.28) * 3.5;

      final wisp = Path()
        ..moveTo(s.baseX, startY)
        ..cubicTo(
          s.baseX - 4 + drift * 0.5,
          (startY + endY) * 0.5 + 3,
          s.baseX + 5 + drift,
          (startY + endY) * 0.5 - 3,
          s.baseX + drift * 1.2,
          endY,
        );
      canvas.drawPath(
        wisp,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s.width
          ..color = const Color(0xFF94A3B8).withValues(alpha: alpha * 0.55),
      );
    }
  }

  void _drawLog(
    Canvas canvas, {
    required Offset center,
    required double angle,
    required Color color,
    required Color highlightColor,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 46, height: 8.5),
      const Radius.circular(4.25),
    );
    canvas.drawRRect(rect, Paint()..color = color);
    final topRim = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -3.5, 36, 2.2),
      const Radius.circular(1.1),
    );
    canvas.drawRRect(topRim, Paint()..color = highlightColor);
    canvas.restore();
  }

  Path _buildFlamePath({
    required double cx,
    required double bottomY,
    required double halfWidth,
    required double height,
    required double tipDx,
    required double midSway,
    required double leftNotchY,
    required double rightNotchY,
  }) {
    final topY = bottomY - height;
    return Path()
      ..moveTo(cx, bottomY)
      ..cubicTo(
        cx - halfWidth * 0.95,
        bottomY,
        cx - halfWidth * 1.05,
        bottomY - height * 0.34,
        cx - halfWidth * 0.65 + midSway * 0.5,
        bottomY - height * leftNotchY,
      )
      ..cubicTo(
        cx - halfWidth * 0.35 + midSway,
        bottomY - height * 0.78,
        cx + tipDx * 0.5,
        topY + height * 0.14,
        cx + tipDx,
        topY,
      )
      ..cubicTo(
        cx + halfWidth * 0.35 + tipDx * 0.5,
        topY + height * 0.18,
        cx + halfWidth * 0.7 + midSway,
        bottomY - height * rightNotchY,
        cx + halfWidth * 0.85,
        bottomY - height * 0.28,
      )
      ..cubicTo(
        cx + halfWidth,
        bottomY - height * 0.08,
        cx + halfWidth * 0.75,
        bottomY,
        cx,
        bottomY,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _AnimatedStreakFlamePainter oldDelegate) {
    return oldDelegate.isActive != isActive ||
        oldDelegate.phase != phase ||
        oldDelegate.progress != progress;
  }
}
