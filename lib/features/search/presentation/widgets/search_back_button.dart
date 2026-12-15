import 'package:flutter/material.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

class SearchBackButton extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool isCircle;

  const SearchBackButton({
    super.key,
    this.padding = const EdgeInsets.only(left: 12),
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(isCircle ? 20 : 10);
    return Padding(
      padding: padding,
      child: Align(
        alignment: Alignment.centerLeft,
        child: AppPressable(
          child: SizedBox(
            width: 40,
            height: 40,
            child: Material(
              color: backgroundColor ?? AppColors.cardWhite,
              borderRadius: radius,
              child: InkWell(
                onTap: onPressed ?? () => AppNav.maybePop(context),
                borderRadius: radius,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: iconColor ?? AppColors.brandBlue,
                  size: isCircle ? 20 : 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
