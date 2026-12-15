import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';

/// Ambient atmospheric backdrop drawn on the Home weather card, reacting to
/// [condition], [phase], and [windKmh]. Kept visually anchored toward the
/// right/upper sky so left-aligned temperature and advice stay legible.
class AnimatedWeatherScene extends StatefulWidget {
  final WeatherCondition condition;
  final DayPhase phase;
  final Color glow;
  final double windKmh;
  final bool? animate;

  const AnimatedWeatherScene({
    super.key,
    required this.condition,
    required this.phase,
    required this.glow,
    this.windKmh = 8,
    this.animate,
  });

  @override
  State<AnimatedWeatherScene> createState() => _AnimatedWeatherSceneState();
}

class _AnimatedWeatherSceneState extends State<AnimatedWeatherScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate =>
      widget.animate ??
      (!AppMotion.isTestEnvironment && !AppMotion.isReducedMotion(context));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedWeatherScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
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
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _WeatherScenePainter(
                progress: _controller.value,
                condition: widget.condition,
                phase: widget.phase,
                glow: widget.glow,
                windKmh: widget.windKmh,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _WeatherScenePainter extends CustomPainter {
  final double progress;
  final WeatherCondition condition;
  final DayPhase phase;
  final Color glow;
  final double windKmh;

  const _WeatherScenePainter({
    required this.progress,
    required this.condition,
    required this.phase,
    required this.glow,
    required this.windKmh,
  });

  static const double _tau = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress;
    final isNight = phase == DayPhase.night;
    final sunCenter = Offset(size.width - 43, 41);

    switch (condition) {
      case WeatherCondition.clear:
        if (isNight) {
          _paintNightSky(canvas, size, sunCenter, t, withShootingStar: true);
        } else {
          _paintSunnySky(canvas, size, sunCenter, t);
        }
      case WeatherCondition.cloudy:
        if (isNight) {
          _paintNightSky(canvas, size, sunCenter, t, withShootingStar: false);
        } else {
          _paintSunPeek(canvas, sunCenter, t);
        }
        _paintCloudLayers(canvas, size, t, opacityScale: 1.0);
      case WeatherCondition.rain:
        _paintCloudLayers(canvas, size, t, opacityScale: 0.85, darker: true);
        _paintRain(canvas, size, t, heavy: false);
        _paintSplashes(canvas, size, t);
      case WeatherCondition.thunderstorm:
        final flash = _lightningIntensity(t);
        if (flash > 0.01) {
          _paintLightningGlow(canvas, size, sunCenter, flash);
        }
        _paintCloudLayers(canvas, size, t, opacityScale: 0.95, darker: true);
        if (flash > 0.01) {
          _paintLightningBolt(canvas, size, flash, t > 0.5);
        }
        _paintRain(canvas, size, t, heavy: true);
        _paintSplashes(canvas, size, t);
      case WeatherCondition.fog:
        _paintFogRibbons(canvas, size, t);
    }
  }

  void _paintSunnySky(Canvas canvas, Size size, Offset center, double t) {
    final breathe = 0.5 + 0.5 * math.sin(t * _tau * 2);
    final haloRadius = 68.0 + breathe * 14.0;

    // Warm horizon glow on morning/afternoon.
    if (phase == DayPhase.morning || phase == DayPhase.afternoon) {
      final shimmer = 0.08 + 0.05 * math.sin(t * _tau * 2 + 1.0);
      final horizonRect = Rect.fromLTWH(
        size.width * 0.35,
        size.height * 0.45,
        size.width * 0.75,
        size.height * 0.65,
      );
      canvas.drawOval(
        horizonRect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              glow.withValues(alpha: shimmer),
              glow.withValues(alpha: 0.0),
            ],
          ).createShader(horizonRect),
      );
    }

    // Concentric breathing halo.
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..color = glow.withValues(alpha: 0.14 + breathe * 0.08),
    );
    canvas.drawCircle(
      center,
      haloRadius * 0.72,
      Paint()
        ..color = AppColors.cardWhite.withValues(alpha: 0.12 + breathe * 0.06),
    );

    // Slowly rotating sunbeams.
    const rayCount = 12;
    const beamOuter = 94.0;
    final beamPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.cardWhite.withValues(alpha: 0.28),
          glow.withValues(alpha: 0.12),
          glow.withValues(alpha: 0.0),
        ],
        stops: const [0.25, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: beamOuter))
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < rayCount; i++) {
      final angle = (i / rayCount) * _tau + t * _tau;
      final inner = 34.0;
      final outer = (i.isEven ? 88.0 : 72.0) + breathe * 6.0;
      beamPaint.strokeWidth = i.isEven ? 2.4 : 1.5;
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * inner,
          center.dy + math.sin(angle) * inner,
        ),
        Offset(
          center.dx + math.cos(angle) * outer,
          center.dy + math.sin(angle) * outer,
        ),
        beamPaint,
      );
    }

    // Soft floating sun-dust motes.
    const motes = [
      (0.56, 0.18, 2.2, 0.0),
      (0.65, 0.48, 2.8, 0.22),
      (0.73, 0.28, 1.8, 0.45),
      (0.81, 0.66, 2.4, 0.61),
      (0.60, 0.76, 2.0, 0.78),
      (0.90, 0.54, 2.2, 0.33),
      (0.49, 0.38, 1.7, 0.87),
    ];
    for (final mote in motes) {
      final local = (t + mote.$4) % 1.0;
      final x =
          size.width * mote.$1 + math.sin(local * _tau * 2) * 8.0;
      final y = size.height * ((mote.$2 - local * 0.28 + 1.0) % 1.0);
      final fade = math.sin(local * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        mote.$3,
        Paint()
          ..color = AppColors.cardWhite.withValues(alpha: 0.35 * fade),
      );
    }
  }

  void _paintSunPeek(Canvas canvas, Offset center, double t) {
    final breathe = 0.5 + 0.5 * math.sin(t * _tau * 2);
    canvas.drawCircle(
      center,
      54 + breathe * 8,
      Paint()..color = glow.withValues(alpha: 0.12 + breathe * 0.06),
    );
  }

  void _paintNightSky(
    Canvas canvas,
    Size size,
    Offset moonCenter,
    double t, {
    required bool withShootingStar,
  }) {
    final pulse = 0.5 + 0.5 * math.sin(t * _tau * 2);
    canvas.drawCircle(
      moonCenter,
      58 + pulse * 10,
      Paint()..color = glow.withValues(alpha: 0.16 + pulse * 0.08),
    );

    const stars = [
      (0.42, 0.14, 1.8, 0.0, true),
      (0.50, 0.32, 1.4, 0.15, false),
      (0.58, 0.11, 2.2, 0.32, true),
      (0.67, 0.26, 1.5, 0.48, false),
      (0.74, 0.10, 1.6, 0.64, false),
      (0.46, 0.55, 1.3, 0.78, false),
      (0.62, 0.48, 2.0, 0.22, true),
      (0.71, 0.64, 1.4, 0.55, false),
      (0.84, 0.44, 1.7, 0.88, false),
      (0.91, 0.62, 1.5, 0.40, false),
      (0.54, 0.74, 1.6, 0.69, false),
      (0.80, 0.78, 1.9, 0.10, false),
      (0.36, 0.25, 1.2, 0.92, false),
      (0.66, 0.82, 1.3, 0.37, false),
    ];

    for (final star in stars) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin((t * 3 + star.$4) * _tau));
      final pos = Offset(size.width * star.$1, size.height * star.$2);
      final r = star.$3 * (0.85 + 0.25 * twinkle);
      final paint = Paint()
        ..color = AppColors.cardWhite.withValues(alpha: 0.9 * twinkle);
      canvas.drawCircle(pos, r, paint);
      if (star.$5) {
        final arm = r * 2.4;
        final sparklePaint = Paint()
          ..color = AppColors.cardWhite.withValues(alpha: 0.55 * twinkle)
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          pos - Offset(arm, 0),
          pos + Offset(arm, 0),
          sparklePaint,
        );
        canvas.drawLine(
          pos - Offset(0, arm),
          pos + Offset(0, arm),
          sparklePaint,
        );
      }
    }

    if (withShootingStar && t >= 0.18 && t <= 0.32) {
      final local = (t - 0.18) / 0.14;
      final head = Offset(
        size.width * (0.48 + local * 0.34),
        size.height * (0.12 + local * 0.24),
      );
      final tail = head - const Offset(36, 16);
      final alpha = math.sin(local * math.pi).clamp(0.0, 1.0);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..shader = LinearGradient(
            colors: [
              AppColors.cardWhite.withValues(alpha: 0.0),
              AppColors.cardWhite.withValues(alpha: 0.85 * alpha),
            ],
          ).createShader(Rect.fromPoints(tail, head))
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintCloudLayers(
    Canvas canvas,
    Size size,
    double t, {
    required double opacityScale,
    bool darker = false,
  }) {
    final windFactor = (0.7 + (windKmh / 24.0)).clamp(0.7, 1.8);
    const clouds = [
      (0.32, 0.34, 72.0, 26.0, 1.0, 0.14),
      (0.68, 0.52, 92.0, 32.0, 1.4, 0.17),
      (0.48, 0.72, 80.0, 28.0, 2.0, 0.12),
    ];

    for (final c in clouds) {
      final span = size.width * 0.75 + c.$3;
      final drift = ((t * windFactor * c.$5 + c.$1) % 1.0) * span;
      final left = size.width * 0.30 + drift - c.$3;
      final top = size.height * c.$2 + math.sin((t + c.$1) * _tau) * 2.5;
      final color = (darker ? const Color(0xFFDCE6F2) : AppColors.cardWhite)
          .withValues(alpha: c.$6 * opacityScale);
      _drawPuffyCloud(canvas, Offset(left, top), c.$3, c.$4, color);
    }
  }

  void _drawPuffyCloud(
    Canvas canvas,
    Offset origin,
    double w,
    double h,
    Color color,
  ) {
    final paint = Paint()..color = color;
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy + h * 0.35, w, h * 0.65),
      Radius.circular(h * 0.35),
    );
    canvas.drawRRect(baseRect, paint);
    canvas.drawCircle(
      Offset(origin.dx + w * 0.30, origin.dy + h * 0.42),
      h * 0.38,
      paint,
    );
    canvas.drawCircle(
      Offset(origin.dx + w * 0.56, origin.dy + h * 0.30),
      h * 0.48,
      paint,
    );
    canvas.drawCircle(
      Offset(origin.dx + w * 0.78, origin.dy + h * 0.46),
      h * 0.32,
      paint,
    );
  }

  void _paintRain(
    Canvas canvas,
    Size size,
    double t, {
    required bool heavy,
  }) {
    final tilt = (0.24 + (windKmh / 90.0)).clamp(0.24, 0.46);
    final dropCount = heavy ? 28 : 22;
    final speedCycles = heavy ? 11.0 : 8.0;

    for (var i = 0; i < dropCount; i++) {
      final isForeground = i.isEven;
      final laneX = 0.38 + ((i * 37) % 62) / 100.0;
      final phaseOffset = ((i * 19) % 100) / 100.0;
      final fall = (t * speedCycles * (isForeground ? 1.25 : 0.9) + phaseOffset) % 1.0;

      final startY = -18.0 + fall * (size.height + 36.0);
      final startX = size.width * laneX - fall * size.height * tilt * 0.45;
      final length = isForeground ? (heavy ? 18.0 : 14.0) : 10.0;
      final dx = -length * math.sin(tilt);
      final dy = length * math.cos(tilt);

      final paint = Paint()
        ..color = AppColors.cardWhite.withValues(
          alpha: isForeground ? (heavy ? 0.52 : 0.42) : 0.24,
        )
        ..strokeWidth = isForeground ? 1.8 : 1.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX + dx, startY + dy),
        paint,
      );
    }
  }

  void _paintSplashes(Canvas canvas, Size size, double t) {
    const spots = [
      (0.48, 0.90, 0.0),
      (0.64, 0.87, 0.25),
      (0.77, 0.92, 0.52),
      (0.89, 0.86, 0.76),
    ];
    for (final s in spots) {
      final local = (t * 4.0 + s.$3) % 1.0;
      final radiusX = 3.0 + local * 10.0;
      final radiusY = 1.2 + local * 3.2;
      final alpha = (1.0 - local) * 0.35;
      final center = Offset(size.width * s.$1, size.height * s.$2);
      canvas.drawOval(
        Rect.fromCenter(center: center, width: radiusX * 2, height: radiusY * 2),
        Paint()
          ..color = AppColors.cardWhite.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  double _lightningIntensity(double t) {
    if (t >= 0.16 && t <= 0.22) {
      return math.pow(1.0 - (t - 0.16) / 0.06, 2).toDouble();
    }
    if (t >= 0.24 && t <= 0.28) {
      return 0.7 * math.pow(1.0 - (t - 0.24) / 0.04, 2).toDouble();
    }
    if (t >= 0.70 && t <= 0.74) {
      return 0.85 * math.pow(1.0 - (t - 0.70) / 0.04, 2).toDouble();
    }
    return 0.0;
  }

  void _paintLightningGlow(
    Canvas canvas,
    Size size,
    Offset center,
    double flash,
  ) {
    final rect = Rect.fromCircle(center: center, radius: 130);
    canvas.drawCircle(
      center,
      130,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE0F2FE).withValues(alpha: 0.45 * flash),
            const Color(0xFF93C5FD).withValues(alpha: 0.15 * flash),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  void _paintLightningBolt(
    Canvas canvas,
    Size size,
    double flash,
    bool alternate,
  ) {
    final baseX = size.width * (alternate ? 0.68 : 0.78);
    final bolt = Path()
      ..moveTo(baseX, size.height * 0.22)
      ..lineTo(baseX - 10, size.height * 0.44)
      ..lineTo(baseX + 2, size.height * 0.46)
      ..lineTo(baseX - 13, size.height * 0.72);

    canvas.drawPath(
      bolt,
      Paint()
        ..color = const Color(0xFFBAE6FD).withValues(alpha: 0.5 * flash)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      bolt,
      Paint()
        ..color = AppColors.cardWhite.withValues(alpha: 0.95 * flash)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintFogRibbons(Canvas canvas, Size size, double t) {
    final windFactor = (0.7 + (windKmh / 24.0)).clamp(0.7, 1.6);
    const ribbons = [
      (0.24, 18.0, 0.22, 0.0, 1.0),
      (0.44, 24.0, 0.28, 0.35, 1.4),
      (0.65, 20.0, 0.24, 0.65, 0.9),
      (0.84, 26.0, 0.20, 0.20, 1.2),
    ];

    for (final r in ribbons) {
      final bandWidth = size.width * 0.72;
      final shift = ((t * windFactor * r.$5 + r.$4) % 1.0) * (size.width + bandWidth) - bandWidth;
      final y = size.height * r.$1 + math.sin((t * 2 + r.$4) * _tau) * 3.5;
      final rect = Rect.fromLTWH(shift, y, bandWidth, r.$2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(r.$2 / 2)),
        Paint()
          ..shader = LinearGradient(
            colors: [
              AppColors.cardWhite.withValues(alpha: 0.0),
              AppColors.cardWhite.withValues(alpha: r.$3),
              AppColors.cardWhite.withValues(alpha: r.$3 * 0.8),
              AppColors.cardWhite.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.25, 0.75, 1.0],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherScenePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.condition != condition ||
        oldDelegate.phase != phase ||
        oldDelegate.glow != glow ||
        oldDelegate.windKmh != windKmh;
  }
}

/// Circular weather icon badge with condition-matched micro-motion and soft
/// glowing halo.
class AnimatedWeatherBadge extends StatefulWidget {
  final IconData icon;
  final WeatherCondition condition;
  final DayPhase phase;
  final Color backgroundColor;
  final Color glow;
  final double size;
  final double iconSize;
  final bool? animate;
  final Color iconColor;

  const AnimatedWeatherBadge({
    super.key,
    required this.icon,
    required this.condition,
    required this.phase,
    required this.backgroundColor,
    required this.glow,
    this.size = 58,
    this.iconSize = 32,
    this.animate,
    this.iconColor = AppColors.cardWhite,
  });

  @override
  State<AnimatedWeatherBadge> createState() => _AnimatedWeatherBadgeState();
}

class _AnimatedWeatherBadgeState extends State<AnimatedWeatherBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate =>
      widget.animate ??
      (!AppMotion.isTestEnvironment && !AppMotion.isReducedMotion(context));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedWeatherBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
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
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          const tau = math.pi * 2;
          final pulse = 0.5 + 0.5 * math.sin(t * tau);

          double dx = 0;
          double dy = 0;
          double angle = 0;
          var haloScale = 0.96 + pulse * 0.09;

          switch (widget.condition) {
            case WeatherCondition.clear:
              if (widget.phase == DayPhase.night) {
                angle = math.sin(t * tau) * 0.07;
              } else if (widget.phase == DayPhase.noon) {
                angle = t * tau;
              } else {
                dy = math.sin(t * tau) * 2.5;
              }
            case WeatherCondition.cloudy:
            case WeatherCondition.fog:
              dx = math.sin(t * tau) * 3.0;
            case WeatherCondition.rain:
              dy = math.sin(t * tau * 2) * 2.0;
            case WeatherCondition.thunderstorm:
              final rumble = (t >= 0.16 && t <= 0.28)
                  ? math.sin(t * tau * 18) * 1.8
                  : 0.0;
              dx = rumble;
              dy = math.sin(t * tau) * 1.5;
              if (t >= 0.16 && t <= 0.28) {
                haloScale = 1.12;
              }
          }

          return Transform.scale(
            scale: haloScale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.backgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: widget.glow.withValues(alpha: 0.4 + pulse * 0.2),
                    blurRadius: 20 + pulse * 8,
                  ),
                ],
              ),
              child: Transform.translate(
                offset: Offset(dx, dy),
                child: Transform.rotate(
                  angle: angle,
                  child: child,
                ),
              ),
            ),
          );
        },
        child: Icon(
          widget.icon,
          size: widget.iconSize,
          color: widget.iconColor,
        ),
      ),
    );
  }
}

/// Subtle diagonal light sweep shown while weather data is loading.
class AnimatedWeatherShimmer extends StatefulWidget {
  final bool? animate;

  const AnimatedWeatherShimmer({super.key, this.animate});

  @override
  State<AnimatedWeatherShimmer> createState() => _AnimatedWeatherShimmerState();
}

class _AnimatedWeatherShimmerState extends State<AnimatedWeatherShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate =>
      widget.animate ??
      (!AppMotion.isTestEnvironment && !AppMotion.isReducedMotion(context));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant AnimatedWeatherShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _sync();
    }
  }

  void _sync() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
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
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final beginX = -1.5 + t * 3.0;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(beginX - 0.5, -0.4),
                  end: Alignment(beginX + 0.5, 0.4),
                  colors: [
                    AppColors.cardWhite.withValues(alpha: 0.0),
                    AppColors.cardWhite.withValues(alpha: 0.14),
                    AppColors.cardWhite.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}
