import 'package:book_store_app/app/modules/seller/controllers/seller_bottom_nav_controller.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerMainView extends StatelessWidget {
  SellerMainView({super.key});

  final controller = Get.find<SellerBottomNavController>();

  @override
  Widget build(BuildContext context) {
    // Back on any tab but Dashboard goes to Dashboard first; Back on Dashboard leaves.
    return Obx(() => PopScope(
          canPop: controller.selectedIndex.value == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.changeTab(0);
          },
          child: Scaffold(
            extendBody: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: controller.screens[controller.selectedIndex.value],
            bottomNavigationBar: const SellerBottomNav(),
          ),
        ));
  }
}
