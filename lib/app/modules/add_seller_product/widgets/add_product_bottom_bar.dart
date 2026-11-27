import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart'
    show AddSellerProductController, ProductPublishMode;
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sticky bar: Continue on the type step; Back + Save Draft / Schedule /
/// Publish on the details step. Disabled until the step is valid.
class AddProductBottomBar extends StatelessWidget {
  final AddSellerProductController controller;

  const AddProductBottomBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLast = controller.isOnLastStep;
      final canProceed = controller.canProceed;
      final isSaving = controller.isSaving.value;
      return SellerSaveBar(
        label: isLast
            ? switch (controller.publishMode.value) {
                ProductPublishMode.draft => 'Save Draft',
                ProductPublishMode.scheduled => 'Schedule',
                ProductPublishMode.now => 'Publish',
              }
            : 'Continue',
        busy: isSaving,
        onPressed: canProceed ? (isLast ? controller.publish : controller.goNext) : null,
        secondaryLabel: isLast ? 'Back' : null,
        onSecondary: isLast ? controller.goBack : null,
      );
    });
  }
}
