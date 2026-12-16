import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

/// Five stars for a 0-5 rating: bright for the earned part, dim for the
/// rest. A partial star is filled by its fraction, so 4.3 shows four bright
/// stars and a fifth one 30% bright.
class RatingStars extends StatelessWidget {
  static const int starCount = 5;

  final double rating;
  final double size;
  final Color color;
  final Color? emptyColor;
  final MainAxisAlignment alignment;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.color = AppColors.rewardAmber,
    this.emptyColor,
    this.alignment = MainAxisAlignment.start,
  });

  /// How much of star [index] (0-based) is bright, from 0 to 1.
  static double fillOf(double rating, int index) =>
      (rating - index).clamp(0.0, 1.0).toDouble();

  @override
  Widget build(BuildContext context) {
    final effectiveEmptyColor = emptyColor ?? context.borderLight;
    return Semantics(
      label: 'Rating ${rating.toStringAsFixed(1)} dari $starCount',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: alignment,
          children: [
            for (var index = 0; index < starCount; index++)
              _star(fillOf(rating, index), effectiveEmptyColor),
          ],
        ),
      ),
    );
  }

  Widget _star(double fill, Color effectiveEmptyColor) {
    final empty = Icon(
      Icons.star_rounded,
      size: size,
      color: effectiveEmptyColor,
    );
    if (fill <= 0) return empty;
    final bright = Icon(Icons.star_rounded, size: size, color: color);
    if (fill >= 1) return bright;
    return Stack(
      children: [
        empty,
        ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: fill,
            child: bright,
          ),
        ),
      ],
    );
  }
}
