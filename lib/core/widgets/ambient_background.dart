import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/chat_colors.dart';
import 'motion.dart';

/// Slowly drifting, blurred color blobs behind the empty/home screens.
///
/// Cost: one AnimationController, three radial-gradient circles per frame,
/// painted in its own RepaintBoundary with `repaint:` wired to the
/// animation, so nothing else rebuilds. Stops when reduce-motion is on and
/// pauses automatically with TickerMode when offscreen.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, this.child, this.intensity = 1});

  final Widget? child;
  final double intensity;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller
        ..stop()
        ..value = 0.25;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: AmbientPainter(
              animation: _controller,
              colors: ChatColors.of(context).ambientBlobs,
              intensity: widget.intensity,
            ),
          ),
        ),
      ),
      ?widget.child,
    ],
  );
}

class AmbientPainter extends CustomPainter {
  AmbientPainter({
    required this.animation,
    required this.colors,
    this.intensity = 1,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<Color> colors;
  final double intensity;

  // Per-blob orbit parameters: (center x, center y, radius x, radius y,
  // phase, size factor). Different frequencies avoid visible looping.
  static const List<(double, double, double, double, double, double)> _orbits =
      [
        (0.22, 0.18, 0.18, 0.10, 0.0, 0.75),
        (0.82, 0.32, 0.12, 0.16, 2.1, 0.65),
        (0.45, 0.82, 0.20, 0.08, 4.2, 0.80),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    final t = animation.value * 2 * math.pi;
    final shortest = size.shortestSide;

    for (var i = 0; i < _orbits.length; i++) {
      final (cx, cy, rx, ry, phase, factor) = _orbits[i];
      final center = Offset(
        size.width * (cx + rx * math.sin(t * (i + 1) * 0.5 + phase)),
        size.height * (cy + ry * math.cos(t * (i + 1) * 0.35 + phase)),
      );
      final radius = shortest * factor;
      final color = colors[i % colors.length];
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: color.a * intensity),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(AmbientPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.intensity != intensity;
}
