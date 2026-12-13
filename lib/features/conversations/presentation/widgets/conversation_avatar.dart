import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Gradient avatar whose hue is derived from the conversation id, so each
/// chat is recognisable at a glance. Wrapped in a Hero for list → chat.
class ConversationAvatar extends StatelessWidget {
  const ConversationAvatar({
    super.key,
    required this.id,
    required this.title,
    this.size = 44,
  });

  final String id;
  final String title;
  final double size;

  static String heroTag(String id) => 'conversation-avatar-$id';

  @override
  Widget build(BuildContext context) {
    final hueShift = (id.hashCode % 60) - 30.0;
    Color shift(Color c) {
      final hsl = HSLColor.fromColor(c);
      return hsl.withHue((hsl.hue + hueShift) % 360).toColor();
    }

    final initial = title.trim().isEmpty
        ? null
        : String.fromCharCode(title.trim().runes.first).toUpperCase();

    return Hero(
      tag: heroTag(id),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [shift(AppPalette.indigo), shift(AppPalette.violet)],
          ),
          borderRadius: BorderRadius.circular(size * 0.34),
        ),
        alignment: Alignment.center,
        child: initial == null
            ? Icon(
                Icons.chat_bubble_rounded,
                color: Colors.white,
                size: size * 0.45,
              )
            : Text(
                initial,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.42,
                ),
              ),
      ),
    );
  }
}
