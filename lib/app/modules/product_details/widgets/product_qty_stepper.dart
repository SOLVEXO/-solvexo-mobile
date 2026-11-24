import 'package:book_store_app/app/modules/product_details/controller/product_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Quantity stepper for physical products (digital items are always 1, so
/// the stepper is hidden for them). Bound to `controller.productQty`.
class ProductQtyStepper extends StatelessWidget {
  const ProductQtyStepper({super.key, required this.controller});
  final ProductDetailController controller;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      if (controller.product.value?.isDigital ?? false) return const SizedBox.shrink();
      return Row(
        children: [
          Text('Quantity'.tr, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Decrease quantity'.tr,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: controller.decreaseQty,
                  icon: Icon(Icons.remove_rounded, color: cs.onSurface),
                ),
                SizedBox(
                  width: 32,
                  child: Center(child: Text(controller.productQty.value.toString(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface))),
                ),
                IconButton(
                  tooltip: 'Increase quantity'.tr,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: controller.increaseQty,
                  icon: Icon(Icons.add_rounded, color: cs.onSurface),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
