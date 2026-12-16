import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Semantic transition presets for [buildViajaTransitionPage].
enum ViajaTransitionType {
  forward,
  modalSlideUp,
  scaleFade,
  fadeThrough,
  none,
}

/// Configurable transition parameters for GoRouter routes.
class ViajaTransitionConfig {
  final ViajaTransitionType type;
  final Duration duration;
  final Duration reverseDuration;
  final Curve curve;
  final Curve reverseCurve;
  final Offset slideBegin;
  final Offset secondarySlideEnd;
  final double beginScale;
  final bool useFade;

  const ViajaTransitionConfig({
    required this.type,
    this.duration = AppMotion.pageDuration,
    this.reverseDuration = const Duration(milliseconds: 230),
    this.curve = AppMotion.easeOutCubic,
    this.reverseCurve = AppMotion.easeOut,
    this.slideBegin = const Offset(0.18, 0),
    this.secondarySlideEnd = const Offset(-0.06, 0),
    this.beginScale = 0.97,
    this.useFade = true,
  });

  const ViajaTransitionConfig.forward({
    this.duration = AppMotion.pageDuration,
    this.reverseDuration = const Duration(milliseconds: 230),
    this.curve = AppMotion.easeDrawer,
    this.reverseCurve = AppMotion.easeOut,
    this.slideBegin = const Offset(0.16, 0),
    this.secondarySlideEnd = const Offset(-0.06, 0),
    this.beginScale = 0.97,
    this.useFade = true,
  }) : type = ViajaTransitionType.forward;

  const ViajaTransitionConfig.modalSlideUp({
    this.duration = const Duration(milliseconds: 300),
    this.reverseDuration = const Duration(milliseconds: 240),
    this.curve = AppMotion.easeDrawer,
    this.reverseCurve = AppMotion.easeOut,
    this.slideBegin = const Offset(0, 0.14),
    this.secondarySlideEnd = Offset.zero,
    this.beginScale = 0.97,
    this.useFade = true,
  }) : type = ViajaTransitionType.modalSlideUp;

  const ViajaTransitionConfig.scaleFade({
    this.duration = const Duration(milliseconds: 300),
    this.reverseDuration = const Duration(milliseconds: 220),
    this.curve = AppMotion.springOut,
    this.reverseCurve = AppMotion.easeOut,
    this.slideBegin = Offset.zero,
    this.secondarySlideEnd = Offset.zero,
    this.beginScale = 0.92,
    this.useFade = true,
  }) : type = ViajaTransitionType.scaleFade;

  const ViajaTransitionConfig.fadeThrough({
    this.duration = const Duration(milliseconds: 240),
    this.reverseDuration = const Duration(milliseconds: 200),
    this.curve = AppMotion.easeOutCubic,
    this.reverseCurve = AppMotion.easeOut,
    this.slideBegin = Offset.zero,
    this.secondarySlideEnd = Offset.zero,
    this.beginScale = 0.97,
    this.useFade = true,
  }) : type = ViajaTransitionType.fadeThrough;

  const ViajaTransitionConfig.none()
    : type = ViajaTransitionType.none,
      duration = Duration.zero,
      reverseDuration = Duration.zero,
      curve = Curves.linear,
      reverseCurve = Curves.linear,
      slideBegin = Offset.zero,
      secondarySlideEnd = Offset.zero,
      beginScale = 1.0,
      useFade = false;
}

/// Builds a [Page] for GoRouter using centralized [ViajaTransitionConfig],
/// automatically degrading to a gentle fade when reduced motion is enabled.
Page<T> buildViajaTransitionPage<T>({
  required BuildContext context,
  LocalKey? key,
  required Widget child,
  ViajaTransitionConfig config = const ViajaTransitionConfig.forward(),
  bool fullscreenDialog = false,
  String? name,
  Object? arguments,
  String? restorationId,
}) {
  if (config.type == ViajaTransitionType.none) {
    return NoTransitionPage<T>(
      key: key,
      name: name,
      arguments: arguments,
      restorationId: restorationId,
      child: child,
    );
  }

  final reduced = AppMotion.isReducedMotion(context);
  final effectiveDuration = reduced
      ? const Duration(milliseconds: 140)
      : config.duration;
  final effectiveReverseDuration = reduced
      ? const Duration(milliseconds: 120)
      : config.reverseDuration;

  return CustomTransitionPage<T>(
    key: key,
    name: name,
    arguments: arguments,
    restorationId: restorationId,
    fullscreenDialog: fullscreenDialog || config.type == ViajaTransitionType.modalSlideUp,
    transitionDuration: effectiveDuration,
    reverseTransitionDuration: effectiveReverseDuration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fadeIn = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOut),
        reverseCurve: Curves.easeOut,
      );

      if (AppMotion.isReducedMotion(context)) {
        return FadeTransition(opacity: fadeIn, child: child);
      }

      final curvedIn = CurvedAnimation(
        parent: animation,
        curve: config.curve,
        reverseCurve: config.reverseCurve,
      );

      Widget result = child;
      if (config.useFade) {
        result = FadeTransition(opacity: fadeIn, child: result);
      }

      switch (config.type) {
        case ViajaTransitionType.forward:
          final curvedSecondary = CurvedAnimation(
            parent: secondaryAnimation,
            curve: AppMotion.easeDrawer,
            reverseCurve: AppMotion.easeOut,
          );
          if (config.beginScale != 1.0) {
            result = ScaleTransition(
              scale: Tween<double>(
                begin: config.beginScale,
                end: 1.0,
              ).animate(curvedIn),
              child: result,
            );
          }
          result = SlideTransition(
            position: Tween<Offset>(
              begin: config.slideBegin,
              end: Offset.zero,
            ).animate(curvedIn),
            child: result,
          );
          if (config.secondarySlideEnd != Offset.zero) {
            result = ScaleTransition(
              scale: Tween<double>(
                begin: 1.0,
                end: 0.965,
              ).animate(curvedSecondary),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset.zero,
                  end: config.secondarySlideEnd,
                ).animate(curvedSecondary),
                child: result,
              ),
            );
          }
          return result;

        case ViajaTransitionType.modalSlideUp:
          if (config.beginScale != 1.0) {
            result = ScaleTransition(
              scale: Tween<double>(
                begin: config.beginScale,
                end: 1.0,
              ).animate(curvedIn),
              child: result,
            );
          }
          return SlideTransition(
            position: Tween<Offset>(
              begin: config.slideBegin,
              end: Offset.zero,
            ).animate(curvedIn),
            child: result,
          );

        case ViajaTransitionType.scaleFade:
        case ViajaTransitionType.fadeThrough:
          if (config.beginScale != 1.0) {
            result = ScaleTransition(
              scale: Tween<double>(
                begin: config.beginScale,
                end: 1.0,
              ).animate(curvedIn),
              child: result,
            );
          }
          return result;

        case ViajaTransitionType.none:
          return child;
      }
    },
  );
}
