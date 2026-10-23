import 'dart:io';

import 'package:flutter/material.dart';

/// Kind of image path used across the app: bundled asset, URL or local file.
class AppImagePath {
  const AppImagePath._();

  static bool isNetwork(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  static bool isAsset(String path) => path.startsWith('assets/');

  /// Image provider for [path]; null when the path is empty.
  static ImageProvider? provider(String path) {
    final value = path.trim();
    if (value.isEmpty) return null;
    if (isNetwork(value)) return NetworkImage(value);
    if (isAsset(value)) return AssetImage(value);
    return FileImage(File(value));
  }
}

/// Shows an asset, URL or local file image; [fallback] on empty path or error.
class AppPathImage extends StatelessWidget {
  final String path;
  final Widget fallback;
  final BoxFit fit;
  final FilterQuality filterQuality;
  final double? width;
  final double? height;

  const AppPathImage({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.filterQuality = FilterQuality.low,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final value = path.trim();
    if (value.isEmpty) return fallback;
    Widget error(BuildContext context, Object error, StackTrace? stack) =>
        fallback;
    if (AppImagePath.isNetwork(value)) {
      return Image.network(
        value,
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        errorBuilder: error,
      );
    }
    if (AppImagePath.isAsset(value)) {
      return Image.asset(
        value,
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        errorBuilder: error,
      );
    }
    return Image.file(
      File(value),
      fit: fit,
      width: width,
      height: height,
      filterQuality: filterQuality,
      errorBuilder: error,
    );
  }
}
