import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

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
    final effectiveHintColor = widget.hintColor ?? AppColors.slateTextLight;

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        boxShadow: widget.showShadow
            ? [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.08),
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
              child: Material(
                color: AppColors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 46,
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: effectiveHintColor,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            hasText ? effectiveText : widget.hintText,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: hasText
                                  ? AppColors.slateTextDark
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
            )
          else ...[
            Icon(
              Icons.search_rounded,
              color: effectiveHintColor,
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
                  color: AppColors.slateTextDark,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: effectiveHintColor,
                  ),
                  border: InputBorder.none,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
          if (hasText && widget.onClear != null) ...[
            const SizedBox(width: 4),
            Material(
              color: AppColors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: widget.onClear,
                borderRadius: BorderRadius.circular(18),
                child: const SizedBox(
                  width: 25,
                  height: 25,
                  child: Icon(
                    Icons.close_rounded,
                    color: AppColors.slateTextMuted,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
          if (widget.showFilter) ...[
            const SizedBox(width: 6),
            Material(
              color: AppColors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: widget.onFilterTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlueBadge,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.brandBlue,
                    size: 16,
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
