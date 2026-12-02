import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddProductTypeGrid extends StatelessWidget {
  final AddSellerProductController controller;

  const AddProductTypeGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Product type', style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 4),
          Text('What are you selling?', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.isLoadingTypes.value) {
              return Column(children: List.generate(3, (_) => const Padding(padding: EdgeInsets.only(bottom: 12), child: Skeleton(height: 84, width: double.infinity, cornerRadius: 20))));
            }
            return Column(
              children: [
                for (final t in controller.availableTypes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LuxeOptionCard(
                      selected: controller.selectedType.value == t.type,
                      onTap: () => controller.selectType(t.type),
                      child: Row(children: [
                        Text(t.emoji, style: const TextStyle(fontSize: 30)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(t.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                            Text(t.subtitle, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
