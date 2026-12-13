import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'haptics.dart';

abstract final class ClipboardHelper {
  /// Copies [text], gives a light haptic tick and confirms with a snackbar.
  static Future<void> copy(
    BuildContext context,
    String text, {
    String confirmation = 'Copied to clipboard',
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: text));
    Haptics.selection();
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(confirmation),
          duration: const Duration(milliseconds: 1400),
        ),
      );
  }
}
