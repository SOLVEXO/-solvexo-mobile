import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/help_center_controller.dart';

String faqCategoryLabel(String value) {
  if (value.isEmpty) return value;
  if (value == 'all') return 'All Topics';
  return value
      .split(RegExp(r'[_\s]+'))
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Category chips for filtering FAQs (Luxe).
class FaqCategoryChips extends StatelessWidget {
  const FaqCategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FaqController>();
    return Obx(() {
      if (controller.categories.length <= 1) return const SizedBox.shrink();
      return SizedBox(
        height: 48,
        child: LuxeEdgeFade(child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(start: 20, end: 40),
          itemCount: controller.categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final category = controller.categories[i];
            return LuxeChip(
              label: faqCategoryLabel(category).tr,
              selected: controller.selectedCategory.value == category,
              onTap: () => controller.filterByCategory(category),
            );
          },
        )),
      );
    });
  }
}
