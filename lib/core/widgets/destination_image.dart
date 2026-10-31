import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/laravel_storage_helper.dart';

ImageProvider destinationImageProvider(String path) {
  return LaravelStorageHelper.getImageProvider(path);
}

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

    final resolvedUrl = LaravelStorageHelper.resolveUrl(rawPath);
    final isRemote =
        resolvedUrl.startsWith('http://') || resolvedUrl.startsWith('https://');

    final Widget imageWidget;
    if (isRemote) {
      imageWidget = Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      );
    } else {
      imageWidget = Image.asset(
        resolvedUrl,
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
