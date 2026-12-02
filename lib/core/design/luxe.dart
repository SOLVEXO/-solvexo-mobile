import 'package:flutter/material.dart';

/// Edudeen "Luxe" design tokens (docs/DESIGN_SYSTEM.md). Brand colours come
/// from the app icon: navy #144474 and gold #D4AC00.
class Luxe {
  Luxe._();

  static const Color ink = Color(0xFF0A2342);
  static const Color brand = Color(0xFF144474);
  static const Color royal = Color(0xFF1F5A9C);
  static const Color gold = Color(0xFFD4AC00);
  static const Color goldLight = Color(0xFFF3DB6B);
  static const Color goldDeep = Color(0xFF9C7C00);
  static const Color onGold = Color(0xFF2A1C03);
  static const Color ivory = Color(0xFFF7F4EC);
  static const Color midnight = Color(0xFF060F1F);
  static const Color mutedOnDark = Color(0xFF9FB0CC);

  /// Display serif (bundled in assets/app_fonts/fraunces).
  static const String serif = 'Fraunces';

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDeep],
    stops: [0, .5, 1],
  );

  static const LinearGradient inkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D4F8C), ink],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF102B55), Color(0xFF1B4A86), royal],
  );

  /// Backdrop for splash, onboarding and auth screens.
  static const RadialGradient nightBackdrop = RadialGradient(
    center: Alignment(0, -1.1),
    radius: 1.5,
    colors: [Color(0xFF18386C), Color(0xFF0A1A36), midnight],
    stops: [0, .5, 1],
  );

  static List<BoxShadow> shadowSoft(bool dark) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? .55 : .16),
          blurRadius: 36,
          offset: const Offset(0, 16),
          spreadRadius: -16,
        ),
      ];

  static List<BoxShadow> shadowGold = [
    BoxShadow(
      color: gold.withValues(alpha: .6),
      blurRadius: 26,
      offset: const Offset(0, 12),
      spreadRadius: -10,
    ),
  ];

  /// 0..1 progress of [t] between [a] and [b], eased by [curve].
  static double seg(double t, double a, double b, [Curve curve = Curves.linear]) =>
      curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
}
