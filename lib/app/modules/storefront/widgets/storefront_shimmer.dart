import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Full-screen skeleton shown while the storefront profile is loading —
/// mirrors [StorefrontHeader]'s proportions so the loading → loaded
/// transition doesn't visibly jump. Colours come from the theme.
class StorefrontShimmer extends StatelessWidget {
  const StorefrontShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final page = Theme.of(context).scaffoldBackgroundColor;
    Widget bar({required double width, required double height, double radius = 6}) =>
        Container(width: width, height: height, decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(radius)));
    return Shimmer.fromColors(
      key: const Key('buyerSkeleton'),
      baseColor: cs.outlineVariant.withValues(alpha: .6),
      highlightColor: page,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 226,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                    child: Container(height: 180, width: double.infinity, color: cs.surface),
                  ),
                  PositionedDirectional(
                    bottom: 0,
                    start: 20,
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: page, width: 4)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(width: 170, height: 20),
                  const SizedBox(height: 10),
                  bar(width: 90, height: 22, radius: 20),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: bar(width: double.infinity, height: 54, radius: 16)),
                      const SizedBox(width: 10),
                      Expanded(child: bar(width: double.infinity, height: 54, radius: 16)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  bar(width: double.infinity, height: 46, radius: 16),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Padding(padding: const EdgeInsetsDirectional.symmetric(horizontal: 20), child: bar(width: double.infinity, height: 48, radius: 24)),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.62),
              itemBuilder: (_, __) => bar(width: double.infinity, height: double.infinity, radius: 22),
            ),
          ],
        ),
      ),
    );
  }
}
