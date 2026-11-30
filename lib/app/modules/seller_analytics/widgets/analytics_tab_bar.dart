import 'package:book_store_app/app/modules/seller_analytics/controllers/seller_analytics_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsTabBar extends StatelessWidget {
  final SellerAnalyticsController controller;
  const AnalyticsTabBar({super.key, required this.controller});

  static const _labels = {
    AnalyticsTab.overview: 'Overview',
    AnalyticsTab.products: 'Products',
    AnalyticsTab.customers: 'Customers',
    AnalyticsTab.inventory: 'Inventory',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() => SellerFilterChipRow<AnalyticsTab>(
          values: AnalyticsTab.values,
          selected: controller.tab.value,
          labelOf: (t) => _labels[t] ?? t.name,
          onSelected: controller.changeTab,
        ));
  }
}
