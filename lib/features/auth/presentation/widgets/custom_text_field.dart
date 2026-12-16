import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final double height;
  final double borderRadius;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.errorText,
    this.height = 48,
    this.borderRadius = 14,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final FocusNode _focusNode = FocusNode();

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final isFocused = _focusNode.hasFocus;
    final isDark = context.isDarkMode;

    final Color fillColor;
    final Color borderColor;
    final double borderWidth;
    final Color iconColor;

    if (hasError) {
      fillColor = isDark ? const Color(0xFF172236) : AppColors.cardWhite;
      borderColor = AppColors.badgeRed;
      borderWidth = 1.5;
      iconColor = AppColors.badgeRed;
    } else if (isFocused) {
      fillColor = isDark ? const Color(0xFF172236) : AppColors.cardWhite;
      borderColor = isDark ? const Color(0xFF38BDF8) : AppColors.coastalSkyDeep;
      borderWidth = 1.5;
      iconColor = isDark ? const Color(0xFF38BDF8) : AppColors.coastalSkyDeep;
    } else {
      fillColor = isDark ? const Color(0xFF0F1726) : AppColors.pageBackgroundAlt;
      borderColor = isDark ? const Color(0xFF24344D) : AppColors.slateBorderLight;
      borderWidth = 1;
      iconColor = context.textSecondary;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: isFocused && !hasError
                ? [
                    BoxShadow(
                      color: AppColors.coastalSkyDeep.withValues(alpha: 0.15),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
          child: Row(
            children: [
              if (widget.prefixIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: iconColor, size: 18),
                  child: widget.prefixIcon!,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  focusNode: _focusNode,
                  controller: widget.controller,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    hintText: widget.hintText,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.textMuted,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (widget.suffixIcon != null) widget.suffixIcon!,
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          Text(
            widget.errorText!,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.badgeRed,
            ),
          ),
        ],
      ],
    );
  }
}
