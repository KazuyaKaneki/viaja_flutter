import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

class AppSearchBar extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final String? query;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final bool readOnly;
  final bool autofocus;
  final bool showFilter;
  final Color? backgroundColor;
  final bool showShadow;
  final Color? hintColor;
  final double height;
  final double borderRadius;
  final Color? borderColor;
  final Color? searchIconColor;
  final Color? filterBackgroundColor;
  final Color? filterIconColor;
  final double? filterButtonSize;
  final double filterBorderRadius;
  final double filterIconSize;
  final EdgeInsetsGeometry? padding;

  const AppSearchBar({
    super.key,
    this.hintText = 'Cari destinasi, waypoint, atau event...',
    this.controller,
    this.query,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onClear,
    this.onFilterTap,
    this.readOnly = false,
    this.autofocus = false,
    this.showFilter = true,
    this.backgroundColor,
    this.showShadow = true,
    this.hintColor,
    this.height = 46,
    this.borderRadius = 22,
    this.borderColor,
    this.searchIconColor,
    this.filterBackgroundColor,
    this.filterIconColor,
    this.filterButtonSize,
    this.filterBorderRadius = 10,
    this.filterIconSize = 16,
    this.padding,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveText = widget.controller?.text ?? widget.query ?? '';
    final hasText = effectiveText.isNotEmpty;
    final effectiveHintColor = widget.hintColor ?? context.textMuted;
    final effectiveSearchIconColor =
        widget.searchIconColor ?? effectiveHintColor;
    final radius = BorderRadius.circular(widget.borderRadius);

    return Container(
      height: widget.height,
      padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? context.cardBg,
        borderRadius: radius,
        border: widget.borderColor != null
            ? Border.all(color: widget.borderColor!)
            : null,
        boxShadow: widget.showShadow
            ? [
                BoxShadow(
                  color: context.isDarkMode
                      ? Colors.black.withValues(alpha: 0.24)
                      : AppColors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          if (widget.readOnly)
            Expanded(
              child: AppPressable(
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: radius,
                    child: SizedBox(
                      height: widget.height,
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: effectiveSearchIconColor,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              hasText ? effectiveText : widget.hintText,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: hasText
                                    ? context.textPrimary
                                    : effectiveHintColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else ...[
            Icon(
              Icons.search_rounded,
              color: effectiveSearchIconColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: widget.controller,
                autofocus: widget.autofocus,
                textInputAction: TextInputAction.search,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: context.textPrimary,
                ),
                decoration: InputDecoration(
                  filled: false,
                  hintText: widget.hintText,
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: effectiveHintColor,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
          if (hasText && widget.onClear != null) ...[
            const SizedBox(width: 4),
            AppPressable(
              child: Material(
                color: AppColors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: widget.onClear,
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 25,
                    height: 25,
                    child: Icon(
                      Icons.close_rounded,
                      color: context.textMuted,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (widget.showFilter) ...[
            const SizedBox(width: 6),
            AppPressable(
              child: Material(
                color:
                    widget.filterBackgroundColor ??
                    (context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.16)
                        : AppColors.skyBlueBadge),
                borderRadius: BorderRadius.circular(widget.filterBorderRadius),
                child: InkWell(
                  onTap: widget.onFilterTap,
                  borderRadius: BorderRadius.circular(widget.filterBorderRadius),
                  child: SizedBox(
                    width: widget.filterButtonSize,
                    height: widget.filterButtonSize,
                    child: Padding(
                      padding: widget.filterButtonSize == null
                          ? const EdgeInsets.all(6)
                          : EdgeInsets.zero,
                      child: Icon(
                        Icons.tune_rounded,
                        color: widget.filterIconColor ?? context.brandColor,
                        size: widget.filterIconSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
