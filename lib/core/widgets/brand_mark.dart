import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Gradient "spark" logo drawn in code.
///
/// TODO(assets): replace with `AppAssets.logoMark` once the logo exists.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56, this.icon = Icons.auto_awesome});

  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppPalette.accentGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppPalette.violet.withValues(alpha: dark ? 0.45 : 0.30),
            blurRadius: size * 0.45,
            offset: Offset(0, size * 0.12),
            spreadRadius: -size * 0.1,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}
