import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class ProfileBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ProfileBackButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.brandBlue,
            size: 26,
          ),
        ),
      ),
    );
  }
}
