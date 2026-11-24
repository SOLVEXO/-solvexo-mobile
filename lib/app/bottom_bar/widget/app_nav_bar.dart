import 'package:book_store_app/app/bottom_bar/controllers/bottom_navbar_controller.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Buyer tabs on the Luxe floating dock (Home | Browse | Cart | Library |
/// Account) with the cart-count badge. Shell logic is unchanged
/// ([BottomNavController]); the dock keeps the app's own SVG icon set.
class AppNavBar extends StatelessWidget {
  AppNavBar({super.key});

  /// Space screens leave at the end of scrolling content so the last item
  /// is never hidden behind the floating dock (dock 74 + margins + a gap).
  static const double contentBottomInset = 110;

  final BottomNavController controller = Get.put(BottomNavController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.cartController.cartItems.length;
      return LuxeDock(
        index: controller.selectedIndex.value,
        onChanged: controller.changeTab,
        items: [
          LuxeDockItem(svgAsset: AppIcons.home, label: 'Home'.tr),
          LuxeDockItem(svgAsset: AppIcons.searchIcon, label: 'Browse'.tr),
          LuxeDockItem(svgAsset: AppIcons.cartIcon, label: 'Cart'.tr, badge: count),
          LuxeDockItem(svgAsset: AppIcons.ordersIcon, label: 'Library'.tr),
          LuxeDockItem(svgAsset: AppIcons.more, label: 'Account'.tr),
        ],
      );
    });
  }
}
