import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Reusable Lottie player that centralizes:
/// - `AnimationController` lifecycle management for one-shot & completion flows
/// - Reduced-motion (`MediaQuery.disableAnimationsOf`) static fallback
/// - Test-environment safety (avoids infinite tickers blocking `pumpAndSettle`)
/// - Graceful `errorBuilder` fallback when an asset cannot be decoded
class ViajaLottie extends StatefulWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool repeat;
  final bool reverse;
  final bool animate;
  final VoidCallback? onCompleted;
  final Widget? fallback;
  final FrameRate? frameRate;

  const ViajaLottie({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.repeat = true,
    this.reverse = false,
    this.animate = true,
    this.onCompleted,
    this.fallback,
    this.frameRate,
  });

  @override
  State<ViajaLottie> createState() => _ViajaLottieState();
}

class _ViajaLottieState extends State<ViajaLottie>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasCompletedOnce = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_hasCompletedOnce) {
      _hasCompletedOnce = true;
      widget.onCompleted?.call();
    }
  }

  @override
  void didUpdateWidget(covariant ViajaLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _hasCompletedOnce = false;
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  Widget _buildFallback() {
    if (widget.fallback != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(child: widget.fallback),
      );
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: const Center(
        child: Icon(
          Icons.auto_awesome_rounded,
          color: AppColors.brandBlue,
          size: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = AppMotion.isReducedMotion(context);
    if (reducedMotion && widget.fallback != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(child: widget.fallback),
      );
    }

    final shouldAnimate =
        widget.animate && !reducedMotion && !AppMotion.isTestEnvironment;

    return Lottie.asset(
      widget.asset,
      controller: widget.onCompleted != null ? _controller : null,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      repeat: shouldAnimate && widget.repeat,
      reverse: widget.reverse,
      animate: shouldAnimate,
      frameRate: widget.frameRate ?? FrameRate.max,
      onLoaded: (composition) {
        if (!mounted) return;
        _controller.duration = composition.duration;
        if (!shouldAnimate) {
          _controller.value = widget.repeat ? 0.5 : 1.0;
          if (!widget.repeat) {
            _handleStatus(AnimationStatus.completed);
          }
          return;
        }
        if (widget.onCompleted != null) {
          if (widget.repeat) {
            _controller.repeat(reverse: widget.reverse);
          } else {
            _controller.forward(from: 0);
          }
        }
      },
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }
}

/// Standardized empty / search / error / offline state presenter backed by
/// [ViajaLottie].
class ViajaLottieStateView extends StatelessWidget {
  final String asset;
  final String title;
  final String? message;
  final Widget? fallback;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double animationSize;
  final bool repeat;

  const ViajaLottieStateView({
    super.key,
    required this.asset,
    required this.title,
    this.message,
    this.fallback,
    this.actionLabel,
    this.onAction,
    this.animationSize = 140,
    this.repeat = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.cardWhite : AppColors.slateTextDark;
    final messageColor = isDark
        ? AppColors.cardWhite.withValues(alpha: 0.72)
        : AppColors.slateTextMuted;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ViajaLottie(
              asset: asset,
              width: animationSize,
              height: animationSize,
              repeat: repeat,
              fallback: fallback,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            if (message != null && message!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  height: 1.5,
                  color: messageColor,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  actionLabel!,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
