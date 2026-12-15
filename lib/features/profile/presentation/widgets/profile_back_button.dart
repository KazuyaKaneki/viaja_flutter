import 'package:flutter/material.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

class ProfileBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ProfileBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      child: Material(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed ?? () => AppNav.maybePop(context),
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
      ),
    );
  }
}
