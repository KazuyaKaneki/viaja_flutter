import 'package:flutter/material.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Displays a modal bottom sheet with unified Viaja slide/curve physics,
/// rounded top corners, responsive constraints, and safe top/bottom clearance
/// so content is never clipped by corners, status bar, or system nav bar.
Future<T?> showViajaBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  String? barrierLabel,
  double? elevation,
  ShapeBorder? shape,
  Clip? clipBehavior,
  BoxConstraints? constraints,
  Color? barrierColor,
  bool isScrollControlled = true,
  double scrollControlDisabledMaxHeightRatio = 9.0 / 16.0,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  bool useSafeArea = true,
  RouteSettings? routeSettings,
  AnimationController? transitionAnimationController,
  Offset? anchorPoint,
  AnimationStyle? sheetAnimationStyle,
  bool enforceEdgePadding = true,
}) {
  final reducedMotion = AppMotion.isReducedMotion(context);
  final effectiveAnimationStyle =
      sheetAnimationStyle ??
      (reducedMotion
          ? AppMotion.reducedSheetAnimationStyle
          : AppMotion.sheetAnimationStyle);
  final isTransparentBackground =
      backgroundColor == AppColors.transparent ||
      backgroundColor == Colors.transparent;

  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
    barrierLabel: barrierLabel,
    elevation: elevation,
    shape:
        shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
    clipBehavior: clipBehavior ?? Clip.antiAlias,
    constraints: constraints ?? ResponsiveLayout.sheetConstraints(context),
    barrierColor: barrierColor,
    isScrollControlled: isScrollControlled,
    scrollControlDisabledMaxHeightRatio: scrollControlDisabledMaxHeightRatio,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    routeSettings: routeSettings,
    transitionAnimationController: transitionAnimationController,
    anchorPoint: anchorPoint,
    sheetAnimationStyle: effectiveAnimationStyle,
    builder: (sheetContext) {
      final child = builder(sheetContext);
      if (!enforceEdgePadding) return child;
      return _ViajaModalSheetBoundary(
        isScrollControlled: isScrollControlled,
        isTransparentBackground: isTransparentBackground,
        child: child,
      );
    },
  );
}

class _ViajaModalSheetBoundary extends StatelessWidget {
  final bool isScrollControlled;
  final bool isTransparentBackground;
  final Widget child;

  const _ViajaModalSheetBoundary({
    required this.isScrollControlled,
    required this.isTransparentBackground,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    if (isScrollControlled) {
      content = Padding(
        padding: const EdgeInsets.only(top: 12),
        child: content,
      );
    }
    if (isTransparentBackground) {
      // Transparent modal sheets draw their own surface/ClippedSheetSurface;
      // avoid adding transparent bottom margin outside the colored sheet.
      return content;
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: content,
    );
  }
}

/// Displays a dialog with natural scale + slide + fade entrance motion using
/// [AppMotion.easeOut] and respects reduced-motion preferences.
Future<T?> showViajaDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0x8A000000),
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
}) {
  final reducedMotion = AppMotion.isReducedMotion(context);
  final resolvedBarrierLabel =
      barrierLabel ?? MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: resolvedBarrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    transitionDuration: reducedMotion
        ? const Duration(milliseconds: 140)
        : AppMotion.dialogDuration,
    pageBuilder: (dialogContext, _, _) {
      final content = builder(dialogContext);
      return useSafeArea ? SafeArea(child: content) : content;
    },
    transitionBuilder: (dialogContext, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
        reverseCurve: AppMotion.easeOut,
      );
      final fade = FadeTransition(opacity: curved, child: child);
      if (reducedMotion) return fade;
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: fade,
        ),
      );
    },
  );
}

/// Displays a usable bottom sheet on mobile (`< 600 px`) and a centered popup
/// dialog on tablet and desktop (`>= 600 px`).
Future<T?> showViajaAdaptivePicker<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxDialogWidth = 520,
  double maxDialogHeightFactor = 0.82,
  Color? backgroundColor,
  bool isDismissible = true,
  bool useRootNavigator = true,
}) {
  if (ResponsiveLayout.isTabletOrDesktop(context)) {
    final maxHeight =
        (MediaQuery.sizeOf(context).height * maxDialogHeightFactor).clamp(
          320.0,
          720.0,
        );
    return showViajaDialog<T>(
      context: context,
      barrierDismissible: isDismissible,
      useRootNavigator: useRootNavigator,
      builder: (dialogContext) => Dialog(
        backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxDialogWidth,
            maxHeight: maxHeight,
          ),
          child: builder(dialogContext),
        ),
      ),
    );
  }

  return showViajaBottomSheet<T>(
    context: context,
    backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    useRootNavigator: useRootNavigator,
    builder: builder,
  );
}

/// Smooth bottom-up entrance animation for inline sheets (such as map sheets and
/// check-in confirmation panels) that mount directly in a [Stack].
class ViajaSheetEntrance extends StatefulWidget {
  final Widget child;
  final Key? transitionKey;
  final Duration duration;
  final double beginOffsetY;

  const ViajaSheetEntrance({
    super.key,
    required this.child,
    this.transitionKey,
    this.duration = AppMotion.sheetDuration,
    this.beginOffsetY = 0.22,
  });

  @override
  State<ViajaSheetEntrance> createState() => _ViajaSheetEntranceState();
}

class _ViajaSheetEntranceState extends State<ViajaSheetEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeDrawer,
      reverseCurve: AppMotion.easeOut,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ViajaSheetEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transitionKey != null &&
        widget.transitionKey != oldWidget.transitionKey) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReducedMotion(context)) {
      return FadeTransition(opacity: _fade, child: widget.child);
    }
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.beginOffsetY),
          end: Offset.zero,
        ).animate(_curved),
        child: widget.child,
      ),
    );
  }
}

/// Smooth fade + subtle scale entrance for inline floating cards and scrims.
class ViajaFadeScaleEntrance extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final bool fadeOnly;

  const ViajaFadeScaleEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.fadeOnly = false,
  });

  @override
  State<ViajaFadeScaleEntrance> createState() => _ViajaFadeScaleEntranceState();
}

class _ViajaFadeScaleEntranceState extends State<ViajaFadeScaleEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curved = CurvedAnimation(parent: _controller, curve: AppMotion.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = FadeTransition(opacity: _curved, child: widget.child);
    if (widget.fadeOnly || AppMotion.isReducedMotion(context)) {
      return fade;
    }
    return ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1.0).animate(_curved),
      child: fade,
    );
  }
}
