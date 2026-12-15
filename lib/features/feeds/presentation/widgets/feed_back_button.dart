import 'package:flutter/material.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

class FeedBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool isCircle;
  final IconData icon;
  final double iconSize;

  const FeedBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.isCircle = false,
    this.icon = Icons.chevron_left_rounded,
    this.iconSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(isCircle ? 19 : 10);
    return AppPressable(
      child: Material(
        color: backgroundColor ?? AppColors.cardWhite,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed ?? () => AppNav.maybePop(context),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              color: iconColor ?? AppColors.brandBlue,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}
