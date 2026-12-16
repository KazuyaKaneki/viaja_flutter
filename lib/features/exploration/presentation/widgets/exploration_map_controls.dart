import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class ExplorationMapControls extends StatelessWidget {
  final VoidCallback onMyLocationTap;
  final VoidCallback onLayersTap;

  const ExplorationMapControls({
    super.key,
    required this.onMyLocationTap,
    required this.onLayersTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onMyLocationTap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.cardBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.my_location_rounded,
              size: 20,
              color: context.brandColor,
            ),
          ),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onLayersTap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.cardBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.layers_rounded,
              size: 20,
              color: context.textSecondary,
            ),
          ),
          ),
        ),
      ],
    );
  }
}
