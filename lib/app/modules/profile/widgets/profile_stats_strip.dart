import 'package:book_store_app/app/modules/address/controllers/address_controller.dart';
import 'package:book_store_app/app/modules/myorders/controllers/my_orders_controller.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Orders | Wishlist | Addresses counts (plain counts, so they count up).
class ProfileStatsStrip extends StatelessWidget {
  final ProfileController controller;
  const ProfileStatsStrip({super.key, required this.controller});

  // Hoisted out of the Obx builder: a bare `Get.put` there replaced the
  // shared, live controller on every reactive rebuild.
  AddressController get _addressController {
    if (!Get.isRegistered<AddressController>()) Get.put(AddressController());
    return Get.find<AddressController>();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final addressController = _addressController;
    return Obx(() {
      final user = controller.user.value;
      final style = TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface);
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        child: LuxeSurface(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: IntrinsicHeight(
            child: Row(
              children: [
                _Cell(value: LuxeCountUp(user != null ? Get.put(MyOrdersController()).orders.length : 0, style: style), label: 'Orders'.tr),
                VerticalDivider(color: cs.outlineVariant, width: 1),
                _Cell(value: LuxeCountUp(Get.put(WishlistController()).count, style: style), label: 'Wishlist'.tr),
                VerticalDivider(color: cs.outlineVariant, width: 1),
                _Cell(value: LuxeCountUp(addressController.addresses.length, style: style), label: 'Addresses'.tr),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Cell extends StatelessWidget {
  final Widget value;
  final String label;
  const _Cell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        value,
        const SizedBox(height: 2),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}
