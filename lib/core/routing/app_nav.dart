import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navigation helpers that prefer the app's `GoRouter` and fall back to the
/// nearest `Navigator` when the widget is hosted without a router (for example
/// in isolated widget tests).
class AppNav {
  const AppNav._();

  static void go(
    BuildContext context,
    String location, {
    Object? extra,
    WidgetBuilder? builder,
    bool clearStack = true,
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(location, extra: extra);
      return;
    }
    if (fallback != null) {
      fallback();
      return;
    }
    if (builder != null) {
      final navigator = Navigator.of(context);
      final route = MaterialPageRoute<void>(builder: builder);
      if (clearStack) {
        navigator.pushAndRemoveUntil(route, (_) => false);
      } else {
        navigator.pushReplacement(route);
      }
    }
  }

  static void push(
    BuildContext context,
    String location, {
    Object? extra,
    WidgetBuilder? builder,
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push<void>(location, extra: extra);
      return;
    }
    if (fallback != null) {
      fallback();
      return;
    }
    if (builder != null) {
      Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: builder));
    }
  }

  static void pushReplacement(
    BuildContext context,
    String location, {
    Object? extra,
    WidgetBuilder? builder,
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pushReplacement<void>(location, extra: extra);
      return;
    }
    if (fallback != null) {
      fallback();
      return;
    }
    if (builder != null) {
      Navigator.of(context).pushReplacement<void, Object?>(
        MaterialPageRoute<void>(builder: builder),
      );
    }
  }

  /// Pushes a page through `GoRouter` and returns the value the page pops with.
  ///
  /// [builder] is only used when there is no router in the tree, which keeps
  /// isolated widget tests working with a plain `MaterialApp`.
  static Future<T?> pushPage<T extends Object?>(
    BuildContext context,
    String location, {
    required WidgetBuilder builder,
    Object? extra,
    bool replace = false,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      return replace
          ? router.pushReplacement<T>(location, extra: extra)
          : router.push<T>(location, extra: extra);
    }
    final navigator = Navigator.of(context);
    final route = MaterialPageRoute<T>(builder: builder);
    return replace
        ? navigator.pushReplacement<T, Object?>(route)
        : navigator.push<T>(route);
  }

  /// Pops the current page. Prefers `GoRouter` so the URL stays in sync.
  static void pop<T extends Object?>(
    BuildContext context, [
    T? result,
    bool rootNavigator = false,
  ]) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop<T>(result);
      return;
    }
    Navigator.of(context, rootNavigator: rootNavigator).pop<T>(result);
  }

  static Future<bool> maybePop<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop<T>(result);
        return Future<bool>.value(true);
      }
      return Future<bool>.value(false);
    }
    return Navigator.of(context).maybePop<T>(result);
  }

  static void popToRoot(BuildContext context, {String? goLocation}) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (goLocation != null) {
        router.go(goLocation);
      } else {
        while (router.canPop()) {
          router.pop();
        }
      }
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
