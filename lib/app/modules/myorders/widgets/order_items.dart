import 'package:book_store_app/app/modules/myorders/controllers/my_orders_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderItems extends StatelessWidget {
  final int index;
  const OrderItems({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyOrdersController>();
    final order = controller.filteredOrders[index];
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Order'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: cs.onSurface)),
        const SizedBox(height: 10),
        LuxeSurface(
          child: Column(
            children: [
              for (var i = 0; i < order.allItems.length; i++) ...[
                _line(context, controller, order, order.allItems[i]),
                if (i < order.allItems.length - 1) Divider(height: 1, color: cs.outlineVariant),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _line(BuildContext context, MyOrdersController controller, dynamic order, dynamic it) {
    final cs = Theme.of(context).colorScheme;
    final isDigital = it.type == 'digital';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 54, height: 70, child: LuxeProductCover(title: it.name, imageUrl: it.image, style: 'book', radius: 10)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(it.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, height: 1.25, fontWeight: FontWeight.w700, color: cs.onSurface)),
                    if (it.sellerName?.isNotEmpty == true)
                      Row(children: [
                        Flexible(child: Text('${'by'.tr} ${it.sellerName!}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant))),
                        if (it.sellerVerified) ...[const SizedBox(width: 3), const Icon(Icons.verified_rounded, color: Luxe.royal, size: 12)],
                      ]),
                    const SizedBox(height: 4),
                    LuxeBadge('${'Qty'.tr} ${it.quantity}', tone: LuxeTone.muted),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(Money.format(it.price, order.currency), style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
            ],
          ),
          if (isDigital && order.isPaid)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Obx(() {
                  final downloading = controller.isDownloading(it.itemId);
                  return LuxeButton(
                    label: (downloading ? 'Preparing...' : 'Download').tr,
                    icon: Icons.download_rounded,
                    style: LuxeButtonStyle.ghost,
                    height: 46,
                    expand: false,
                    loading: downloading,
                    onPressed: downloading ? null : () => controller.downloadDigitalItem(order.orderId, it),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
