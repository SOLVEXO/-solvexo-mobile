import 'package:book_store_app/app/modules/myorders/controllers/my_orders_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OrderInfo extends StatelessWidget {
  final int index;
  const OrderInfo({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyOrdersController>();
    final item = controller.filteredOrders[index];
    final cs = Theme.of(context).colorScheme;
    Widget row(String title, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title.tr, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
              Flexible(child: Text(text, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface))),
            ],
          ),
        );
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          row('Order Number:', item.orderNumber),
          row('Order Date:', item.formattedDate),
          row('Payment Date:', item.paidAt == null ? '—' : DateFormat('MMM d, yyyy').format(item.paidAt!)),
        ],
      ),
    );
  }
}
