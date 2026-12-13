import 'package:flutter/material.dart';

/// Typography scale on top of the platform's system font (Roboto on Android,
/// SF on Apple platforms, Segoe UI on Windows, the system sans on Linux/web).
///
/// TODO(assets): when a brand font is added, set [fontFamily] here and see
/// `lib/core/assets/app_assets.dart`.
abstract final class AppTypography {
  static const String? fontFamily = null;

  static const List<String> monoFallback = [
    'SF Mono',
    'Menlo',
    'Consolas',
    'Roboto Mono',
    'DejaVu Sans Mono',
    'Liberation Mono',
    'monospace',
  ];

  static TextStyle mono(double size, Color color) => TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: monoFallback,
    fontSize: size,
    height: 1.5,
    color: color,
  );

  static TextTheme textTheme(Color ink, Color muted) {
    TextStyle s(double size, FontWeight w, double height, [double ls = 0]) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: ls,
          color: ink,
        );

    return TextTheme(
      displayLarge: s(52, FontWeight.w700, 1.08, -1.2),
      displayMedium: s(42, FontWeight.w700, 1.1, -0.9),
      displaySmall: s(34, FontWeight.w700, 1.15, -0.6),
      headlineLarge: s(30, FontWeight.w700, 1.2, -0.5),
      headlineMedium: s(26, FontWeight.w600, 1.22, -0.3),
      headlineSmall: s(22, FontWeight.w600, 1.25, -0.2),
      titleLarge: s(19, FontWeight.w600, 1.3, -0.1),
      titleMedium: s(16, FontWeight.w600, 1.35),
      titleSmall: s(14, FontWeight.w600, 1.35, 0.1),
      bodyLarge: s(16, FontWeight.w400, 1.55),
      bodyMedium: s(14.5, FontWeight.w400, 1.5),
      bodySmall: s(12.5, FontWeight.w400, 1.4).copyWith(color: muted),
      labelLarge: s(14, FontWeight.w600, 1.2, 0.1),
      labelMedium: s(12.5, FontWeight.w600, 1.2, 0.2),
      labelSmall: s(11, FontWeight.w600, 1.2, 0.4).copyWith(color: muted),
    );
  }
}
