import 'package:viaja_app/features/feeds/presentation/widgets/feed_media_picker_helper.dart';

import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';

class FeedAvatar extends StatelessWidget {
  final String imagePath;
  final double size;
  final bool showStoryRing;
  final bool isViewed;

  const FeedAvatar({
    required this.imagePath,
    this.size = 38,
    this.showStoryRing = false,
    this.isViewed = false,
    super.key,
  });

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: context.isDarkMode
          ? AppColors.brandBlue.withValues(alpha: 0.16)
          : AppColors.brandBluePastel,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: size * 0.58,
        color: context.brandColor,
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (FeedMediaPickerHelper.isNetworkPath(imagePath)) {
      return Image.network(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (ctx, error, stackTrace) => _buildPlaceholder(ctx),
      );
    }
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (ctx, error, stackTrace) => _buildPlaceholder(ctx),
      );
    }
    return AppImagePath.image(
      imagePath,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (ctx, error, stackTrace) => _buildPlaceholder(ctx),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(child: _buildImage(context));

    if (!showStoryRing) return image;

    return Container(
      width: size + 5,
      height: size + 5,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isViewed
            ? null
            : const LinearGradient(
                colors: [AppColors.brandBlue, AppColors.infoCyan],
              ),
        color: isViewed ? context.borderColor : null,
      ),
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: context.cardBg,
          shape: BoxShape.circle,
        ),
        child: image,
      ),
    );
  }
}
