import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppNav {
  const AppNav._();

  static void go(
    BuildContext context,
    String location, {
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(location);
      return;
    }
    fallback?.call();
  }

  static void push(
    BuildContext context,
    String location, {
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(location);
      return;
    }
    fallback?.call();
  }

  static void pushReplacement(
    BuildContext context,
    String location, {
    VoidCallback? fallback,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pushReplacement(location);
      return;
    }
    fallback?.call();
  }
}
