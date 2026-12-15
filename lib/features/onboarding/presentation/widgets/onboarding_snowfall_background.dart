import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

/// Grain-free alpine blue gradient canvas accented with falling white snow.
class OnboardingSnowfallBackground extends StatelessWidget {
  final Widget? child;
  final bool calmTextZone;
  final bool showLowerFlake;

  const OnboardingSnowfallBackground({
    super.key,
    this.child,
    this.calmTextZone = false,
    this.showLowerFlake = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SnowfallSkyPainter(
                calmTextZone: calmTextZone,
                showLowerFlake: showLowerFlake,
              ),
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}

class _SnowSpec {
  final double nx;
  final double ny;
  final double radius;
  final double alpha;

  const _SnowSpec(this.nx, this.ny, this.radius, this.alpha);
}

class _CrystalSpec {
  final double nx;
  final double ny;
  final double radius;
  final double rotation;
  final double alpha;

  const _CrystalSpec(
    this.nx,
    this.ny,
    this.radius,
    this.rotation,
    this.alpha,
  );
}

class _SnowfallSkyPainter extends CustomPainter {
  final bool calmTextZone;
  final bool showLowerFlake;

  const _SnowfallSkyPainter({
    required this.calmTextZone,
    required this.showLowerFlake,
  });

  static const List<_SnowSpec> _bokehOrbs = [
    _SnowSpec(0.18, 0.16, 12.0, 0.16),
    _SnowSpec(0.67, 0.24, 15.0, 0.19),
    _SnowSpec(0.32, 0.34, 10.5, 0.15),
    _SnowSpec(0.84, 0.38, 16.5, 0.18),
    _SnowSpec(0.14, 0.62, 13.0, 0.17),
    _SnowSpec(0.54, 0.56, 17.5, 0.14),
    _SnowSpec(0.76, 0.64, 11.0, 0.16),
    _SnowSpec(0.39, 0.72, 14.5, 0.15),
    _SnowSpec(0.22, 0.84, 16.0, 0.21),
    _SnowSpec(0.61, 0.87, 13.5, 0.22),
    _SnowSpec(0.91, 0.77, 9.5, 0.18),
    _SnowSpec(0.47, 0.11, 11.5, 0.16),
  ];

  static const List<_SnowSpec> _midFlakes = [
    _SnowSpec(0.08, 0.08, 2.2, 0.72),
    _SnowSpec(0.26, 0.11, 2.8, 0.82),
    _SnowSpec(0.41, 0.06, 1.9, 0.65),
    _SnowSpec(0.62, 0.14, 2.6, 0.78),
    _SnowSpec(0.77, 0.09, 2.1, 0.68),
    _SnowSpec(0.93, 0.15, 3.0, 0.80),
    _SnowSpec(0.21, 0.23, 2.5, 0.76),
    _SnowSpec(0.35, 0.28, 1.8, 0.62),
    _SnowSpec(0.74, 0.29, 2.9, 0.84),
    _SnowSpec(0.92, 0.31, 2.0, 0.66),
    _SnowSpec(0.11, 0.37, 2.7, 0.79),
    _SnowSpec(0.58, 0.39, 2.3, 0.70),
    _SnowSpec(0.81, 0.45, 2.6, 0.75),
    _SnowSpec(0.27, 0.48, 2.0, 0.64),
    _SnowSpec(0.48, 0.53, 2.4, 0.69),
    _SnowSpec(0.69, 0.59, 1.9, 0.60),
    _SnowSpec(0.16, 0.66, 2.7, 0.74),
    _SnowSpec(0.34, 0.75, 2.2, 0.66),
    _SnowSpec(0.79, 0.69, 2.8, 0.79),
    _SnowSpec(0.53, 0.79, 2.1, 0.68),
    _SnowSpec(0.12, 0.83, 2.9, 0.81),
    _SnowSpec(0.42, 0.88, 2.5, 0.75),
    _SnowSpec(0.65, 0.92, 3.1, 0.85),
    _SnowSpec(0.29, 0.94, 2.0, 0.64),
    _SnowSpec(0.94, 0.89, 2.4, 0.72),
    _SnowSpec(0.05, 0.24, 1.7, 0.58),
  ];

  static const List<_SnowSpec> _fineFlurries = [
    _SnowSpec(0.04, 0.14, 1.2, 0.64),
    _SnowSpec(0.19, 0.05, 1.0, 0.56),
    _SnowSpec(0.33, 0.17, 1.4, 0.72),
    _SnowSpec(0.51, 0.19, 1.1, 0.60),
    _SnowSpec(0.68, 0.07, 1.5, 0.74),
    _SnowSpec(0.82, 0.13, 1.0, 0.58),
    _SnowSpec(0.95, 0.24, 1.3, 0.66),
    _SnowSpec(0.14, 0.29, 1.6, 0.76),
    _SnowSpec(0.44, 0.24, 1.1, 0.59),
    _SnowSpec(0.64, 0.34, 1.4, 0.68),
    _SnowSpec(0.88, 0.36, 1.2, 0.62),
    _SnowSpec(0.06, 0.43, 1.5, 0.71),
    _SnowSpec(0.23, 0.41, 0.9, 0.55),
    _SnowSpec(0.55, 0.46, 1.3, 0.64),
    _SnowSpec(0.73, 0.51, 1.6, 0.75),
    _SnowSpec(0.94, 0.50, 1.1, 0.60),
    _SnowSpec(0.18, 0.57, 1.4, 0.66),
    _SnowSpec(0.40, 0.62, 1.0, 0.57),
    _SnowSpec(0.61, 0.67, 1.5, 0.72),
    _SnowSpec(0.85, 0.62, 1.2, 0.63),
    _SnowSpec(0.08, 0.71, 1.3, 0.68),
    _SnowSpec(0.26, 0.79, 1.7, 0.78),
    _SnowSpec(0.49, 0.72, 1.1, 0.59),
    _SnowSpec(0.71, 0.77, 1.4, 0.70),
    _SnowSpec(0.91, 0.72, 1.0, 0.58),
    _SnowSpec(0.17, 0.91, 1.5, 0.76),
    _SnowSpec(0.36, 0.83, 1.2, 0.65),
    _SnowSpec(0.57, 0.95, 1.6, 0.80),
    _SnowSpec(0.76, 0.93, 1.3, 0.69),
    _SnowSpec(0.89, 0.96, 1.1, 0.61),
  ];

  static const List<_CrystalSpec> _crystals = [
    _CrystalSpec(0.13, 0.12, 14.0, 0.25, 0.42),
    _CrystalSpec(0.86, 0.19, 17.0, 0.65, 0.46),
    _CrystalSpec(0.09, 0.49, 12.0, 0.10, 0.38),
    _CrystalSpec(0.90, 0.56, 14.0, 0.42, 0.42),
    _CrystalSpec(0.83, 0.85, 15.0, 0.85, 0.40),
  ];

  double _smoothstep(double edge0, double edge1, double x) {
    final t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
  }

  double _textCalmFactor(double ny) {
    if (!calmTextZone) return 1.0;
    final enter = _smoothstep(0.44, 0.52, ny);
    final exit = 1.0 - _smoothstep(0.74, 0.82, ny);
    return 1.0 - 0.55 * enter * exit;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;

    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.onboardingSkyTop,
          AppColors.onboardingSkyMid,
          AppColors.onboardingSkyBottom,
        ],
        stops: [0.0, 0.50, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    final glowPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.52),
        radius: 0.75,
        colors: [Color(0x2270CEFF), Color(0x0070CEFF)],
      ).createShader(rect);
    canvas.drawRect(rect, glowPaint);

    for (final orb in _bokehOrbs) {
      final calm = _textCalmFactor(orb.ny);
      final center = Offset(orb.nx * size.width, orb.ny * size.height);
      final orbRect = Rect.fromCircle(center: center, radius: orb.radius);
      final orbPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.white.withValues(alpha: orb.alpha * calm),
            AppColors.white.withValues(alpha: 0.0),
          ],
        ).createShader(orbRect);
      canvas.drawCircle(center, orb.radius, orbPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    final streakPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final flake in _midFlakes) {
      final calm = _textCalmFactor(flake.ny);
      final alpha = flake.alpha * calm;
      final center = Offset(flake.nx * size.width, flake.ny * size.height);

      streakPaint
        ..color = AppColors.white.withValues(alpha: alpha * 0.22)
        ..strokeWidth = flake.radius * 0.85;
      canvas.drawLine(
        center,
        Offset(center.dx + 2.2, center.dy - 10.5),
        streakPaint,
      );

      dotPaint.color = AppColors.white.withValues(alpha: alpha);
      canvas.drawCircle(center, flake.radius, dotPaint);
    }

    for (final flurry in _fineFlurries) {
      final calm = _textCalmFactor(flurry.ny);
      final center = Offset(flurry.nx * size.width, flurry.ny * size.height);
      dotPaint.color = AppColors.white.withValues(
        alpha: flurry.alpha * (0.65 + 0.35 * calm),
      );
      canvas.drawCircle(center, flurry.radius, dotPaint);
    }

    final crystalCount = showLowerFlake ? _crystals.length : _crystals.length - 1;
    for (var i = 0; i < crystalCount; i++) {
      final crystal = _crystals[i];
      _drawCrystalFlake(
        canvas,
        Offset(crystal.nx * size.width, crystal.ny * size.height),
        crystal.radius,
        crystal.rotation,
        crystal.alpha,
      );
    }
  }

  void _drawCrystalFlake(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
    double alpha,
  ) {
    final strokePaint = Paint()
      ..color = AppColors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 6; i++) {
      final spokeAngle = rotation + i * (math.pi / 3.0);
      final dir = Offset(math.cos(spokeAngle), math.sin(spokeAngle));
      canvas.drawLine(center, center + dir * radius, strokePaint);

      _drawBranchPair(
        canvas,
        center + dir * (radius * 0.42),
        spokeAngle,
        radius * 0.34,
        strokePaint,
      );
      _drawBranchPair(
        canvas,
        center + dir * (radius * 0.66),
        spokeAngle,
        radius * 0.24,
        strokePaint,
      );
    }

    canvas.drawCircle(
      center,
      1.6,
      Paint()..color = AppColors.white.withValues(alpha: alpha),
    );
  }

  void _drawBranchPair(
    Canvas canvas,
    Offset origin,
    double spokeAngle,
    double length,
    Paint paint,
  ) {
    const branchAngle = 40.0 * math.pi / 180.0;
    for (final sign in const [-1.0, 1.0]) {
      final angle = spokeAngle + sign * branchAngle;
      final tip = origin + Offset(math.cos(angle), math.sin(angle)) * length;
      canvas.drawLine(origin, tip, paint);
    }
  }

  @override
  bool shouldRepaint(_SnowfallSkyPainter oldDelegate) {
    return oldDelegate.calmTextZone != calmTextZone ||
        oldDelegate.showLowerFlake != showLowerFlake;
  }
}
