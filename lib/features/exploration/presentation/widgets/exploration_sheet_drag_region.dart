import 'package:flutter/material.dart';

class ExplorationSheetDragRegion extends StatefulWidget {
  const ExplorationSheetDragRegion({
    super.key,
    required this.controller,
    required this.snapSizes,
    this.minSize = 0.0,
    this.maxSize = 1.0,
    this.flingVelocity = 700,
    this.behavior = HitTestBehavior.translucent,
    this.onSnapTarget,
    this.child,
  });

  final DraggableScrollableController controller;
  final List<double> snapSizes;
  final double minSize;
  final double maxSize;
  final double flingVelocity;
  final HitTestBehavior behavior;
  final ValueChanged<double>? onSnapTarget;
  final Widget? child;

  static double resolveSnapTarget({
    required List<double> snapSizes,
    required double startSize,
    required double currentSize,
    double velocity = 0,
    double flingVelocity = 700,
  }) {
    final sizes = [...snapSizes]..sort();
    if (sizes.isEmpty) return currentSize;
    double nearest(Iterable<double> candidates, double fallback) {
      if (candidates.isEmpty) return fallback;
      return candidates.reduce(
        (a, b) =>
            (a - currentSize).abs() <= (b - currentSize).abs() ? a : b,
      );
    }

    if (velocity > flingVelocity) {
      return sizes.lastWhere(
        (s) => s < currentSize - 0.01,
        orElse: () => sizes.first,
      );
    }
    if (velocity < -flingVelocity) {
      return sizes.firstWhere(
        (s) => s > currentSize + 0.01,
        orElse: () => sizes.last,
      );
    }
    if (currentSize < startSize - 0.02) {
      return nearest(sizes.where((s) => s < startSize - 0.01), sizes.first);
    }
    if (currentSize > startSize + 0.02) {
      return nearest(sizes.where((s) => s > startSize + 0.01), sizes.last);
    }
    return nearest(sizes, currentSize);
  }

  @override
  State<ExplorationSheetDragRegion> createState() =>
      _ExplorationSheetDragRegionState();
}

class _ExplorationSheetDragRegionState
    extends State<ExplorationSheetDragRegion> {
  double? _dragStartSize;

  void _handleDragStart(DragStartDetails details) {
    final controller = widget.controller;
    _dragStartSize = controller.isAttached ? controller.size : null;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final controller = widget.controller;
    if (!controller.isAttached) return;
    final delta = controller.pixelsToSize(details.primaryDelta ?? 0);
    final next =
        (controller.size - delta).clamp(widget.minSize, widget.maxSize);
    controller.jumpTo(next);
  }

  void _handleDragEnd(DragEndDetails details) {
    final controller = widget.controller;
    if (!controller.isAttached) {
      _dragStartSize = null;
      return;
    }
    final current = controller.size;
    final start = _dragStartSize ?? current;
    _dragStartSize = null;
    final target = ExplorationSheetDragRegion.resolveSnapTarget(
      snapSizes: widget.snapSizes,
      startSize: start,
      currentSize: current,
      velocity: details.primaryVelocity ?? 0,
      flingVelocity: widget.flingVelocity,
    ).clamp(widget.minSize, widget.maxSize);
    widget.onSnapTarget?.call(target);
    if (!controller.isAttached) return;
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleDragCancel() {
    final controller = widget.controller;
    final start = _dragStartSize;
    _dragStartSize = null;
    if (start == null || !controller.isAttached) return;
    controller.animateTo(
      ExplorationSheetDragRegion.resolveSnapTarget(
        snapSizes: widget.snapSizes,
        startSize: start,
        currentSize: controller.size,
      ).clamp(widget.minSize, widget.maxSize),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onVerticalDragCancel: _handleDragCancel,
      child: widget.child,
    );
  }
}
