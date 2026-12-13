import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/tokens.dart';

/// Material "shared axis (X)": incoming page slides in slightly and fades
/// while the outgoing page slides out the other way.
CustomTransitionPage<void> sharedAxisPage({
  required LocalKey key,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: key,
  child: child,
  transitionDuration: Durations2.page,
  reverseTransitionDuration: Durations2.page,
  transitionsBuilder: (context, animation, secondary, child) {
    final inCurve = CurvedAnimation(
      parent: animation,
      curve: Curves2.emphasized,
      reverseCurve: Curves2.emphasized.flipped,
    );
    final outCurve = CurvedAnimation(
      parent: secondary,
      curve: Curves2.emphasized,
    );
    return SlideTransition(
      position: Tween(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(inCurve),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0.3, 1),
        ),
        child: SlideTransition(
          position: Tween(
            begin: Offset.zero,
            end: const Offset(-0.08, 0),
          ).animate(outCurve),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0).animate(
              CurvedAnimation(parent: secondary, curve: const Interval(0, 0.3)),
            ),
            child: child,
          ),
        ),
      ),
    );
  },
);

/// Material "fade through": outgoing fades out, incoming fades in while
/// scaling up from 92%.
CustomTransitionPage<void> fadeThroughPage({
  required LocalKey key,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: key,
  child: child,
  transitionDuration: Durations2.medium,
  transitionsBuilder: (context, animation, secondary, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: const Interval(0.35, 1)),
    child: ScaleTransition(
      scale: Tween<double>(
        begin: 0.96,
        end: 1,
      ).animate(CurvedAnimation(parent: animation, curve: Curves2.emphasized)),
      child: child,
    ),
  ),
);

/// Branch container for the tab shell that cross-fades between tabs with a
/// fade-through. Inactive branches stay mounted (state preserved) but are
/// offstage with tickers muted.
class FadeThroughBranches extends StatefulWidget {
  const FadeThroughBranches({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadeThroughBranches> createState() => _FadeThroughBranchesState();
}

class _FadeThroughBranchesState extends State<FadeThroughBranches>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Durations2.medium,
    value: 1,
  );
  int? _previous;

  @override
  void didUpdateWidget(FadeThroughBranches oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previous = oldWidget.currentIndex;
      _controller.forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _previous = null);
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++) _branch(i, t),
          ],
        );
      },
    );
  }

  Widget _branch(int index, double t) {
    final isCurrent = index == widget.currentIndex;
    final isPrevious = index == _previous;
    final visible = isCurrent || isPrevious;

    double opacity = 0;
    double scale = 1;
    if (isCurrent) {
      final p = Curves2.emphasized.transform(((t - 0.35) / 0.65).clamp(0, 1));
      opacity = _previous == null ? 1 : p;
      scale = _previous == null ? 1 : 0.96 + 0.04 * p;
    } else if (isPrevious) {
      opacity = 1 - (t / 0.35).clamp(0, 1);
    }

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(scale: scale, child: widget.children[index]),
          ),
        ),
      ),
    );
  }
}
