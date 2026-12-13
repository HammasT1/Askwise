import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/chat_colors.dart';
import 'motion.dart';

/// Frosted-glass surface: backdrop blur plus a translucent tint and hairline
/// border.
///
/// Blur is the most expensive effect in the app, so it falls back to a
/// near-opaque tint when [GlassSettings.enabled] is false, when the user
/// requests reduced motion / high contrast (both suggest a less busy UI),
/// or when [blur] is false.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.padding,
    this.blur = true,
    this.border = true,
    this.borderSides = const {
      AxisDirection.up,
      AxisDirection.down,
      AxisDirection.left,
      AxisDirection.right,
    },
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool blur;
  final bool border;

  /// Which edges get the hairline border (e.g. only `down` for an app bar).
  final Set<AxisDirection> borderSides;

  @override
  Widget build(BuildContext context) {
    final colors = ChatColors.of(context);
    final useBlur =
        blur &&
        GlassSettings.of(context) &&
        !reduceMotion(context) &&
        !MediaQuery.highContrastOf(context);

    final tint = useBlur
        ? colors.glassTint
        : Color.alphaBlend(
            colors.glassTint,
            Theme.of(context).colorScheme.surface,
          ).withValues(alpha: 0.97);

    final hairline = BorderSide(color: colors.glassBorder, width: 0.8);
    BorderSide side(AxisDirection d) =>
        border && borderSides.contains(d) ? hairline : BorderSide.none;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: tint,
        borderRadius: borderRadius,
        border: borderRadius == BorderRadius.zero
            ? Border(
                top: side(AxisDirection.up),
                bottom: side(AxisDirection.down),
                left: side(AxisDirection.left),
                right: side(AxisDirection.right),
              )
            : (border ? Border.fromBorderSide(hairline) : null),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );

    if (useBlur) {
      content = BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: colors.glassBlurSigma,
          sigmaY: colors.glassBlurSigma,
        ),
        child: content,
      );
    }
    return ClipRRect(borderRadius: borderRadius, child: content);
  }
}

/// App-wide switch for backdrop blur. Disabled in widget tests and can be
/// turned off for low-end devices.
class GlassSettings extends InheritedWidget {
  const GlassSettings({super.key, required this.enabled, required super.child});

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassSettings>()?.enabled ??
      true;

  @override
  bool updateShouldNotify(GlassSettings oldWidget) =>
      enabled != oldWidget.enabled;
}
