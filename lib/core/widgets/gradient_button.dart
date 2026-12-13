import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'pressable_scale.dart';

/// Primary call-to-action filled with the accent gradient.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.expand = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final text = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: Colors.white);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: Spacing.xs),
        ],
        Flexible(
          child: Text(label, style: text, overflow: TextOverflow.ellipsis),
        ),
      ],
    );

    return PressableScale(
      enabled: enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.5,
        duration: Durations2.fast,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppPalette.accentGradient,
            borderRadius: Radii.mdAll,
            boxShadow: enabled
                ? Elevations.shadow(
                    Elevations.mid,
                    Theme.of(context).brightness,
                  )
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              borderRadius: Radii.mdAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kMinTouchTarget,
                  minWidth: kMinTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.sm,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
