import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Non-intrusive tactile press wrapper for custom buttons, chips, and cards
/// built with [InkWell] or [GestureDetector].
///
/// Uses a translucent [Listener] so it never steals tap/scroll gestures from
/// inner widgets, cancels the press state if the pointer drags past 8 px, and
/// disables scale motion when reduced motion is active.
class AppPressable extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final bool enabled;
  final bool haptic;
  final Curve releaseCurve;

  const AppPressable({
    super.key,
    required this.child,
    this.pressedScale = AppMotion.pressScale,
    this.enabled = true,
    this.haptic = false,
    this.releaseCurve = AppMotion.springOut,
  });

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  static const double _dragCancelThreshold = 8.0;

  bool _pressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReducedMotion(context);
    final activeScale =
        (_pressed && widget.enabled && !reduced) ? widget.pressedScale : 1.0;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled
          ? (event) {
              _downPosition = event.position;
              _setPressed(true);
              if (widget.haptic) {
                HapticFeedback.selectionClick();
              }
            }
          : null,
      onPointerMove: widget.enabled
          ? (event) {
              final start = _downPosition;
              if (_pressed &&
                  start != null &&
                  (event.position - start).distance > _dragCancelThreshold) {
                _setPressed(false);
              }
            }
          : null,
      onPointerUp: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      onPointerCancel: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      child: AnimatedScale(
        scale: activeScale,
        duration: AppMotion.pressDuration,
        curve: _pressed ? AppMotion.easeOut : widget.releaseCurve,
        child: widget.child,
      ),
    );
  }
}
