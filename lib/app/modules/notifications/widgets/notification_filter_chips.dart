import 'package:book_store_app/app/modules/notifications/controllers/notifications_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

const _kFilters = [
  ('all', 'All'),
  ('order', 'Orders'),
  ('message', 'Messages'),
  ('promo', 'Promos'),
  ('system', 'System'),
];

class NotificationFilterChips extends StatelessWidget {
  final NotificationsController controller;
  const NotificationFilterChips({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.selectedFilter.value;
      return SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          itemCount: _kFilters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final (key, label) = _kFilters[i];
            return LuxeChip(label: label.tr, selected: current == key, onTap: () => controller.setFilter(key));
          },
        ),
      );
    });
  }
}
