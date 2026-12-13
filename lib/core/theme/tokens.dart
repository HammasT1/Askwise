import 'package:flutter/material.dart';

/// Raw palette. Widgets should read colors from the theme (ColorScheme or
/// [ChatColors]); only theme construction reads this class directly.
abstract final class AppPalette {
  // Brand: "Aurora" indigo → violet. Both stops keep ≥ 5:1 contrast with
  // white text so the gradient is safe behind user-bubble copy.
  static const Color indigo = Color(0xFF5B4BEA);
  static const Color violet = Color(0xFF9333EA);
  static const Color cyan = Color(0xFF22B8CF);
  static const Color rose = Color(0xFFE64980);

  static const Color seed = indigo;

  // Light neutrals (cool, slightly blue-tinted).
  static const Color lightBackground = Color(0xFFF6F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF0F0F7);
  static const Color lightSurfaceHigh = Color(0xFFE8E8F2);
  static const Color lightOutline = Color(0xFFDADAE6);
  static const Color lightInk = Color(0xFF15151F);
  static const Color lightInkMuted = Color(0xFF5D5D72);

  // Dark neutrals (deep navy-charcoal, not pure black).
  static const Color darkBackground = Color(0xFF0B0B12);
  static const Color darkSurface = Color(0xFF13131C);
  static const Color darkSurfaceLow = Color(0xFF181823);
  static const Color darkSurfaceHigh = Color(0xFF20202D);
  static const Color darkOutline = Color(0xFF2C2C3C);
  static const Color darkInk = Color(0xFFEDEDF7);
  static const Color darkInkMuted = Color(0xFFA0A0B8);

  static const Color success = Color(0xFF2F9E44);
  static const Color warning = Color(0xFFE8590C);

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, violet],
  );
}

/// 8-pt spacing scale (with 4-pt half step).
abstract final class Spacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

abstract final class Radii {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Elevation levels and matching soft shadows. Shadows are tinted with the
/// brand color in light mode and nearly invisible in dark mode, where depth
/// comes from surface tone instead.
abstract final class Elevations {
  static const double none = 0;
  static const double low = 1;
  static const double mid = 3;
  static const double high = 6;

  static List<BoxShadow> shadow(double level, Brightness brightness) {
    if (level <= 0) return const [];
    final dark = brightness == Brightness.dark;
    final color = dark
        ? Colors.black.withValues(alpha: 0.35)
        : AppPalette.indigo.withValues(alpha: 0.10);
    return [
      BoxShadow(
        color: color,
        blurRadius: 4 * level,
        spreadRadius: -level / 2,
        offset: Offset(0, level * 1.5),
      ),
    ];
  }
}

abstract final class Durations2 {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration page = Duration(milliseconds: 320);
}

abstract final class Curves2 {
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// Minimum interactive size required by accessibility guidelines.
const double kMinTouchTarget = 48;
