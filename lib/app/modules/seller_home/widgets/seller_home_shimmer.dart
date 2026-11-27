import 'package:book_store_app/app/components/skeleton.dart';
import 'package:flutter/material.dart';

/// Dashboard loading state: hero card + a few cards (Luxe skeleton).
class SellerHomeShimmer extends StatelessWidget {
  const SellerHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: Key('listSkeleton'),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(height: 190, width: double.infinity, cornerRadius: 26),
          SizedBox(height: 16),
          Skeleton(height: 120, width: double.infinity, cornerRadius: 22),
          SizedBox(height: 16),
          Skeleton(height: 140, width: double.infinity, cornerRadius: 22),
          SizedBox(height: 16),
          Skeleton(height: 96, width: double.infinity, cornerRadius: 22),
          SizedBox(height: 10),
          Skeleton(height: 96, width: double.infinity, cornerRadius: 22),
        ],
      ),
    );
  }
}
