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
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Durations2.slow,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves2.emphasized,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.animate) {
      _controller.value = 1;
      return;
    }
    final delay = widget.step * widget.index.clamp(0, widget.maxStaggered);
    Future<void>.delayed(delay, () {
      if (mounted) _controller.forward();
    });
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
