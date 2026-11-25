import 'package:book_store_app/app/modules/myorders/controllers/my_orders_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Order summary: the server's amounts in the order's own currency (the
/// symbol used to be a hard-coded `$` even for PKR orders).
class ProductDetailSummary extends StatelessWidget {
  final int index;
  const ProductDetailSummary({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyOrdersController>();
    final order = controller.filteredOrders[index];
    final cs = Theme.of(context).colorScheme;
    Widget row(String label, double value, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label.tr, style: TextStyle(fontSize: bold ? 16 : 14, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: bold ? cs.onSurface : cs.onSurfaceVariant)),
              Text(Money.format(value, order.currency),
                  style: bold
                      ? TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: cs.onSurface)
                      : TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Summary'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
        const SizedBox(height: 10),
        LuxeSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              row('Sub Total', order.subtotal),
              row('Shipping', order.shippingFee),
              if (order.taxAmount > 0) row('Tax', order.taxAmount),
              Divider(color: cs.outlineVariant),
              row('Total', order.totalAmount, bold: true),
            ],
          ),
        ),
      ],
    );
  }
}
