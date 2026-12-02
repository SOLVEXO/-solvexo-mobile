import 'package:book_store_app/app/modules/seller_products/controllers/seller_products_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductsSearchBar extends StatelessWidget {
  ProductsSearchBar({super.key});
  final SellerProductsController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Obx(
        () => SellerSearchField(
          controller: controller.searchController,
          onChanged: controller.onSearch,
          hint: 'Search products...',
          showClear: controller.searchQuery.value.isNotEmpty,
          onClear: () {
            controller.searchController.clear();
            controller.clearSearch();
          },
        ),
      ),
    );
  }
}
