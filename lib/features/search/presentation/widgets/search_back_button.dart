import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class SearchBackButton extends StatelessWidget {
  const SearchBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Material(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              borderRadius: BorderRadius.circular(10),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.brandBlue,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
