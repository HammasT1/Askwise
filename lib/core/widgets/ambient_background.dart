import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/chat_colors.dart';
import 'motion.dart';

/// Slowly drifting, blurred color blobs behind the empty/home screens.
///
/// Kept deliberately cheap:
/// * the blobs move slowly (one 24 s cycle), so the phase advances ~15
///   times per second from a timer instead of every vsync; frames are only
///   produced when it changes, and scrolling or other animations still run
///   at the display's full rate;
/// * painting happens in its own RepaintBoundary driven by a listenable,
///   so nothing else rebuilds or repaints;
/// * it stops offscreen (TickerMode) and when reduce-motion is on.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, this.child, this.intensity = 1});

  final Widget? child;
  final double intensity;

  static const Duration cycle = Duration(seconds: 24);
  static const Duration frameInterval = Duration(milliseconds: 66);

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground> {
  final ValueNotifier<double> _phase = ValueNotifier(0.25);
  final Stopwatch _clock = Stopwatch();
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        TickerMode.valuesOf(context).enabled && !reduceMotion(context);
    if (animate && _timer == null) {
      _clock.start();
      _timer = Timer.periodic(AmbientBackground.frameInterval, (_) {
        _phase.value =
            0.25 +
            _clock.elapsedMicroseconds / AmbientBackground.cycle.inMicroseconds;
      });
    } else if (!animate) {
      _clock.stop();
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phase.dispose();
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
              animation: _phase,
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

  /// Cycle phase; whole numbers are full cycles.
  final ValueListenable<double> animation;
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
