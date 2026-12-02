import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Serif section heading used throughout the product details screen
/// ("Description", "Reviews", "Related Products").
class ProductSectionTitle extends StatelessWidget {
  final String text;
  final Color? color;

  const ProductSectionTitle(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text.tr,
        style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: color ?? Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}
