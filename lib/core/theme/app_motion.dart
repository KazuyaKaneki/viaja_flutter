import 'package:flutter/material.dart';

/// Shared motion tokens and transitions following Emil Kowalski's design
/// engineering principles:
/// - Use transform & opacity only (GPU composited).
/// - Strong custom ease-out curves for entrances/exits; never ease-in.
/// - UI transitions stay under 300ms.
/// - Reduced motion (`MediaQuery.disableAnimationsOf`) drops positional/ambient
///   motion while keeping gentle opacity transitions for comprehension.
class AppMotion {
  const AppMotion._();

  /// Strong ease-out (`cubic-bezier(0.23, 1, 0.32, 1)`).
  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);

  /// Strong ease-in-out (`cubic-bezier(0.77, 0, 0.175, 1)`) for on-screen morphs.
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);

  /// iOS-like sheet/drawer curve (`cubic-bezier(0.32, 0.72, 0, 1)`).
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0.0, 1.0);

  /// Subtle playful spring-out curve (`cubic-bezier(0.34, 1.56, 0.64, 1)`).
  static const Curve springOut = Cubic(0.34, 1.56, 0.64, 1.0);

  static const Curve easeOutCubic = Curves.easeOutCubic;

  static const Duration pressDuration = Duration(milliseconds: 140);
  static const Duration tabDuration = Duration(milliseconds: 240);
  static const Duration pageDuration = Duration(milliseconds: 280);
  static const Duration dialogDuration = Duration(milliseconds: 260);
  static const Duration sheetDuration = Duration(milliseconds: 300);
  static const Duration gradientDuration = Duration(milliseconds: 450);
  static const Duration staggerStep = Duration(milliseconds: 35);
  static const int staggerMaxIndex = 6;

  static const AnimationStyle sheetAnimationStyle = AnimationStyle(
    duration: sheetDuration,
    reverseDuration: Duration(milliseconds: 230),
    curve: easeDrawer,
    reverseCurve: easeOut,
  );

  static const AnimationStyle reducedSheetAnimationStyle = AnimationStyle(
    duration: Duration(milliseconds: 140),
    reverseDuration: Duration(milliseconds: 120),
    curve: Curves.easeOut,
    reverseCurve: Curves.easeOut,
  );

  static const double pressScale = 0.97;
  static const double navPressScale = 0.95;
  static const double enterScale = 0.96;

  static bool isReducedMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static bool get isTestEnvironment => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');
}

/// Seamless screen transition builder using GPU-composited `transform` and
/// `opacity` only, with reduced-motion support and vertical rise for
/// fullscreen modal routes.
class ViajaPageTransitionsBuilder extends PageTransitionsBuilder {
  const ViajaPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.pageDuration;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 230);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduced = AppMotion.isReducedMotion(context);
    final curvedIn = CurvedAnimation(
      parent: animation,
      curve: AppMotion.easeDrawer,
      reverseCurve: AppMotion.easeOut,
    );
    final fadeIn = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
      reverseCurve: Curves.easeOut,
    );

    if (reduced) {
      return FadeTransition(opacity: fadeIn, child: child);
    }

    if (route.fullscreenDialog) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(curvedIn),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curvedIn),
          child: FadeTransition(opacity: fadeIn, child: child),
        ),
      );
    }

    final curvedSecondary = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.easeDrawer,
      reverseCurve: AppMotion.easeOut,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.06, 0),
      ).animate(curvedSecondary),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.965).animate(curvedSecondary),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.16, 0),
            end: Offset.zero,
          ).animate(curvedIn),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(curvedIn),
            child: FadeTransition(opacity: fadeIn, child: child),
          ),
        ),
      ),
    );
  }
}

/// Global [ButtonStyle.foregroundBuilder] that adds crisp tactile press
/// feedback (`scale(0.97)`, `140ms`, `AppMotion.easeOut`) to every Material
/// button across the app while respecting reduced motion.
Widget viajaButtonPressBuilder(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  final isPressed =
      states.contains(WidgetState.pressed) &&
      !states.contains(WidgetState.disabled);
  final reduced = AppMotion.isReducedMotion(context);
  return AnimatedScale(
    scale: (isPressed && !reduced) ? AppMotion.pressScale : 1.0,
    duration: AppMotion.pressDuration,
    curve: AppMotion.easeOut,
    child: child ?? const SizedBox.shrink(),
  );
}
