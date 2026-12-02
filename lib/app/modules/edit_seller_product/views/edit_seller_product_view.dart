import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/edit_seller_product/controllers/edit_seller_product_controller.dart';
import 'package:book_store_app/app/modules/edit_seller_product/widgets/edit_product_danger_zone.dart';
import 'package:book_store_app/app/modules/edit_seller_product/widgets/edit_product_form.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditSellerProductView extends StatelessWidget {
  EditSellerProductView({super.key});

  final EditSellerProductController controller =
      Get.put(EditSellerProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Edit Product'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditProductForm(controller: controller),
            const SizedBox(height: 16),
            EditProductDangerZone(controller: controller),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => SellerSaveBar(
          label: 'Save Changes',
          busy: controller.isSaving.value,
          onPressed: controller.canSave ? controller.saveChanges : null,
        ),
      ),
    );
  }
}
