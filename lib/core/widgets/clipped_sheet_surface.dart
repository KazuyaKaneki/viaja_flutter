import 'package:flutter/material.dart';

/// Permukaan sheet bersudut melengkung yang selalu memotong konten anak
/// mengikuti bentuk [borderRadius] tanpa memotong [boxShadow].
class ClippedSheetSurface extends StatelessWidget {
  const ClippedSheetSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(24)),
    this.color,
    this.gradient,
    this.boxShadow,
    this.border,
    this.padding,
    this.margin,
    this.width = double.infinity,
    this.height,
    this.constraints,
  });

  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final Color? color;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      constraints: constraints,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: borderRadius,
        boxShadow: boxShadow,
        border: border,
      ),
      child: child,
    );
  }
}
