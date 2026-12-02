import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/price_optimizer_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/simple_picker_sheet.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PriceOptimizerView extends GetView<PriceOptimizerController> {
  const PriceOptimizerView({super.key});

  @override
  Widget build(BuildContext context) {
    return AiToolPage(
      meta: AiToolMeta.priceOptimizer,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Comparing similar listings…',
      emptyText: 'A suggested price range will appear here.',
      afterForm: const SellerNoteCard(
        text: 'Advisory only. Your price changes only when you edit the product.',
        icon: Icons.info_outline_rounded,
      ),
      form: [
        Obx(() => ChoiceChipGroup<bool>(
              options: const [true, false],
              selected: controller.fromProduct.value,
              labelBuilder: (v) => v ? 'Existing product' : 'By category',
              onSelected: controller.setMode,
            )),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.fromProduct.value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AiFieldLabel('Product'),
                AiPickerTile(
                  placeholder: 'Select a product',
                  value: controller.selectedProduct.value?['name'] as String?,
                  onTap: () async {
                    final picked = await SimplePickerSheet.show<Map<String, dynamic>>(
                      context,
                      title: 'Select a product',
                      items: controller.products,
                      itemLabel: (p) => (p['name'] ?? '').toString(),
                    );
                    if (picked != null) controller.pickProduct(picked);
                  },
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AiFieldLabel('Category'),
              AiPickerTile(
                placeholder: 'Select a category',
                value: controller.selectedCategory.value?.name,
                onTap: () async {
                  final picked = await SimplePickerSheet.show(
                    context,
                    title: 'Select a category',
                    items: controller.categories,
                    itemLabel: (c) => c.name,
                  );
                  if (picked != null) controller.pickCategory(picked);
                },
              ),
              const SizedBox(height: 16),
              const AiFieldLabel('Attributes (optional)'),
              SellerInput(controller: controller.attributesCtrl, hintText: 'e.g. leather, medium size, waterproof'),
            ],
          );
        }),
      ],
      resultBuilder: () {
        final result = controller.result.value;
        if (result == null) return null;
        return AiResultSection(
          toolType: 'price_optimizer',
          output: result.output,
          creditsCharged: result.creditsCharged,
          isGenerating: controller.isGenerating.value,
          accepted: controller.accepted.value,
          isAccepting: controller.isAccepting.value,
          onRegenerate: controller.regenerate,
          onUse: controller.accept,
        );
      },
    );
  }
}
