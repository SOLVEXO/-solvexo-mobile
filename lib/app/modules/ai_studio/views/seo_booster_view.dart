import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/seo_booster_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/simple_picker_sheet.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SeoBoosterView extends GetView<SeoBoosterController> {
  const SeoBoosterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AiToolPage(
      meta: AiToolMeta.seoBooster,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Researching search terms…',
      emptyText: 'Your improved title and tags will appear here.',
      lockedTitle: 'SEO Booster is not on your plan',
      form: [
        Obx(() => ChoiceChipGroup<bool>(
              options: const [true, false],
              selected: controller.fromProduct.value,
              labelBuilder: (v) => v ? 'From a product' : 'Manual entry',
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
              const AiFieldLabel('Title'),
              SellerInput(controller: controller.titleCtrl, hintText: 'Current listing title'),
              const SizedBox(height: 16),
              const AiFieldLabel('Description (optional)'),
              SellerInput(controller: controller.descriptionCtrl, hintText: 'Current listing description', maxLines: 3),
            ],
          );
        }),
        const SizedBox(height: 16),
        const AiFieldLabel('Current tags (optional, comma separated)'),
        SellerInput(controller: controller.tagsCtrl, hintText: 'e.g. handmade, gift, ceramic'),
      ],
      resultBuilder: () {
        final result = controller.result.value;
        if (result == null) return null;
        return AiResultSection(
          toolType: 'seo_booster',
          output: result.output,
          creditsCharged: result.creditsCharged,
          isGenerating: controller.isGenerating.value,
          accepted: controller.accepted.value,
          isAccepting: controller.isAccepting.value,
          onRegenerate: controller.regenerate,
          onUse: () => controller.accept(applyToProduct: controller.selectedProduct.value != null),
        );
      },
    );
  }
}
