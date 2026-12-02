import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class OrdersEmptyState extends StatelessWidget {
  const OrdersEmptyState({super.key});

  @override
  Widget build(BuildContext context) => const EmptyMessage(
        icon: Icons.receipt_long_outlined,
        title: 'No orders found',
        body: 'Orders will appear here once received',
      );
}
