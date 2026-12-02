import 'package:book_store_app/config/resources/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'base_colors.dart';

/// Material 3 type scale for the premium redesign — built on the same
/// `Inter` font family already used by [AppTextStyles] so legacy and
/// redesigned screens share one typographic voice.
class BaseTypography {
  BaseTypography._();

  static const String fontFamily = AppTextStyles.fontFamily;

  /// Urdu font (docs §3: Noto Nastaliq). Used as the main family when the
  /// app language is Urdu and as a fallback for Urdu glyphs otherwise.
  static const String urduFontFamily = 'NotoNastaliqUrdu';

  /// Optical size match between Nastaliq and Inter.
  static const double urduScale = 0.92;

  // Calm mobile scale (Luxe v2). Weights stay at w600 or lighter; w700+ is
  // reserved for one or two hero figures (e.g. an order total).
  //   screen heading 22/w600  section 17/w600  card title 15/w500
  //   body 14/w400 (1.4)      caption 12/w400  button 15/w600  app bar 17/w600
  static TextStyle _s(
    double size,
    FontWeight weight, {
    double? height,
    Color? color,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: const [urduFontFamily],
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color ?? BaseColors.onSurfaceLight,
    letterSpacing: 0,
  );

  /// Luxe display serif (Fraunces, bundled) for titles and big numbers.
  static const String displayFamily = 'Fraunces';

  static TextStyle _d(double size, {double? height, Color? color}) => TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: const [urduFontFamily],
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: height,
    color: color ?? BaseColors.onSurfaceLight,
    letterSpacing: -0.2,
  );

  static TextStyle displayLarge({Color? color}) =>
      _d(26, height: 1.15, color: color);
  static TextStyle displayMedium({Color? color}) =>
      _d(24, height: 1.15, color: color);

  static TextStyle headlineLarge({Color? color}) =>
      _d(22, height: 1.2, color: color);
  static TextStyle headlineMedium({Color? color}) =>
      _d(22, height: 1.2, color: color);
  static TextStyle headlineSmall({Color? color}) =>
      _s(17, FontWeight.w600, height: 1.3, color: color);

  static TextStyle titleLarge({Color? color}) =>
      _d(17, height: 1.3, color: color);
  static TextStyle titleMedium({Color? color}) =>
      _s(15, FontWeight.w500, height: 1.35, color: color);
  static TextStyle titleSmall({Color? color}) =>
      _s(14, FontWeight.w500, height: 1.35, color: color);

  static TextStyle bodyLarge({Color? color}) =>
      _s(15, FontWeight.w400, height: 1.4, color: color);
  static TextStyle bodyMedium({Color? color}) =>
      _s(14, FontWeight.w400, height: 1.4, color: color);
  static TextStyle bodySmall({Color? color}) =>
      _s(12, FontWeight.w400, height: 1.4, color: color);

  static TextStyle labelLarge({Color? color}) =>
      _s(15, FontWeight.w600, height: 1.2, color: color);
  static TextStyle labelMedium({Color? color}) =>
      _s(12, FontWeight.w500, height: 1.2, color: color);
  static TextStyle labelSmall({Color? color}) =>
      _s(11, FontWeight.w500, height: 1.2, color: color);

  static TextTheme textTheme(Brightness brightness, {bool urdu = false}) {
    final onSurface = brightness == Brightness.dark
        ? BaseColors.onSurfaceDark
        : BaseColors.onSurfaceLight;
    final theme = TextTheme(
      displayLarge: displayLarge(color: onSurface),
      displayMedium: displayMedium(color: onSurface),
      headlineLarge: headlineLarge(color: onSurface),
      headlineMedium: headlineMedium(color: onSurface),
      headlineSmall: headlineSmall(color: onSurface),
      titleLarge: titleLarge(color: onSurface),
      titleMedium: titleMedium(color: onSurface),
      titleSmall: titleSmall(color: onSurface),
      bodyLarge: bodyLarge(color: onSurface),
      bodyMedium: bodyMedium(color: onSurface),
      bodySmall: bodySmall(color: onSurface),
      labelLarge: labelLarge(color: onSurface),
      labelMedium: labelMedium(color: onSurface),
      labelSmall: labelSmall(color: onSurface),
    );
    // Nastaliq sits tall: give it the main family and more line height.
    if (!urdu) return theme;
    // Nastaliq runs visually larger than Inter at the same size, so it is
    // scaled down (0.92) while the line height stays generous.
    TextStyle? u(TextStyle? t) => t?.copyWith(
      fontFamily: urduFontFamily,
      fontSize: (t.fontSize ?? 14) * urduScale,
      height: (t.height ?? 1.3) * 1.3,
    );
    return theme.copyWith(
      displayLarge: u(theme.displayLarge),
      displayMedium: u(theme.displayMedium),
      headlineLarge: u(theme.headlineLarge),
      headlineMedium: u(theme.headlineMedium),
      headlineSmall: u(theme.headlineSmall),
      titleLarge: u(theme.titleLarge),
      titleMedium: u(theme.titleMedium),
      titleSmall: u(theme.titleSmall),
      bodyLarge: u(theme.bodyLarge),
      bodyMedium: u(theme.bodyMedium),
      bodySmall: u(theme.bodySmall),
      labelLarge: u(theme.labelLarge),
      labelMedium: u(theme.labelMedium),
      labelSmall: u(theme.labelSmall),
    );
  }
}
