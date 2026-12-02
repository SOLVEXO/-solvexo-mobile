import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two-step indicator (Type, Details), Luxe stepper.
class AddProductStepIndicator extends StatelessWidget {
  final AddSellerProductController controller;

  const AddProductStepIndicator({super.key, required this.controller});

  static const _steps = ['Type', 'Details'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 4, 40, 12),
      child: Obx(() {
        final current = controller.step.value.index;
        return LuxeStepper(steps: _steps, current: current, done: {for (var i = 0; i < current; i++) i});
      }),
    );
  }
}
