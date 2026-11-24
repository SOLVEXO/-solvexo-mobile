import 'dart:math' as math;

import 'package:book_store_app/app/modules/splash_screen/controllers/splash_screen_controller.dart';
import 'package:book_store_app/core/design/edudeen_logo.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Animated Luxe splash. The 5.2 s timeline matches the navigation delay in
/// [SplashScreenController]: logo tile pops and its outline draws in, a gold
/// halo spins, rings pulse outward, the wordmark rises letter by letter, then
/// the tagline and a loading bar finish. Sparks float up behind it all.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 5200);
  static const _word = 'EDUDEEN';

  late final AnimationController _c = AnimationController(vsync: this, duration: _total)..forward();
  late final List<_Spark> _sparks = () {
    final r = math.Random(7);
    return List.generate(
      26,
      (_) => _Spark(r.nextDouble(), r.nextDouble(), 1 + r.nextDouble() * 1.4, 1.2 + r.nextDouble() * 2.4),
    );
  }();

  @override
  void initState() {
    super.initState();
    // The binding registers the controller lazily; creating it here starts
    // its navigation timer (onboarding / home / seller by saved session).
    Get.find<SplashScreenController>();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Luxe.midnight,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            final cy = h * .41;
            final pop = Luxe.seg(t, .03, .27, Curves.easeOutBack);
            final popEase = Luxe.seg(t, .03, .27, Curves.easeOut);
            final tagline = Luxe.seg(t, .46, .58, Curves.easeOut);
            return Semantics(
              label: 'Edudeen',
              child: Stack(
                children: [
                  const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: Luxe.nightBackdrop))),
                  Positioned.fill(child: CustomPaint(painter: _SparkPainter(t, _sparks))),
                  // Aura
                  Positioned(
                    left: w / 2 - 230,
                    top: cy - 230,
                    child: Opacity(
                      opacity: Luxe.seg(t, 0, .3),
                      child: Container(
                        width: 460,
                        height: 460,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [
                            Luxe.gold.withValues(alpha: .32),
                            Luxe.gold.withValues(alpha: .1),
                            Luxe.gold.withValues(alpha: 0),
                          ], stops: const [0, .38, .68]),
                        ),
                      ),
                    ),
                  ),
                  // Pulse rings
                  Positioned.fill(child: CustomPaint(painter: _RingPainter(t, Offset(w / 2, cy)))),
                  // Spinning halo
                  Positioned(
                    left: w / 2 - 107,
                    top: cy - 107,
                    child: Opacity(
                      opacity: Luxe.seg(t, .06, .2),
                      child: Transform.rotate(
                        angle: t * math.pi * 2 * 1.6,
                        child: const SizedBox(width: 214, height: 214, child: CustomPaint(painter: _HaloPainter())),
                      ),
                    ),
                  ),
                  // Logo tile
                  Positioned(
                    left: w / 2 - 66,
                    top: cy - 66,
                    child: Opacity(
                      opacity: popEase,
                      child: Transform.rotate(
                        angle: (1 - popEase) * -.35,
                        child: Transform.scale(
                          scale: pop.clamp(0.0, 1.2),
                          child: EdudeenLogoTile(size: 132, radius: 40, progress: Luxe.seg(t, .08, .42, Curves.easeInOut)),
                        ),
                      ),
                    ),
                  ),
                  // Wordmark
                  Positioned(
                    left: 0,
                    right: 0,
                    top: cy + 98,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      textDirection: TextDirection.ltr,
                      children: [
                        for (var i = 0; i < _word.length; i++)
                          Builder(builder: (_) {
                            final p = Luxe.seg(t, .28 + i * .018, .42 + i * .018, Curves.easeOutCubic);
                            return Opacity(
                              opacity: p,
                              child: Transform.translate(
                                offset: Offset(0, 24 * (1 - p)),
                                child: Text(
                                  _word[i],
                                  style: const TextStyle(
                                    fontFamily: Luxe.serif,
                                    fontSize: 46,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 5,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  // Tagline
                  Positioned(
                    left: 0,
                    right: 0,
                    top: cy + 168,
                    child: Opacity(
                      opacity: tagline,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - tagline)),
                        child: Text(
                          'Knowledge · Beautifully Delivered'.tr.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Luxe.goldLight, fontSize: 11, letterSpacing: 3.6, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  // Loader
                  Positioned(
                    left: 90,
                    right: 90,
                    bottom: 96,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        height: 3,
                        color: Colors.white.withValues(alpha: .12),
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: Luxe.seg(t, .08, .98, Curves.easeInOut),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Luxe.goldDeep, Luxe.goldLight]),
                              boxShadow: [BoxShadow(color: Luxe.gold.withValues(alpha: .8), blurRadius: 12)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          });
        },
      ),
    );
  }
}

class _Spark {
  _Spark(this.x, this.phase, this.speed, this.r);
  final double x, phase, speed, r;
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.t, this.sparks);
  final double t;
  final List<_Spark> sparks;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in sparks) {
      final p = (t * s.speed + s.phase) % 1.0;
      final alpha = math.sin(p * math.pi).clamp(0.0, 1.0) * .9;
      final dx = size.width * s.x + math.sin(p * math.pi * 3 + s.phase * 6) * 8;
      final dy = size.height * (1.02 - p * .72);
      canvas.drawCircle(Offset(dx, dy), s.r, Paint()..color = Luxe.goldLight.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.t != t;
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, this.center);
  final double t;
  final Offset center;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < .08) return;
    for (var k = 0; k < 3; k++) {
      final ph = (t * 5.2 / 3.2 - k * .34) % 1.0;
      final radius = 60 + 260 * ph;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Luxe.gold.withValues(alpha: (1 - ph) * .45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawCircle(
      rect.center,
      size.width / 2 - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0x00F3DB6B), Luxe.goldLight, Luxe.gold],
          stops: [0, .85, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) => false;
}
