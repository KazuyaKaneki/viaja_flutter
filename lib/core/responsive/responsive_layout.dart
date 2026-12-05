import 'package:flutter/material.dart';

/// Screen size categories for adaptive layouts across mobile, tablet, and desktop/web.
enum ScreenType { mobile, tablet, desktop }

/// Breakpoints and layout helpers for responsive Viaja UIs.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double tabletBreakpoint = 600;
  static const double twoPaneBreakpoint = 900;
  static const double desktopBreakpoint = 1024;
  static const double largeBreakpoint = 1200;
  static const double wideDesktopBreakpoint = 1360;

  static ScreenType fromWidth(double width) {
    if (width >= desktopBreakpoint) return ScreenType.desktop;
    if (width >= tabletBreakpoint) return ScreenType.tablet;
    return ScreenType.mobile;
  }

  /// Resolves the layout from the width of the current pane instead of the
  /// whole window. Prefer this inside split panes and side panels.
  static ScreenType fromConstraints(BoxConstraints constraints) {
    return fromWidth(constraints.maxWidth);
  }

  static ScreenType of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenType.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == ScreenType.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenType.desktop;

  static bool isTabletOrDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  /// Whether there is enough width for a genuine two-pane composition.
  ///
  /// A side navigation rail needs ~80 px, page padding another ~48 px, so a
  /// 600 px window leaves roughly 230 px per column. That is why 600 stays a
  /// navigation breakpoint and two-pane content starts at 900.
  static bool isTwoPane(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= twoPaneBreakpoint;

  static bool isTwoPaneWidth(double width) => width >= twoPaneBreakpoint;

  /// Recommended horizontal page padding for a given pane width.
  static double horizontalPaddingFor(double width) {
    if (width >= desktopBreakpoint) return 32;
    if (width >= tabletBreakpoint) return 24;
    return 16;
  }

  /// Recommended horizontal page padding based on screen width.
  static double horizontalPadding(BuildContext context) {
    return horizontalPaddingFor(MediaQuery.sizeOf(context).width);
  }

  /// Width of a map/side panel that leaves the map usable.
  ///
  /// The panel only exists on >= 900 px panes; on large screens it grows with
  /// the available width but stays between [min] and [max].
  static double sidePanelWidth(
    double availableWidth, {
    double min = 320,
    double max = 420,
  }) {
    return (availableWidth * 0.42).clamp(min, max);
  }

  /// Height for a map preview card. Fixed heights look like a thin strip on
  /// wide panes, so the preview grows with the available width.
  static double mapPreviewHeight(double width) {
    if (width >= largeBreakpoint) return 280;
    if (width >= twoPaneBreakpoint) return 240;
    if (width >= tabletBreakpoint) return 200;
    return 170;
  }

  /// Returns responsive grid column count.
  static int gridColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    return gridColumnsFor(
      MediaQuery.sizeOf(context).width,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  /// Returns a grid column count from a pane width instead of the window.
  static int gridColumnsFor(
    double width, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    switch (fromWidth(width)) {
      case ScreenType.desktop:
        return desktop;
      case ScreenType.tablet:
        return tablet;
      case ScreenType.mobile:
        return mobile;
    }
  }

  /// Constraints for modal bottom sheets so they do not stretch full-width on tablet/desktop.
  static BoxConstraints? sheetConstraints(
    BuildContext context, {
    double maxWidth = 560,
  }) {
    if (!isTabletOrDesktop(context)) return null;
    return BoxConstraints(maxWidth: maxWidth);
  }

  /// Constraints for dialogs on tablet/desktop.
  static BoxConstraints dialogConstraints(
    BuildContext context, {
    double maxWidth = 520,
  }) {
    return BoxConstraints(
      maxWidth: isTabletOrDesktop(context) ? maxWidth : double.infinity,
    );
  }
}

/// Centers [child] within [maxWidth] on tablet and desktop screens while keeping
/// full width on mobile.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1120,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(alignment: alignment, heightFactor: 1, child: content);
  }
}

/// Convenience builder that passes both [ScreenType] and [BoxConstraints].
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    ScreenType screenType,
    BoxConstraints constraints,
  )
  builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenType = ResponsiveLayout.fromWidth(constraints.maxWidth);
        return builder(context, screenType, constraints);
      },
    );
  }
}
