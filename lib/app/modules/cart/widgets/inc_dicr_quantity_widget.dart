import 'package:book_store_app/utils/cart_limits.dart';
import 'package:book_store_app/app/modules/cart/controllers/cart_controller.dart';
import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IncDicrQuantityWidget extends StatelessWidget {
  final CartItem item;
  IncDicrQuantityWidget({super.key, required this.item});

  final controller = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Digital items are always quantity 1: no +/- (and no update call).
    if (item.isDigital) {
      return Container(
        key: Key('digitalQty_${item.productVariantId}'),
        constraints: const BoxConstraints(minHeight: 44),
        alignment: AlignmentDirectional.centerEnd,
        child: Text('Qty 1 · Digital'.tr, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w700)),
      );
    }
    final canDec = CartLimits.canDecrease(item.quantity);
    final canInc = CartLimits.canIncrease(item.quantity);
    Widget btn(IconData icon, bool enabled, VoidCallback onTap, String tip) => IconButton(
          tooltip: tip,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: EdgeInsets.zero,
          onPressed: enabled ? onTap : null,
          icon: Icon(icon, size: 20, color: enabled ? cs.onSurface : cs.onSurface.withValues(alpha: .3)),
        );
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, canDec, () => controller.decreaseQuantity(item.productId, item.productVariantId), 'Decrease quantity'.tr),
          SizedBox(
            width: 26,
            child: Center(child: Text('${item.quantity}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface))),
          ),
          btn(Icons.add_rounded, canInc, () => controller.increaseQuantity(item.productId, item.productVariantId), 'Increase quantity'.tr),
        ],
      ),
    );
  }
}
