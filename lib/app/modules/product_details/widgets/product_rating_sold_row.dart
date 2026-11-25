import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/product_details/controller/product_detail_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "★ 4.8 (23) · 120 Sold". The rating shows only with at least one review;
/// the sold count only when it is above zero.
class ProductRatingSoldRow extends StatelessWidget {
  final ProductDetailController controller;
  final ProductModel product;

  const ProductRatingSoldRow({
    super.key,
    required this.controller,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final reviews = controller.reviewStats.value.totalReviews;
      final hasRating = reviews >= 1;
      final hasSold = product.purchaseCount > 0;
      if (!hasRating && !hasSold) return const SizedBox.shrink();
      return Row(
        children: [
          if (hasRating) ...[
            const Icon(Icons.star_rounded, size: 20, color: Luxe.gold),
            const SizedBox(width: 3),
            Text(product.averageRating.toStringAsFixed(1), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(width: 5),
            Text('($reviews ${'reviews'.tr})', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          ],
          if (hasRating && hasSold) Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('·', style: TextStyle(color: cs.onSurfaceVariant))),
          if (hasSold) Text('${product.purchaseCount} ${'Sold'.tr}', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        ],
      );
    });
  }
}
