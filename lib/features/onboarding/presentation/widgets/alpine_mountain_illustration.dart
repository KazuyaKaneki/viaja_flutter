import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

/// Multi-layered vector alpine mountain illustration with a seamless snowbank base.
class AlpineMountainIllustration extends StatelessWidget {
  final double height;
  final Color? baseColor;

  const AlpineMountainIllustration({
    super.key,
    this.height = 220,
    this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final resolvedBase = baseColor ?? context.cardBg;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRect(
        child: CustomPaint(
          painter: _AlpineMountainPainter(
            baseColor: resolvedBase,
            isDark: isDark,
          ),
        ),
      ),
    );
  }
}

class _AlpineMountainPainter extends CustomPainter {
  final Color baseColor;
  final bool isDark;

  const _AlpineMountainPainter({
    required this.baseColor,
    required this.isDark,
  });

  static const double _designWidth = 390.0;
  static const double _designHeight = 220.0;

  Paint _verticalGradient(
    Path path,
    Color top,
    Color bottom, {
    double endStop = 1.0,
    double opacity = 1.0,
  }) {
    final bounds = path.getBounds();
    return Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          top.withValues(alpha: top.a * opacity),
          bottom.withValues(alpha: bottom.a * opacity),
        ],
        stops: [0.0, endStop],
      ).createShader(bounds);
  }

  Path _poly(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / _designWidth, size.height / _designHeight);

    final horizonMist = Path()
      ..moveTo(0, 112)
      ..quadraticBezierTo(98, 92, 195, 106)
      ..quadraticBezierTo(296, 120, 390, 96)
      ..lineTo(390, 220)
      ..lineTo(0, 220)
      ..close();
    canvas.drawPath(
      horizonMist,
      _verticalGradient(
        horizonMist,
        const Color(0x40FFFFFF),
        const Color(0x00FFFFFF),
        endStop: 0.72,
      ),
    );

    final farPeaks = _poly(const [
      Offset(-6, 176),
      Offset(52, 132),
      Offset(124, 88),
      Offset(198, 134),
      Offset(264, 82),
      Offset(336, 130),
      Offset(398, 168),
      Offset(398, 220),
      Offset(-6, 220),
    ]);
    canvas.drawPath(
      farPeaks,
      _verticalGradient(
        farPeaks,
        const Color(0xFF7CCDF8),
        const Color(0xFF2E8AD0),
        opacity: 0.45,
      ),
    );

    final farPeaksSnowLeft = _poly(const [
      Offset(124, 88),
      Offset(98, 114),
      Offset(112, 110),
      Offset(124, 120),
      Offset(138, 106),
      Offset(146, 112),
    ]);
    final farPeaksSnowRight = _poly(const [
      Offset(264, 82),
      Offset(238, 108),
      Offset(252, 104),
      Offset(264, 114),
      Offset(278, 100),
      Offset(288, 108),
    ]);
    final farSnowPaint = Paint()
      ..color = const Color(0xFFE8F7FF).withValues(alpha: 0.60);
    canvas.drawPath(farPeaksSnowLeft, farSnowPaint);
    canvas.drawPath(farPeaksSnowRight, farSnowPaint);

    final mainPeakLit = _poly(const [
      Offset(54, 198),
      Offset(128, 112),
      Offset(146, 118),
      Offset(198, 30),
      Offset(214, 82),
      Offset(194, 126),
      Offset(222, 172),
      Offset(212, 220),
      Offset(54, 220),
    ]);
    canvas.drawPath(
      mainPeakLit,
      _verticalGradient(
        mainPeakLit,
        const Color(0xFF2A5E9E),
        const Color(0xFF173866),
      ),
    );

    final mainPeakShade = _poly(const [
      Offset(198, 30),
      Offset(254, 96),
      Offset(348, 198),
      Offset(348, 220),
      Offset(212, 220),
      Offset(222, 172),
      Offset(194, 126),
      Offset(214, 82),
    ]);
    canvas.drawPath(
      mainPeakShade,
      _verticalGradient(
        mainPeakShade,
        const Color(0xFF16335C),
        const Color(0xFF0B1D38),
      ),
    );

    final mainSnowcapLit = _poly(const [
      Offset(198, 30),
      Offset(146, 118),
      Offset(164, 108),
      Offset(178, 122),
      Offset(194, 104),
      Offset(204, 114),
      Offset(214, 82),
    ]);
    canvas.drawPath(mainSnowcapLit, Paint()..color = AppColors.white);

    final mainSnowcapShade = _poly(const [
      Offset(198, 30),
      Offset(214, 82),
      Offset(226, 102),
      Offset(240, 90),
      Offset(258, 106),
      Offset(254, 96),
    ]);
    canvas.drawPath(
      mainSnowcapShade,
      Paint()..color = const Color(0xFFC4E7FC),
    );

    final leftPeakLit = _poly(const [
      Offset(-8, 178),
      Offset(64, 106),
      Offset(78, 144),
      Offset(68, 176),
      Offset(82, 220),
      Offset(-8, 220),
    ]);
    canvas.drawPath(
      leftPeakLit,
      _verticalGradient(
        leftPeakLit,
        const Color(0xFF245591),
        const Color(0xFF14325B),
      ),
    );

    final leftPeakShade = _poly(const [
      Offset(64, 106),
      Offset(154, 196),
      Offset(154, 220),
      Offset(82, 220),
      Offset(68, 176),
      Offset(78, 144),
    ]);
    canvas.drawPath(
      leftPeakShade,
      _verticalGradient(
        leftPeakShade,
        const Color(0xFF142F56),
        const Color(0xFF0C1E3A),
      ),
    );

    final leftSnowcapLit = _poly(const [
      Offset(64, 106),
      Offset(26, 144),
      Offset(42, 140),
      Offset(54, 152),
      Offset(66, 138),
      Offset(78, 144),
    ]);
    canvas.drawPath(leftSnowcapLit, Paint()..color = AppColors.white);

    final leftSnowcapShade = _poly(const [
      Offset(64, 106),
      Offset(78, 144),
      Offset(90, 152),
      Offset(102, 144),
      Offset(84, 126),
    ]);
    canvas.drawPath(
      leftSnowcapShade,
      Paint()..color = const Color(0xFFBFE3FA),
    );

    final rightPeakLit = _poly(const [
      Offset(234, 198),
      Offset(324, 100),
      Offset(336, 142),
      Offset(322, 178),
      Offset(336, 220),
      Offset(234, 220),
    ]);
    canvas.drawPath(
      rightPeakLit,
      _verticalGradient(
        rightPeakLit,
        const Color(0xFF22528D),
        const Color(0xFF133058),
      ),
    );

    final rightPeakShade = _poly(const [
      Offset(324, 100),
      Offset(398, 164),
      Offset(398, 220),
      Offset(336, 220),
      Offset(322, 178),
      Offset(336, 142),
    ]);
    canvas.drawPath(
      rightPeakShade,
      _verticalGradient(
        rightPeakShade,
        const Color(0xFF122B50),
        const Color(0xFF0A1A34),
      ),
    );

    final rightSnowcapLit = _poly(const [
      Offset(324, 100),
      Offset(284, 144),
      Offset(300, 138),
      Offset(312, 150),
      Offset(326, 136),
      Offset(336, 142),
    ]);
    canvas.drawPath(rightSnowcapLit, Paint()..color = AppColors.white);

    final rightSnowcapShade = _poly(const [
      Offset(324, 100),
      Offset(336, 142),
      Offset(348, 148),
      Offset(361, 132),
    ]);
    canvas.drawPath(
      rightSnowcapShade,
      Paint()..color = const Color(0xFFB9E0FA),
    );

    final pinePaint = Paint()..color = const Color(0xFF1B467A);
    const pines = [
      [Offset(14, 190), Offset(22, 162), Offset(30, 190)],
      [Offset(27, 192), Offset(36, 154), Offset(45, 192)],
      [Offset(42, 194), Offset(49, 170), Offset(56, 194)],
      [Offset(338, 194), Offset(346, 166), Offset(354, 194)],
      [Offset(351, 192), Offset(361, 156), Offset(371, 192)],
      [Offset(368, 190), Offset(376, 168), Offset(384, 190)],
    ];
    for (final pine in pines) {
      canvas.drawPath(_poly(pine), pinePaint);
    }

    final snowDriftBack = Path()
      ..moveTo(0, 184)
      ..cubicTo(78, 168, 156, 198, 242, 188)
      ..cubicTo(304, 180, 352, 174, 390, 182)
      ..lineTo(390, 222)
      ..lineTo(0, 222)
      ..close();
    canvas.drawPath(
      snowDriftBack,
      Paint()
        ..color = isDark
            ? (Color.lerp(baseColor, const Color(0xFF38BDF8), 0.16) ??
                  const Color(0xFF1B2E48))
            : const Color(0xFFE3F3FE),
    );

    final snowDriftSeam = Path()
      ..moveTo(0, 196)
      ..cubicTo(88, 180, 166, 208, 264, 194)
      ..cubicTo(318, 186, 360, 188, 390, 194)
      ..lineTo(390, 222)
      ..lineTo(0, 222)
      ..close();
    canvas.drawPath(snowDriftSeam, Paint()..color = baseColor);

    const fgSnow = [
      [86.0, 154.0, 2.0, 0.85],
      [143.5, 137.5, 1.5, 0.75],
      [250.5, 130.5, 2.5, 0.90],
      [293.75, 159.75, 1.75, 0.80],
      [187.5, 157.5, 1.5, 0.75],
      [358.0, 140.0, 2.0, 0.85],
      [47.5, 133.5, 1.5, 0.75],
    ];
    final fgPaint = Paint();
    for (final dot in fgSnow) {
      fgPaint.color = AppColors.white.withValues(alpha: dot[3]);
      canvas.drawCircle(Offset(dot[0], dot[1]), dot[2], fgPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_AlpineMountainPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor || oldDelegate.isDark != isDark;
}
