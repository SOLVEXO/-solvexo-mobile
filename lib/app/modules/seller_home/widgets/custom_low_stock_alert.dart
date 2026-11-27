import 'package:book_store_app/app/modules/seller_home/controllers/seller_home_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomLowStockAlert extends StatelessWidget {
  CustomLowStockAlert({super.key});
  final SellerHomeController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.lowStockItems.toList();
      // Nothing to warn about: hide the card rather than show "0 items".
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: GestureDetector(
          key: const Key('lowStockAlert'),
          behavior: HitTestBehavior.opaque,
          onTap: () => Get.toNamed(Routes.sellerInventory),
          child: SellerNoteCard(
            tone: LuxeTone.warn,
            icon: Icons.warning_amber_rounded,
            title: items.length == 1 ? '1 item low on stock' : '${items.length} items low on stock',
            text: items.join(', '),
          ),
        ),
      );
    });
  }
}
