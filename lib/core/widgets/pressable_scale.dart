import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'motion.dart';

/// Shrinks its child slightly while pressed. Purely visual: wrap a widget
/// that already handles taps (e.g. a button) — pointer events pass through.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.scale = 0.94,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !reduceMotion(context);
    return Listener(
      onPointerDown: active ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && active ? widget.scale : 1,
        duration: Durations2.fast,
        curve: Curves2.emphasized,
        child: widget.child,
      ),
    );
  }
}
