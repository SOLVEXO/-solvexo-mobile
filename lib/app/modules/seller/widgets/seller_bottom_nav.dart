import 'package:book_store_app/app/modules/seller/controllers/seller_bottom_nav_controller.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Seller tabs on the same Luxe floating dock as the buyer shell.
/// The seller panel is English-only (docs §6), so labels are plain strings.
class SellerBottomNav extends StatelessWidget {
  const SellerBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerBottomNavController());
    return Obx(() => LuxeDock(
          index: controller.selectedIndex.value,
          onChanged: controller.changeTab,
          items: const [
            LuxeDockItem(svgAsset: AppIcons.dashboardIcon, label: 'Dashboard'),
            LuxeDockItem(svgAsset: AppIcons.ordersIcon, label: 'Orders'),
            LuxeDockItem(svgAsset: AppIcons.reportIcon, label: 'Products'),
            LuxeDockItem(svgAsset: AppIcons.anylaticsIcon, label: 'Analytics'),
            LuxeDockItem(svgAsset: AppIcons.more, activeSvgAsset: AppIcons.moreFill, label: 'More'),
          ],
        ));
  }
}
