import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/app/modules/product_details/controller/product_detail_controller.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sticky purchase bar: "Add to cart" and "Buy now". Digital items stay
/// visible but not purchasable (AppFeatures.digitalPurchases). The quantity
/// stepper lives in the page body (see `ProductQtyStepper`).
class ProductDetailsBottomBar extends StatelessWidget {
  final ProductDetailController controller;
  final ProfileController profileController;
  final Size size;

  const ProductDetailsBottomBar({
    super.key,
    required this.controller,
    required this.profileController,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, -8))],
      ),
      padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      child: Obx(() {
        final blocked = AppFeatures.blocksPurchase(controller.product.value?.type);
        if (blocked) {
          // A wrapping notice (the message is long); not a button.
          return Container(
            key: const Key('digitalUnavailable'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(AppFeatures.digitalUnavailableMessage.tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.4, color: cs.onSurfaceVariant)),
          );
        }
        final adding = controller.isAddtoCartLoading.value;
        final inStock = controller.inStock;
        if (!inStock) {
          return LuxeButton(label: 'Out of stock'.tr, style: LuxeButtonStyle.ghost, onPressed: null);
        }
        return Row(
          children: [
            Expanded(
              child: LuxeButton(
                label: (adding ? 'Adding...' : 'Add to cart').tr,
                icon: Icons.shopping_bag_outlined,
                style: LuxeButtonStyle.ghost,
                loading: adding,
                onPressed: adding ? null : () => controller.addToCart(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LuxeButton(
                key: const Key('buyNow'),
                label: 'Buy now'.tr,
                loading: controller.isBuyNowLoading.value,
                onPressed: controller.isBuyNowLoading.value ? null : controller.buyNow,
              ),
            ),
          ],
        );
      }),
    );
  }
}
