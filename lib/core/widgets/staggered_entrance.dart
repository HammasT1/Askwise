import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'motion.dart';

/// Fades and lifts its child in after `index * step`. When [animate] is
/// false the child appears immediately, which lets lists run the entrance
/// once per screen instead of on every rebuild.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.animate = true,
    this.step = const Duration(milliseconds: 45),
    this.maxStaggered = 10,
    this.offset = 14,
  });

  final int index;
  final Widget child;
  final bool animate;
  final Duration step;
  final int maxStaggered;
  final double offset;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    // The stagger delay is the leading part of one controller run (via an
    // Interval), so no timers outlive the widget.
    final delay = widget.step * widget.index.clamp(0, widget.maxStaggered);
    final total = delay + Durations2.slow;
    _controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves2.emphasized,
      ),
    );
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _curve.value,
      child: Transform.translate(
        offset: Offset(0, (1 - _curve.value) * widget.offset),
        child: child,
      ),
    ),
  );
}
