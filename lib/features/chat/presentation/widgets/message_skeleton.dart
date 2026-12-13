import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/skeleton.dart';

/// Placeholder bubbles while a conversation loads.
class MessageSkeleton extends StatelessWidget {
  const MessageSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: ListView(
      key: const ValueKey('message-skeleton'),
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Spacing.md),
      children: const [
        _Bubble(user: true, lines: [0.45]),
        _Bubble(user: false, lines: [0.9, 0.8, 0.55]),
        _Bubble(user: true, lines: [0.6, 0.3]),
        _Bubble(user: false, lines: [0.85, 0.7]),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.user, required this.lines});

  final bool user;
  final List<double> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
    child: LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: user
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          for (final f in lines) ...[
            SkeletonBox(width: constraints.maxWidth * f * 0.85, height: 14),
            const SizedBox(height: Spacing.xs),
          ],
        ],
      ),
    ),
  );
}
