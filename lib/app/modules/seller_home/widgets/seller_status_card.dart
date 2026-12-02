import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/app/modules/seller_home/controllers/seller_home_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Hero money card: today's revenue (the server's number), the day-on-day
/// change only when the server gave a real comparison, and the day's orders
/// and average order. Visitors / conversion are not shown: the backend has no
/// storefront visit tracking (no fake data).
class SellerStatusCard extends StatelessWidget {
  SellerStatusCard({super.key});
  final SellerHomeController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Obx(() {
        final revenue = controller.todayRevenue.value;
        final change = controller.revenueChange.value;
        // "+0.0%" on a day with no revenue is noise, not a comparison.
        final showDelta = change != null && !(change == 0 && revenue == 0);
        return SellerHeroMoneyCard(
          label: "Today's revenue",
          value: revenue,
          format: StoreCurrency.format,
          delta: showDelta ? '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}% vs yesterday' : null,
          deltaUp: showDelta ? change >= 0 : null,
          footer: [
            ('Orders', '${controller.ordersCount.value}'),
            ('Avg order', StoreCurrency.format(controller.avgOrderValue.value)),
          ],
        );
      }),
    );
  }
}
