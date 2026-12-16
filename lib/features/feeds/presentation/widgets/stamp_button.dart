import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

enum StampButtonVariant { inlineWithCount, badgeWithCount, circular }

class StampButton extends StatefulWidget {
  final bool isStamped;
  final int? count;
  final VoidCallback onTap;
  final StampButtonVariant variant;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? labelColor;
  final Color? inactiveBackgroundColor;
  final Color? activeBackgroundColor;
  final Color? pillBorderColor;
  final bool usePillSurface;
  final double iconSize;
  final double minTouchTarget;
  final String? semanticsLabel;

  const StampButton({
    super.key,
    required this.isStamped,
    this.count,
    required this.onTap,
    this.variant = StampButtonVariant.inlineWithCount,
    this.activeColor,
    this.inactiveColor,
    this.labelColor,
    this.inactiveBackgroundColor,
    this.activeBackgroundColor,
    this.pillBorderColor,
    this.usePillSurface = false,
    this.iconSize = 21,
    this.minTouchTarget = 48.0,
    this.semanticsLabel,
  });

  @override
  State<StampButton> createState() => _StampButtonState();
}

class _StampButtonState extends State<StampButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.32,
        ).chain(CurveTween(curve: AppMotion.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.32,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.easeOut)),
        weight: 55,
      ),
    ]).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onPressed() {
    _animController.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveActive = widget.activeColor ?? AppColors.socialPink;
    final effectiveInactive = widget.inactiveColor ?? context.textMuted;
    final currentIconColor = widget.isStamped
        ? effectiveActive
        : effectiveInactive;

    switch (widget.variant) {
      case StampButtonVariant.inlineWithCount:
        final rowContent = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Icon(
                widget.isStamped
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: currentIconColor,
                size: widget.iconSize,
              ),
            ),
            if (widget.count != null) ...[
              const SizedBox(width: 5),
              Text(
                AppNumberFormatter.formatCompact(widget.count!),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: widget.isStamped
                      ? effectiveActive
                      : (widget.labelColor ?? context.textPrimary),
                ),
              ),
            ],
          ],
        );
        return AppPressable(
          child: Semantics(
            button: true,
            label:
                widget.semanticsLabel ??
                (widget.count != null ? 'Suka, ${widget.count}' : 'Suka'),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widget.usePillSurface ? 0 : widget.minTouchTarget,
                minHeight: widget.minTouchTarget,
              ),
              child: InkWell(
                onTap: _onPressed,
                borderRadius: BorderRadius.circular(
                  widget.usePillSurface ? 999 : 24,
                ),
                child: widget.usePillSurface
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: widget.isStamped
                              ? (widget.activeBackgroundColor ??
                                    (context.isDarkMode
                                        ? AppColors.socialPink.withValues(
                                            alpha: 0.16,
                                          )
                                        : AppColors.socialPinkPastel))
                              : (widget.inactiveBackgroundColor ??
                                    context.pageBg),
                          borderRadius: BorderRadius.circular(999),
                          border: widget.pillBorderColor != null
                              ? Border.all(color: widget.pillBorderColor!)
                              : null,
                        ),
                        child: rowContent,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: rowContent,
                      ),
              ),
            ),
          ),
        );

      case StampButtonVariant.badgeWithCount:
        return AppPressable(
          child: Semantics(
            button: true,
            label:
                widget.semanticsLabel ??
                (widget.count != null ? 'Suka, ${widget.count}' : 'Suka'),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: widget.minTouchTarget),
              child: InkWell(
                onTap: _onPressed,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isStamped
                        ? (context.isDarkMode
                            ? AppColors.socialPink.withValues(alpha: 0.16)
                            : AppColors.socialPinkPastel)
                        : context.subtleBg,
                    border: Border.all(
                      color: widget.isStamped
                          ? AppColors.socialPink
                          : context.borderColor,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Icon(
                          widget.isStamped
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: widget.iconSize,
                          color: currentIconColor,
                        ),
                      ),
                      if (widget.count != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          AppNumberFormatter.formatCompact(widget.count!),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: widget.isStamped
                                ? AppColors.socialPink
                                : context.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

      case StampButtonVariant.circular:
        return AppPressable(
          child: Semantics(
            button: true,
            label: widget.semanticsLabel ?? 'Beri suka',
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widget.minTouchTarget,
                minHeight: widget.minTouchTarget,
              ),
              child: Material(
                color: widget.isStamped
                    ? (widget.activeBackgroundColor ??
                          (context.isDarkMode
                              ? AppColors.socialPink.withValues(alpha: 0.16)
                              : AppColors.socialPinkPastel))
                    : (widget.inactiveBackgroundColor ??
                          AppColors.cardWhite.withValues(alpha: 0.15)),
                shape: widget.pillBorderColor != null
                    ? CircleBorder(
                        side: BorderSide(color: widget.pillBorderColor!),
                      )
                    : const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _onPressed,
                  child: Center(
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Icon(
                        widget.isStamped
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: widget.isStamped
                            ? effectiveActive
                            : (widget.inactiveColor ?? AppColors.cardWhite),
                        size: widget.iconSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    }
  }
}
