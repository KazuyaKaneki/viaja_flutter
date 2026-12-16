import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_motion.dart';

/// Safe `Hero` wrapper that disables flight when [tag] is null/empty or when
/// reduced motion (`MediaQuery.disableAnimationsOf`) is enabled.
class ViajaHero extends StatelessWidget {
  final String? tag;
  final Widget child;
  final bool enabled;

  const ViajaHero({
    super.key,
    required this.tag,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cleanTag = tag?.trim();
    if (!enabled ||
        cleanTag == null ||
        cleanTag.isEmpty ||
        !TickerMode.valuesOf(context).enabled ||
        AppMotion.isReducedMotion(context)) {
      return child;
    }
    return Hero(
      tag: cleanTag,
      transitionOnUserGestures: true,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Lightweight GPU-composited staggered list/grid item entrance.
///
/// Caps the stagger delay at [AppMotion.staggerMaxIndex] so long lists never
/// lag, and plays once per state mount so scroll-back stays crisp.
class ViajaStaggeredItem extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration duration;
  final Offset slideBegin;

  const ViajaStaggeredItem({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
    this.slideBegin = const Offset(0, 0.06),
  });

  @override
  State<ViajaStaggeredItem> createState() => _ViajaStaggeredItemState();
}

class _ViajaStaggeredItemState extends State<ViajaStaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOutCubic,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.85, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: widget.slideBegin,
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (AppMotion.isReducedMotion(context) || AppMotion.isTestEnvironment) {
      _controller.value = 1.0;
      return;
    }

    final clampedIndex = widget.index.clamp(0, AppMotion.staggerMaxIndex);
    final delay = AppMotion.staggerStep * clampedIndex;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller.forward();
      });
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
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Coordinated multi-phase screen reveal (background/hero -> title -> actions)
/// driven by a single disposed [AnimationController].
class ViajaCoordinatedReveal extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> progress)
  builder;
  final Duration duration;

  const ViajaCoordinatedReveal({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 520),
  });

  @override
  State<ViajaCoordinatedReveal> createState() => _ViajaCoordinatedRevealState();
}

class _ViajaCoordinatedRevealState extends State<ViajaCoordinatedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.isReducedMotion(context) || AppMotion.isTestEnvironment) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controller);
  }
}
