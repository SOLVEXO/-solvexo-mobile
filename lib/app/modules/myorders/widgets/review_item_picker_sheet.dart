import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:book_store_app/app/modules/myorders/models/my_order_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lets the buyer pick which line item to review when an order has more
/// than one — a single-item order skips this and goes straight to
/// [Routes.reviewsView].
class ReviewItemPickerSheet {
  ReviewItemPickerSheet._();

  static void show(BuildContext context, OrderModel order) {
    final items = order.unreviewedItems;
    if (items.isEmpty) return;

    if (items.length == 1) {
      Get.toNamed(Routes.reviewsView, arguments: {'orderId': order.orderId, 'item': items.first});
      return;
    }

    LuxeSheet.show(
      title: 'Which item would you like to review?',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LuxeSurface(
                child: LuxeListItem(
                  title: item.name,
                  leading: SizedBox(width: 44, height: 44, child: LuxeProductCover(title: item.name, imageUrl: item.image, radius: 12)),
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.reviewsView, arguments: {'orderId': order.orderId, 'item': item});
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
