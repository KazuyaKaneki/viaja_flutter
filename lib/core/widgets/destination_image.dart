import 'package:flutter/material.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

/// Image provider for a destination picture: a bundled asset path, or a server or
/// remote URL (`/storage/...`, `https://...`) sent as `cover_image_url`.
ImageProvider destinationImageProvider(String path) {
  final value = path.trim();
  final isRemote =
      value.startsWith('http://') ||
      value.startsWith('https://') ||
      value.startsWith('/storage/');
  if (!isRemote) {
    if (value.isEmpty) {
      // Empty fallback transparent pixel or empty asset
      return const AssetImage('assets/images/foto_gallery_1.png');
    }
    return AssetImage(value);
  }
  return NetworkImage(
    resolveServerUrl(value, ApiConstants.baseUrl),
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
  );
}

/// Universal destination image placeholder widget using an icon when the
/// destination image is missing, empty, or fails to load.
class DestinationImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double iconSize;
  final IconData icon;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? iconColor;

  const DestinationImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.iconSize = 36,
    this.icon = Icons.landscape_rounded,
    this.borderRadius,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: width,
      height: height,
      color: backgroundColor ?? AppColors.slateDivider,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? AppColors.slateTextMuted,
      ),
    );
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: container);
    }
    return container;
  }
}

/// Universal destination image widget that dynamically loads images from Laravel storage
/// (`/storage/...`, `https://...`), or local assets, and gracefully falls back to a clean
/// icon placeholder if the image path is empty, invalid, or fails to load.
class DestinationImage extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double iconSize;
  final IconData placeholderIcon;
  final Color? placeholderBackgroundColor;
  final Color? placeholderIconColor;

  const DestinationImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.iconSize = 36,
    this.placeholderIcon = Icons.landscape_rounded,
    this.placeholderBackgroundColor,
    this.placeholderIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final rawPath = imagePath?.trim() ?? '';
    final placeholder = DestinationImagePlaceholder(
      width: width,
      height: height,
      iconSize: iconSize,
      icon: placeholderIcon,
      borderRadius: borderRadius,
      backgroundColor: placeholderBackgroundColor,
      iconColor: placeholderIconColor,
    );

    if (rawPath.isEmpty) {
      return placeholder;
    }

    final isRemote =
        rawPath.startsWith('http://') ||
        rawPath.startsWith('https://') ||
        rawPath.startsWith('/storage/');

    final Widget imageWidget;
    if (isRemote) {
      imageWidget = Image.network(
        resolveServerUrl(rawPath, ApiConstants.baseUrl),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      );
    } else {
      imageWidget = Image.asset(
        rawPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
