import 'package:book_store_app/app/components/recommended_product_list.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmptyCartText extends StatelessWidget {
  const EmptyCartText({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
          child: Column(
            children: [
              LuxeRise(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(32), boxShadow: Luxe.shadowGold),
                  child: const Icon(Icons.shopping_bag_outlined, size: 44, color: Luxe.onGold),
                ),
              ),
              const SizedBox(height: 20),
              LuxeRise(
                order: 1,
                child: Text('Your Shopping cart is empty'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: Luxe.serif, fontSize: 24, fontWeight: FontWeight.w700, color: cs.onSurface)),
              ),
              const SizedBox(height: 18),
              LuxeRise(
                order: 2,
                child: LuxeButton(label: 'Start Shopping'.tr, expand: false, onPressed: () => Get.toNamed(Routes.categoryView)),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('Featured Items you may like'.tr,
                    style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
              ),
              const SizedBox(height: 8),
              RecommendedProductList(),
            ],
          ),
        );
      },
    );
  }
}
