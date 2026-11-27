import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/app/modules/seller_home/controllers/seller_home_controller.dart';
import 'package:book_store_app/app/modules/seller_orders/controllers/seller_orders_controller.dart';
import 'package:book_store_app/app/modules/seller_orders/widgets/order_status_badge.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomRecentOrders extends StatelessWidget {
  CustomRecentOrders({super.key});
  final SellerHomeController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) return const _RecentOrdersShimmer();
      final orders = controller.recentOrders.toList();
      if (orders.isEmpty) return const _EmptyOrders();
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _OrderCard(order: orders[i]),
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  final SellerOrder order;
  const _OrderCard({required this.order});

  String get _itemsSummary {
    final items = order.items;
    if (items.isEmpty) return order.primaryProductName;
    if (items.length == 1) return items.first.productName;
    return '${items.first.productName} +${items.length - 1} more';
  }

  @override
  Widget build(BuildContext context) {
    final (label, tone) = OrderStatusBadge.resolve(order.status);
    return SellerOrderCard(
      orderNumber: order.orderNumber,
      statusLabel: label,
      statusTone: tone,
      title: _itemsSummary,
      meta: order.customerName,
      amountText: StoreCurrency.format(order.amount),
      date: order.date,
      onTap: () => Get.toNamed(Routes.sellerOrderDetail, arguments: order),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: cs.outlineVariant.withValues(alpha: .7))),
        child: Column(children: [
          Icon(Icons.receipt_long_outlined, size: 36, color: cs.onSurfaceVariant),
          const SizedBox(height: 10),
          Text('No orders yet', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

class _RecentOrdersShimmer extends StatelessWidget {
  const _RecentOrdersShimmer();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: [
          Skeleton(height: 96, width: double.infinity, cornerRadius: 22),
          SizedBox(height: 10),
          Skeleton(height: 96, width: double.infinity, cornerRadius: 22),
        ]),
      );
}
