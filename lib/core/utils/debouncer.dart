import 'dart:async';

import 'package:flutter/foundation.dart';

/// Delays an action until calls stop arriving for [duration].
final class Debouncer {
  Debouncer(this.duration);

  final Duration duration;
  Timer? _timer;

  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void cancel() => _timer?.cancel();

  void dispose() => cancel();
}
