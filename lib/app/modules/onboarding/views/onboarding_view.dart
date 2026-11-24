import 'dart:math' as math;

import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/onboarding_slide_model.dart';
import 'package:book_store_app/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:book_store_app/core/design/edudeen_logo.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Luxe onboarding: night backdrop, frosted-white logo chip, orbiting rings
/// around each admin-managed slide image, animated dots and a gold CTA.
/// Slides still come from `GET /api/onboarding-slides` (Admin → App slides).
class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<OnboardingController>();
    return Scaffold(
      backgroundColor: Luxe.midnight,
      body: LuxeNightBackdrop(
        child: SafeArea(
          child: Obx(() {
            if (c.isLoading.value) {
              return const Center(child: CircularProgressIndicator(color: Luxe.gold));
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      const EdudeenLogoTile(size: 48, radius: 16, translucent: true),
                      const Spacer(),
                      TextButton(
                        onPressed: c.skip,
                        child: Text(
                          'Skip'.tr.toUpperCase(),
                          style: const TextStyle(color: Luxe.mutedOnDark, fontWeight: FontWeight.w800, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: c.pageController,
                    onPageChanged: c.onPageChanged,
                    itemCount: c.slides.length,
                    itemBuilder: (_, i) => _Slide(slide: c.slides[i]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < c.slides.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              margin: const EdgeInsets.symmetric(horizontal: 3.5),
                              width: i == c.currentPage.value ? 26 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == c.currentPage.value ? Luxe.gold : Colors.white.withValues(alpha: .25),
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      LuxeButton(
                        label: (c.isLastPage ? 'Get started' : 'Next').tr,
                        trailing: Icons.chevron_right_rounded,
                        onPressed: c.next,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.slide});
  final OnboardingSlideModel slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _OrbitArt(imageUrl: slide.imageUrl),
          const SizedBox(height: 30),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: Luxe.serif, fontSize: 32, height: 1.1, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            slide.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 14.5, height: 1.6),
          ),
        ],
      ),
    );
  }
}

/// Slide image inside two slowly counter-rotating dashed rings.
class _OrbitArt extends StatefulWidget {
  const _OrbitArt({required this.imageUrl});
  final String imageUrl;

  @override
  State<_OrbitArt> createState() => _OrbitArtState();
}

class _OrbitArtState extends State<_OrbitArt> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(angle: _c.value * math.pi * 2, child: const CustomPaint(size: Size(250, 250), painter: _DashedRing(Luxe.gold, 124))),
            Transform.rotate(angle: -_c.value * math.pi * 2 * 1.4, child: CustomPaint(size: const Size(250, 250), painter: _DashedRing(Luxe.royal.withValues(alpha: .9), 96))),
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Luxe.goldGradient,
                boxShadow: [BoxShadow(color: Luxe.gold.withValues(alpha: .5), blurRadius: 60)],
              ),
              padding: const EdgeInsets.all(4),
              child: ClipOval(
                child: widget.imageUrl.isEmpty
                    ? const ColoredBox(color: Luxe.ink, child: Center(child: EdudeenLogo(size: 84)))
                    : CommonImageView(url: widget.imageUrl, width: 142, height: 142, fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRing extends CustomPainter {
  const _DashedRing(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: .45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const dashes = 64;
    for (var i = 0; i < dashes; i++) {
      final a = i / dashes * math.pi * 2;
      canvas.drawArc(Rect.fromCircle(center: size.center(Offset.zero), radius: radius), a, math.pi * 2 / dashes * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRing old) => old.color != color || old.radius != radius;
}
