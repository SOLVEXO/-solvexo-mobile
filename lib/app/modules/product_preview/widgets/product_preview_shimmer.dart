import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductPreviewShimmer extends StatelessWidget {
  const ProductPreviewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      key: const Key('buyerSkeleton'),
      baseColor: Colors.white.withValues(alpha: .08),
      highlightColor: Colors.white.withValues(alpha: .18),
      period: const Duration(milliseconds: 1400),
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.5,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        ),
      ),
    );
  }
}
