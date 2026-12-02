import 'package:book_store_app/app/modules/seller_orders/controllers/seller_orders_controller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

/// Order status pill (Luxe badge). Same statuses and labels as before.
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge({super.key, required this.status});

  static (String, LuxeTone) resolve(OrderStatus status) => switch (status) {
        OrderStatus.pending => ('Pending', LuxeTone.warn),
        OrderStatus.processing => ('Processing', LuxeTone.blue),
        OrderStatus.shipped => ('Shipped', LuxeTone.gold),
        OrderStatus.delivered => ('Delivered', LuxeTone.ok),
        OrderStatus.completed => ('Completed', LuxeTone.ok),
        OrderStatus.cancelled => ('Cancelled', LuxeTone.muted),
        OrderStatus.refunded => ('Refunded', LuxeTone.bad),
        _ => ('All', LuxeTone.muted),
      };

  @override
  Widget build(BuildContext context) {
    final (label, tone) = resolve(status);
    return LuxeBadge(label, tone: tone);
  }
}
