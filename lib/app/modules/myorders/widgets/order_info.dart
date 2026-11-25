import 'package:book_store_app/app/modules/myorders/controllers/my_orders_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
              const SizedBox(width: 12),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: Text(text, maxLines: 1, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)))),
            ],
          ),
        );
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          row('Order Number:', AppFormat.ltr(item.orderNumber)),
          row('Order Date:', item.formattedDate),
          row('Payment Date:', item.paidAt == null ? '—' : AppFormat.date('d MMM y', item.paidAt!)),
        ],
      ),
    );
  }
}
