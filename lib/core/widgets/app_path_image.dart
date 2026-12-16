import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

/// Kind of image path used across the app: bundled asset, URL or local file.
class AppImagePath {
  const AppImagePath._();

  static bool isNetwork(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  static bool isAsset(String path) => path.startsWith('assets/');

  /// A URL, or a `/storage/...` path the server sent without its host.
  static bool isRemote(String path) =>
      isNetwork(path) || path.startsWith('/storage/');

  /// Remote images are drawn with an `<img>` element on the web. The server
  /// does not send CORS headers for `/storage` files, so the canvas decoder
  /// cannot load them there.
  static const _webStrategy = WebHtmlElementStrategy.prefer;

  /// Image provider for [path]; null when the path is empty.
  static ImageProvider? provider(String path) {
    final value = path.trim();
    if (value.isEmpty) return null;
    if (isRemote(value)) {
      return NetworkImage(
        resolveServerUrl(value, ApiConstants.baseUrl),
        webHtmlElementStrategy: _webStrategy,
      );
    }
    if (isAsset(value)) return AssetImage(value);
    // The web has no files: a picked image there is a `blob:` URL.
    if (kIsWeb) return NetworkImage(value);
    return FileImage(File(value));
  }

  /// Provider used only to measure the image's natural size.
  ///
  /// On the web, [provider] draws remote images in an `<img>` platform view
  /// ([WebImageInfo]), which has no `dart:ui.Image`; reading `image.width`
  /// from it throws and poisons every listener on the shared image stream.
  /// Measuring therefore decodes the bytes instead, so the natural size is
  /// available whenever the bytes can be fetched (same-origin or CORS).
  static ImageProvider? providerForMeasurement(String path) {
    final value = path.trim();
    if (!kIsWeb || !isRemote(value)) return provider(value);
    final url = resolveServerUrl(value, ApiConstants.baseUrl);
    if (!_isSameOrigin(url)) return provider(value);
    return NetworkImage(
      url,
      webHtmlElementStrategy: WebHtmlElementStrategy.never,
    );
  }

  /// Whether the web build can fetch [url]'s bytes (same origin, no CORS).
  static bool _isSameOrigin(String url) {
    try {
      return Uri.parse(url).origin == Uri.base.origin;
    } catch (_) {
      return false;
    }
  }

  /// Image widget for an asset, a server or remote URL, or a local file.
  /// [errorBuilder] runs when the image cannot be loaded.
  static Widget image(
    String path, {
    Key? key,
    BoxFit? fit,
    double? width,
    double? height,
    FilterQuality filterQuality = FilterQuality.medium,
    ImageErrorWidgetBuilder? errorBuilder,
  }) {
    final value = path.trim();
    final fallbackErrorBuilder = errorBuilder ??
        (context, error, stackTrace) => Container(
              width: width,
              height: height,
              color: context.dividerColor,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 20,
                  color: context.textMuted,
                ),
              ),
            );

    if (value.isEmpty) {
      return Builder(
        key: key,
        builder: (context) => Container(
          width: width,
          height: height,
          color: context.dividerColor,
          child: Center(
            child: Icon(
              Icons.image_outlined,
              size: 20,
              color: context.textMuted,
            ),
          ),
        ),
      );
    }
    if (isRemote(value)) {
      return Image.network(
        key: key,
        resolveServerUrl(value, ApiConstants.baseUrl),
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        errorBuilder: fallbackErrorBuilder,
        webHtmlElementStrategy: _webStrategy,
      );
    }
    if (isAsset(value)) {
      return Image.asset(
        key: key,
        value,
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        errorBuilder: errorBuilder,
      );
    }
    if (kIsWeb) {
      return Image.network(
        key: key,
        value,
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        errorBuilder: errorBuilder,
      );
    }
    return Image.file(
      key: key,
      File(value),
      fit: fit,
      width: width,
      height: height,
      filterQuality: filterQuality,
      errorBuilder: errorBuilder,
    );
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
    return AppImagePath.image(
      value,
      fit: fit,
      width: width,
      height: height,
      filterQuality: filterQuality,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}
