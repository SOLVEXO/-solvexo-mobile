import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/product_details/controller/product_detail_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Selected-variant price (with optional struck-through compare-at price)
/// plus an in-stock / out-of-stock badge. Prices are the server's numbers,
/// only formatted here.
class ProductPriceStockRow extends StatelessWidget {
  final ProductDetailController controller;
  const ProductPriceStockRow({super.key, required this.controller});

  CurrencyController get _currencyController {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currencyController = _currencyController;
    return Obx(
      () => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 6,
        children: [
          Text(
            currencyController.format(controller.displayPrice, controller.displayCurrency),
            style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.1, fontWeight: FontWeight.w600, color: cs.onSurface),
          ),
          if (controller.hasDiscount)
            Text(
              currencyController.format(controller.displayCompareAtPrice!, controller.displayCurrency),
              style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant, decoration: TextDecoration.lineThrough),
            ),
          LuxeBadge(
            !controller.inStock
                ? 'Out of stock'.tr
                : (controller.product.value?.isDigital ?? false) || (controller.selectedVariant.value?.isUnlimited ?? false)
                    ? 'In stock'.tr
                    : '${'In stock'.tr} (${controller.displayStock})',
            tone: controller.inStock ? LuxeTone.ok : LuxeTone.bad,
            icon: controller.inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
          ),
        ],
      ),
    );
  }
}
