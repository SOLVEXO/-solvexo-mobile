import 'dart:ui';

import 'package:book_store_app/core/design/edudeen_logo_paths.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

/// The Edudeen mark, drawn as vector paths.
///
/// [progress] 0..1 plays the "draw-in" used on the splash: outlines are
/// traced first, then the fills fade in. At 1 it is a plain filled logo.
/// [mono] paints it in one colour (for dark chips or watermarks).
class EdudeenLogo extends StatelessWidget {
  const EdudeenLogo({super.key, this.size = 64, this.progress = 1, this.mono, this.semanticLabel = 'Edudeen'});

  final double size;
  final double progress;
  final Color? mono;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _LogoPainter(progress, mono)),
      ),
    );
  }
}

/// White rounded "app icon" tile with the logo inside: the way the logo
/// appears on dark screens (splash, onboarding, auth).
class EdudeenLogoTile extends StatelessWidget {
  const EdudeenLogoTile({super.key, this.size = 84, this.radius, this.progress = 1, this.translucent = false});

  final double size;
  final double? radius;
  final double progress;

  /// Frosted white box (used behind the small logo on onboarding).
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * .3;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: translucent
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFF3EFE4)],
              ),
        color: translucent ? Colors.white.withValues(alpha: .82) : null,
        border: translucent ? Border.all(color: Colors.white.withValues(alpha: .55)) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .5),
            blurRadius: size * .4,
            offset: Offset(0, size * .2),
            spreadRadius: -size * .18,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: EdudeenLogo(size: size * .68, progress: progress),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.progress, this.mono);

  final double progress;
  final Color? mono;

  static final List<Path> _navy = buildNavyLogoPaths();
  static final List<Path> _gold = buildGoldLogoPaths();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / kLogoWidth) < (size.height / kLogoHeight)
        ? size.width / kLogoWidth
        : size.height / kLogoHeight;
    canvas.save();
    canvas.translate(
      (size.width - kLogoWidth * scale) / 2 - kLogoMinX * scale,
      (size.height - kLogoHeight * scale) / 2 - kLogoMinY * scale,
    );
    canvas.scale(scale);

    final navy = mono ?? const Color(0xFF144474);
    final gold = mono ?? Luxe.gold;
    final all = <(Path, Color, int)>[
      for (var i = 0; i < _navy.length; i++) (_navy[i], navy, i),
      for (var i = 0; i < _gold.length; i++) (_gold[i], gold, _navy.length + i),
    ];

    if (progress >= 1) {
      for (final (path, color, _) in all) {
        canvas.drawPath(path, Paint()..color = color..isAntiAlias = true);
      }
    } else {
      final fillT = ((progress - .55) / .45).clamp(0.0, 1.0);
      for (final (path, color, i) in all) {
        final start = i * .06;
        final strokeT = ((progress - start) / .6).clamp(0.0, 1.0);
        if (fillT > 0) {
          canvas.drawPath(path, Paint()..color = color.withValues(alpha: fillT));
        }
        if (strokeT > 0 && fillT < 1) {
          final stroke = Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round;
          for (final m in path.computeMetrics()) {
            canvas.drawPath(m.extractPath(0, m.length * strokeT), stroke);
          }
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.progress != progress || old.mono != mono;
}
