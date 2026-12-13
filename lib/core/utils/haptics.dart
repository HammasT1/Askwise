import 'dart:async';

import 'package:flutter/services.dart';

/// Fire-and-forget haptics. Never awaited and never throws, so UI flows
/// don't depend on platforms (or tests) that lack a haptics engine.
abstract final class Haptics {
  static void medium() => _run(HapticFeedback.mediumImpact);

  static void selection() => _run(HapticFeedback.selectionClick);

  static void _run(Future<void> Function() effect) {
    unawaited(Future.sync(effect).catchError((Object _) {}));
  }
}
