import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart';
import 'package:book_store_app/app/modules/add_seller_product/widgets/add_product_bottom_bar.dart';
import 'package:book_store_app/app/modules/add_seller_product/widgets/add_product_details_form.dart';
import 'package:book_store_app/app/modules/add_seller_product/widgets/add_product_step_indicator.dart';
import 'package:book_store_app/app/modules/add_seller_product/widgets/add_product_type_grid.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddSellerProductView extends StatelessWidget {
  AddSellerProductView({super.key});

  final AddSellerProductController controller = Get.put(
    AddSellerProductController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: "Add Product"),
      body: Column(
        children: [
          // _AppHeader(context: context, controller: controller),
          AddProductStepIndicator(controller: controller),
          Expanded(
            child: Obx(() {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, alignment: Alignment.topCenter, children: [...previous, if (current != null) current]),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: controller.step.value == AddProductStep.type
                    ? AddProductTypeGrid(
                        key: const ValueKey('type'),
                        controller: controller,
                      )
                    : AddProductDetailsForm(
                        key: const ValueKey('details'),
                        controller: controller,
                      ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: AddProductBottomBar(controller: controller),
    );
  }
}
