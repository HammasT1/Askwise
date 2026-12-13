import 'package:flutter/widgets.dart';

/// Whether the user asked the platform to reduce motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;
