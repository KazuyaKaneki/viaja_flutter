import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class FeedAvatar extends StatelessWidget {
  final String imagePath;
  final double size;
  final bool showStoryRing;

  const FeedAvatar({
    required this.imagePath,
    this.size = 38,
    this.showStoryRing = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: AppColors.brandBluePastel,
          alignment: Alignment.center,
          child: Icon(
            Icons.person_rounded,
            size: size * 0.58,
            color: AppColors.brandBlue,
          ),
        ),
      ),
    );

    if (!showStoryRing) return image;

    return Container(
      width: size + 5,
      height: size + 5,
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.brandBlue, AppColors.infoCyan],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: const BoxDecoration(
          color: AppColors.cardWhite,
          shape: BoxShape.circle,
        ),
        child: image,
      ),
    );
  }
}
