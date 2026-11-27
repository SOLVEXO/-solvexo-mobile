import 'package:book_store_app/app/modules/seller_products/controllers/seller_products_controller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

class ProductStatusBadge extends StatelessWidget {
  final ProductStatus status;

  const ProductStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      ProductStatus.active => ('Active', LuxeTone.ok),
      ProductStatus.draft => ('Draft', LuxeTone.muted),
      ProductStatus.scheduled => ('Scheduled', LuxeTone.gold),
      ProductStatus.lowStock => ('Low stock', LuxeTone.warn),
      ProductStatus.outOfStock => ('Out of stock', LuxeTone.bad),
      _ => ('All', LuxeTone.muted),
    };
    return LuxeBadge(label, tone: tone);
  }
}
